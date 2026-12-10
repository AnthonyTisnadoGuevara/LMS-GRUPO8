# Informe de arquitectura en AWS

> Contenido del informe académico a partir de la descripción del proyecto (sin la carátula). Las metas de capacidad y continuidad aquí indicadas son objetivos de diseño que deben validarse mediante pruebas; no constituyen garantías contractuales de AWS.

## 1. Descripción del proyecto

Se propone una plataforma LMS multiinstitucional para colegios, institutos, universidades y centros de capacitación. Varias organizaciones comparten infraestructura, con aislamiento de sus datos académicos y administrativos mediante un modelo multi-tenant. La usarán estudiantes, docentes y administradores institucionales. Incluye gestión de usuarios y roles, cursos, matrículas, tareas, evaluaciones, materiales educativos y notificaciones.

El dimensionamiento objetivo contempla hasta **500 instituciones**, **1 000 000 de usuarios registrados** y **100 000 usuarios concurrentes** en periodos de alta demanda, como exámenes masivos y fechas de entrega. Son metas que deben validarse con pruebas de carga. Los atributos de calidad prioritarios son disponibilidad y escalabilidad. La propuesta usa una región para backend y base de datos, distribuida en al menos dos zonas de disponibilidad (AZ).

## 2. Requerimientos no funcionales

Los RNF se separan en dos grupos: **RNF-01 a RNF-07 para disponibilidad** y **RNF-08 a RNF-13 para escalabilidad**.

### Disponibilidad: RNF-01 a RNF-07

| ID | Requerimiento | Métrica objetivo | Verificación |
|---|---|---|---|
| RNF-01 | Mantener disponibles autenticación, cursos, tareas y evaluaciones. | ≥ 99,9 % mensual (≤ 43 min de caída al mes). | Monitoreo sintético y reporte mensual. |
| RNF-02 | Seguir atendiendo funciones críticas ante la pérdida total de una AZ. | Restablecimiento ≤ 5 min; cero transacciones confirmadas perdidas. | Simulación de falla de AZ. |
| RNF-03 | Recuperar capacidad ante la falla de un componente, sin intervención manual. | ≤ 5 min. | Detención controlada de componentes. |
| RNF-04 | Continuar con una copia secundaria si falla la base principal. | Interrupción ≤ 2 min. | Prueba de failover. |
| RNF-05 | Dejar de enviar solicitudes a componentes no saludables. | ≤ 60 s. | Inyección de fallas. |
| RNF-06 | Registrar cada operación confirmada completa o no registrarla. | Cero inconsistencias en pruebas de falla. | Pruebas de falla parcial. |
| RNF-07 | Restaurar servicio y datos ante pérdida o corrupción. | RTO ≤ 30 min; RPO ≤ 5 min. | Simulacro de restauración. |

### Escalabilidad: RNF-08 a RNF-13

| ID | Requerimiento | Métrica objetivo | Verificación |
|---|---|---|---|
| RNF-08 | Soportar usuarios concurrentes. | 100 000 usuarios; tasa de error < 1 %. | Prueba de carga progresiva. |
| RNF-09 | Mantener el tiempo de respuesta de operaciones críticas bajo la carga RNF-08. | P95 < 2 s. | Prueba de carga. |
| RNF-10 | Aumentar y reducir capacidad automáticamente según la demanda. | Aumento ≤ 5 min tras superar el umbral. | Prueba de carga con rampa. |
| RNF-11 | Escalar cada módulo funcional independientemente. | Capacidad de otros módulos sin cambios. | Carga dirigida a un módulo. |
| RNF-12 | Permitir que crezcan los archivos sin afectar las APIs. | Sin límite predefinido; mantener P95 de RNF-09. | Carga de subida masiva. |
| RNF-13 | Incorporar una institución sin cambios de infraestructura ni interrupción. | 0 min de interrupción. | Alta de institución de prueba. |

## 3. Atributos de calidad priorizados

### 3.1 Disponibilidad

Las instituciones operan en horarios distintos y tienen ventanas críticas —exámenes y fechas de entrega— en las que una caída tiene impacto académico directo. El riesgo principal es la interrupción general por una falla localizada. La propuesta lo mitiga con redundancia en al menos dos AZ, reemplazo automático de componentes, failover de base de datos y respaldos con RTO y RPO definidos. El costo de esta decisión es mantener recursos duplicados en otra zona. Requerimientos asociados: **RNF-01 a RNF-07**.

### 3.2 Escalabilidad

La demanda no es uniforme: una evaluación masiva carga el módulo de Evaluaciones, mientras que una fecha de entrega incrementa la carga de Tareas y Archivos. Para evitar saturación por picos o por el crecimiento de instituciones se plantea escalamiento horizontal por servicio, módulos independientes y entrega de contenido estático y archivos fuera del backend. Esto aumenta la complejidad operativa, la comunicación entre servicios y el costo variable según la demanda. Requerimientos asociados: **RNF-08 a RNF-13**.

## 4. Diagrama y arquitectura propuesta

![Diagrama lógico de arquitectura global del LMS en AWS](docs/DiagramaP1.drawio.png)

**Figura 1.** Arquitectura global del LMS institucional en AWS, organizada en dos Availability Zones y con conectividad privada hacia servicios administrados.

### 4.1 Región considerada

Se propone **sa-east-1 (São Paulo)** para backend y base de datos por su latencia hacia Perú y Latinoamérica. La elección final debe confirmarse según disponibilidad de servicios y costos. DNS, CDN, WAF y certificados de CDN son servicios de alcance global, no una región de despliegue del backend.

No se propone una arquitectura multi-región activa: dos AZ se consideran suficientes para la meta de 99,9 %, mientras que la replicación entre regiones eleva costo y complejidad de consistencia multi-tenant; CloudFront ya reduce latencia de contenido estático. El riesgo aceptado es la caída total de la región. En ese caso no aplican los objetivos regionales RTO 30 min/RPO 5 min: se plantea respaldo en una segunda región y restauración manual, con estimados de hasta 24 horas para RTO y RPO, sujetos a la frecuencia de copia. Una región secundaria puede evaluarse en una etapa futura.

### 4.2 Descripción

Route 53 resuelve el dominio. CloudFront, protegido por AWS WAF, entrega desde S3 el frontend y recibe las solicitudes dinámicas `/api/*`, que reenvía a API Gateway HTTP API. Cognito administra autenticación y emite tokens JWT, que API Gateway valida antes de autorizar solicitudes. Como HTTP API no admite asociación directa con WAF, la inspección se aplica en CloudFront y se restringe el acceso directo al origen API (por ejemplo, con una cabecera que solo CloudFront agrega).

API Gateway se conecta por VPC Link a un Application Load Balancer (ALB) interno, distribuido en subredes privadas de aplicación en dos AZ. El ALB dirige el tráfico a servicios ECS Fargate. La VPC separa subredes públicas (NAT Gateways), privadas de aplicación y privadas de datos. Hay un NAT Gateway por AZ para la salida controlada a Internet, usando preferentemente la misma AZ. VPC Endpoints permiten consumir servicios AWS de forma privada: S3 por Gateway Endpoint; ECR, Secrets Manager y CloudWatch Logs mediante Interface Endpoints/PrivateLink. Para descargar imágenes de ECR también se requiere acceso a S3 para las capas de imagen.

## 5. Flujo de comunicación y responsabilidades

El usuario entra por el dominio del LMS; Route 53 resuelve y CloudFront entrega el frontend desde S3. WAF filtra tráfico no deseado. Las acciones dinámicas llegan a API Gateway y Cognito participa en autenticación; la identidad y permisos se verifican antes de las operaciones protegidas. VPC Link mantiene la integración privada hacia el ALB, que distribuye solicitudes a servicios ECS Fargate en más de una AZ.

- **MS Usuario y Roles:** perfiles, pertenencia a instituciones, roles y permisos.
- **MS Académico:** cursos, clases y relaciones académicas.
- **MS Tareas:** publicaciones, fechas y entregas.
- **MS Evaluaciones:** pruebas y resultados.
- **MS Archivos:** coordinación de materiales y objetos almacenados en S3.
- **MS Streaming:** integración con Kinesis Video Streams para funcionalidades en vivo.
- **MS Notificaciones:** procesamiento de avisos que pueden terminar en SNS.

Los flujos que necesitan respuesta inmediata pueden usar llamadas internas controladas. Cambios de dominio —por ejemplo, “tarea creada”, “evaluación publicada” o “archivo procesado”— pueden publicarse en EventBridge para desacoplar procesos y permitir su recuperación sin bloquear la operación principal.

Aunque se plantea un clúster Aurora PostgreSQL común, cada microservicio accede solo a los datos que le corresponden. Los registros se asocian a un identificador de institución y la aplicación debe impedir operaciones que crucen límites entre tenants. El aislamiento requiere controles en autorización, datos, objetos S3 y trazabilidad.

## 6. Justificación de los componentes

1. **Amazon Route 53:** resuelve el dominio y desacopla el nombre que usan las personas de las direcciones de los recursos.
2. **CloudFront y AWS WAF:** CloudFront acerca contenido al usuario; WAF inspecciona solicitudes con Web ACL y reglas de bloqueo o limitación. La CDN puede atender contenido estático durante picos sin aumentar de igual forma la carga del origen.
3. **Amazon S3 para frontend:** almacena HTML, JavaScript, CSS e imágenes sin reservar servidores de aplicación solo para contenido estático; separa la capa visual de las APIs.
4. **API Gateway y Cognito:** API Gateway concentra entrada, controles de acceso, cuotas y trazabilidad; Cognito gestiona autenticación y tokens. La aplicación completa la identidad con institución, rol y permisos.
5. **VPC, subredes y AZ:** dos zonas reducen dependencia de una sola ubicación. Las subredes separan entrada controlada, aplicación ECS y datos Aurora, reduciendo superficie expuesta.
6. **Internet Gateway y NAT Gateways:** las tareas privadas no se conectan directamente a Internet. Un NAT por AZ permite salida controlada y evita depender de una sola zona; se reserva para destinos sin endpoint privado apropiado.
7. **VPC Endpoints y PrivateLink:** acceso privado a Secrets Manager, CloudWatch Logs y ECR; Gateway Endpoint para S3 evita usar NAT en ese flujo. ECR requiere endpoints para API/repositorio y acceso a S3 para capas.
8. **VPC Link y ALB:** conectan API Gateway con recursos privados; el ALB distribuye solicitudes entre destinos saludables y permite reglas por rutas o grupos.
9. **ECS con Fargate:** ejecuta contenedores sin administrar instancias EC2. Cada microservicio define tareas y autoescalamiento propios; ECS puede reemplazar tareas fallidas.
10. **Microservicios LMS:** Usuario y Roles, Académico, Tareas, Evaluaciones, Archivos, Streaming y Notificaciones corresponden a dominios funcionales. Contratos claros y eventos asíncronos controlan el riesgo de demasiada comunicación entre servicios.
11. **Aurora PostgreSQL:** almacena datos transaccionales con escritor y al menos una réplica en otra AZ para lectura/failover. La aplicación debe imponer el aislamiento multi-tenant.
12. **S3 para materiales, tareas y entregas:** guarda archivos fuera de Aurora y del sistema de archivos de contenedores; las políticas IAM/bucket restringen acceso y los objetos se asocian al tenant.
13. **EventBridge y Lambda:** enrutan eventos y ejecutan procesos de corta duración para archivos, recordatorios o auditoría. Se requieren reintentos o tratamiento posterior sin invalidar operaciones académicas ya confirmadas.
14. **Kinesis Video Streams:** separa el flujo de video de las APIs académicas; debe evaluarse con pruebas reales de latencia, volumen y costo antes de producción a gran escala.
15. **Amazon SNS:** distribuye avisos a suscriptores/canales. Separar notificaciones de la transacción evita que un fallo de correo o push bloquee una tarea o evaluación.
16. **AWS Secrets Manager:** conserva credenciales fuera del código e imágenes; cada servicio consulta solo secretos permitidos. Su endpoint privado evita salida a Internet para esa consulta.
17. **GitHub, CodePipeline y ECR:** GitHub conserva código, CodePipeline representa CI/CD y ECR almacena imágenes versionadas. Una compilación fallida no debe llegar a producción.
18. **Amazon CloudWatch:** centraliza logs, métricas y alarmas de API, ECS, Lambda y otros componentes. Los logs deben servir para diagnóstico sin guardar secretos ni datos sensibles innecesarios.
19. **AWS Backup:** centraliza políticas de respaldo para recursos compatibles. Se requieren pruebas periódicas de restauración y validación de consistencia.

## 7. Escenarios de error y respuesta

- **Caída de una AZ:** el ALB continúa con tareas saludables de la otra zona y Aurora puede usar una réplica; la capacidad temporal puede reducirse, pero se busca evitar interrupción total.
- **Falla de tarea ECS:** ECS reemplaza la tarea; el ALB deja de dirigir tráfico al destino no saludable y CloudWatch registra el evento y puede alertar.
- **Falla del escritor Aurora:** una réplica puede ser promovida. La aplicación usa el endpoint de clúster y reintentos controlados ante errores transitorios.
- **Problema de autenticación:** token inválido o rol insuficiente provoca rechazo en API Gateway/autorización. No se continúa sin identidad válida; intentos anómalos se registran.
- **Sobrecarga:** CloudFront reduce carga estática; ECS Service Auto Scaling incrementa tareas y WAF limita patrones abusivos. Si se excede la capacidad, se priorizan funciones críticas y se generan alarmas.
- **Falla de Lambda/EventBridge:** no se revierte una operación académica confirmada por una falla asíncrona. Se reintenta el evento y, ante fallas persistentes, se envía a una DLQ para revisión; CloudWatch conserva trazabilidad.
- **Pérdida de salida a Internet desde subred privada:** los servicios con VPC Endpoint siguen usando la ruta privada. Los destinos exclusivamente públicos pueden verse afectados por el NAT de esa AZ; NAT por AZ evita que un gateway sea dependencia de toda la plataforma.
- **Acceso anómalo o ataque web:** WAF inspecciona solicitudes en CloudFront, aplica reglas administradas contra ataques comunes y limitación por IP. CloudWatch permite observar bloqueos, errores y latencia. Las reglas deben ajustarse para no bloquear tráfico legítimo en picos académicos.

## 8. SLA, disponibilidad y recuperación

Estos son objetivos internos sujetos a validación y no garantías contractuales de todos los servicios AWS:

- Disponibilidad mensual de funciones críticas: **≥ 99,9 %** (RNF-01).
- Latencia: **95 % de operaciones críticas de API en menos de 2 s** (RNF-09).
- Pruebas progresivas hasta **100 000 concurrentes** (RNF-08).
- RTO objetivo **≤ 30 min** y RPO **≤ 5 min** para datos transaccionales priorizados (RNF-07).
- Alarma dentro de 5 min tras incumplimiento sostenido de un umbral.
- Backups automatizados para datos críticos y pruebas de restauración programadas.
- Retención inicial de logs operativos: 90 días, ajustable según política institucional.
- Autoescalamiento por servicio con métricas de utilización y comportamiento real (RNF-10).

Como supuesto, si cada usuario concurrente genera una solicitud cada 10 segundos, 100 000 usuarios equivalen a unas **10 000 solicitudes por segundo** en el pico. Este cálculo debe contrastarse con cuotas de servicios como API Gateway y solicitar ampliaciones antes de pruebas de carga si hace falta. Al depender de varios servicios encadenados, el SLA compuesto de AWS puede quedar por debajo del objetivo. Un incidente de 30 minutos consumiría la mayor parte del presupuesto mensual de 43 minutos, por lo que la recuperación automática es clave.

## 9. Conclusiones

La propuesta divide frontend, APIs, microservicios, base de datos, archivos y procesos asíncronos para escalar componentes en forma independiente. La distribución en dos AZ y la conectividad privada de subredes hacen explícita la tolerancia a fallos; los NAT se reservan para salida a Internet cuando hace falta y los VPC Endpoints permiten consumir servicios AWS sin exponer microservicios.

Aurora, ECS Fargate, CloudWatch y AWS Backup contribuyen a continuidad, observabilidad y recuperación, pero no sustituyen pruebas. Los objetivos de un millón de usuarios registrados y 100 000 concurrentes requieren pruebas progresivas y ajustes de capacidad. Finalmente, el aislamiento multi-tenant también depende de controles de aplicación en autorización, datos, objetos S3 y trazabilidad; la infraestructura por sí sola no impide que una institución acceda a datos de otra.

## 10. Referencias

- [Amazon Route 53](https://aws.amazon.com/route53/)
- [CloudFront Developer Guide](https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/Introduction.html)
- [AWS WAF con CloudFront](https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/distribution-web-awswaf.html)
- [Amazon S3](https://docs.aws.amazon.com/s3/)
- [API Gateway Developer Guide](https://docs.aws.amazon.com/apigateway/latest/developerguide/welcome.html)
- [Amazon Cognito](https://docs.aws.amazon.com/cognito/latest/developerguide/)
- [API Gateway VPC Link](https://docs.aws.amazon.com/apigateway/latest/api/API_VpcLink.html)
- [Configuración de subredes VPC](https://docs.aws.amazon.com/vpc/latest/userguide/configure-subnets.html)
- [AWS Secrets Manager](https://docs.aws.amazon.com/secretsmanager/)
- [AWS Lambda](https://docs.aws.amazon.com/lambda/)
- [Kinesis Video Streams](https://docs.aws.amazon.com/kinesisvideostreams/latest/dg/what-is-kinesis-video.html)
- [Amazon ECS con AWS Fargate](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/AWS_Fargate.html)
- [Amazon ECR](https://docs.aws.amazon.com/ecr/)
- [Amazon EventBridge](https://docs.aws.amazon.com/eventbridge/)
- [Amazon CloudWatch](https://docs.aws.amazon.com/cloudwatch/)
- [Amazon SNS](https://docs.aws.amazon.com/sns/)
- [AWS Backup para Amazon RDS](https://docs.aws.amazon.com/aws-backup/latest/devguide/rds-backup.html)
- [Alta disponibilidad de Amazon Aurora](https://docs.aws.amazon.com/AmazonRDS/latest/AuroraUserGuide/Concepts.AuroraHighAvailability.html)
- [Amazon ECR VPC Endpoints](https://docs.aws.amazon.com/AmazonECR/latest/userguide/vpc-endpoints.html)
- [AWS PrivateLink para S3](https://docs.aws.amazon.com/AmazonS3/latest/userguide/privatelink-interface-endpoints.html)
- [Gateway Endpoints para S3](https://docs.aws.amazon.com/vpc/latest/privatelink/vpc-endpoints-s3.html)
- [Secrets Manager VPC Endpoint](https://docs.aws.amazon.com/secretsmanager/latest/userguide/vpc-endpoint-overview.html)
- [CloudWatch Logs con Interface VPC Endpoints](https://docs.aws.amazon.com/AmazonCloudWatch/latest/logs/cloudwatch-logs-and-interface-VPC.html)
- Material del curso: “Actividad: Informe de Primera Unidad – Arquitectura en la Nube con AWS”.
