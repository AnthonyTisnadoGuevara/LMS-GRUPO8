# Informe de arquitectura global en AWS

> **Estado:** propuesta académica de arquitectura. Los servicios y objetivos de esta sección describen el diseño previsto; no implican que la infraestructura esté desplegada. Se omite la carátula del informe original.

## 1. Descripción del proyecto

LMSIAC propone una plataforma de gestión del aprendizaje multiinstitucional para colegios, institutos, universidades y centros de capacitación. Varias organizaciones comparten infraestructura y mantienen aislados sus datos académicos y administrativos (multi-tenant). Sus usuarios son estudiantes, docentes y administradores institucionales. El alcance funcional considera usuarios y roles, cursos, matrículas, tareas, evaluaciones, materiales educativos y notificaciones.

El objetivo de dimensionamiento es hasta 500 instituciones, 1 000 000 de usuarios registrados y 100 000 usuarios concurrentes durante periodos de alta demanda. Son metas de diseño que deberán comprobarse con pruebas de carga. Se priorizan disponibilidad y escalabilidad mediante una región y al menos dos zonas de disponibilidad.

## 2. Requerimientos no funcionales

Los siguientes son objetivos verificables del proyecto, no garantías de servicio:

| ID | Requerimiento | Métrica objetivo | Verificación |
| --- | --- | --- | --- |
| RNF-01 | Mantener disponibles autenticación, cursos, tareas y evaluaciones | ≥ 99,9 % mensual (≤ 43 min de caída) | Monitoreo sintético e informe mensual |
| RNF-02 | Continuar funciones críticas ante pérdida de una zona | Recuperación ≤ 5 min; cero transacciones confirmadas perdidas | Simulación de falla de zona |
| RNF-03 | Recuperar capacidad ante falla de componente sin intervención | ≤ 5 min | Detención controlada de componentes |
| RNF-04 | Continuar con copia secundaria ante falla de base principal | Interrupción ≤ 2 min | Prueba de failover |
| RNF-05 | Dejar de enviar solicitudes a componentes no saludables | ≤ 60 s | Inyección de fallas |
| RNF-06 | Registrar cada operación confirmada completa o no registrarla | Cero inconsistencias | Pruebas de falla parcial |
| RNF-07 | Restaurar servicio y datos ante pérdida o corrupción | RTO ≤ 30 min; RPO ≤ 5 min | Simulacro de restauración |
| RNF-08 | Soportar usuarios concurrentes | 100 000; tasa de error < 1 % | Prueba de carga progresiva |
| RNF-09 | Responder a operaciones críticas bajo esa carga | P95 < 2 s | Prueba de carga |
| RNF-10 | Ajustar capacidad automáticamente a la demanda | Escalamiento ≤ 5 min tras superar umbral | Prueba de carga con rampa |
| RNF-11 | Escalar cada módulo sin escalar los demás | Capacidad ajena al módulo sin cambios | Carga dirigida a un módulo |
| RNF-12 | Hacer crecer el almacenamiento de archivos sin afectar APIs | Sin límite predefinido; conserva objetivo P95 | Carga de subida masiva |
| RNF-13 | Incorporar una institución sin cambios de infraestructura | Cero minutos de interrupción | Alta de institución de prueba |

## 3. Atributos de calidad priorizados

### Disponibilidad

Las instituciones operan en horarios distintos y tienen periodos críticos de exámenes y entregas. La falla localizada podría interrumpir el servicio. La propuesta utiliza redundancia en dos o más zonas, reemplazo automático de componentes, conmutación de base de datos y respaldos con RTO/RPO definidos (RNF-01 a RNF-07). Mantener recursos duplicados incrementa el costo.

### Escalabilidad

La carga varía por dominio: exámenes masivos elevan el uso de evaluaciones y las fechas de entrega afectan tareas y archivos. Se propone escalamiento horizontal por servicio, módulos funcionales independientes y entrega separada del contenido estático y archivos. Esto aumenta la complejidad operativa y el costo varía con la demanda (RNF-08 a RNF-13).

## 4. Diagrama y descripción de arquitectura

![Diagrama de arquitectura global del LMS institucional en AWS](docs/arquitectura-global-lms-aws.png)

*Figura 1. Arquitectura lógica propuesta para el LMS en AWS, distribuida en dos zonas de disponibilidad y con conectividad privada a servicios administrados.*

Se considera una región para backend y base de datos, desplegada en dos zonas. Se propone `sa-east-1` (São Paulo) por latencia hacia Perú y Latinoamérica; la selección final depende de disponibilidad de servicios y costos. DNS, CDN, WAF y certificados de CDN son servicios de alcance global. No se adopta activo-activo multi-región: dos zonas se consideran suficientes para el objetivo de 99,9 %, y otra región añade costo y complejidad de consistencia. Una caída regional excedería los objetivos de RTO/RPO: se contempla copia de respaldo en segunda región y restauración manual con estimados de hasta 24 horas para RTO y RPO, sujetos a la frecuencia de copia.

El usuario llega al dominio resuelto por Route 53. CloudFront entrega el frontend alojado en S3 y reenvía `/api/*` a API Gateway (HTTP API). AWS WAF inspecciona en CloudFront; como HTTP API no se asocia directamente con WAF, el acceso directo al origen debe restringirse, por ejemplo, mediante una cabecera que solo agregue CloudFront. Cognito administra autenticación y tokens JWT, que API Gateway valida.

API Gateway se conecta mediante VPC Link a un ALB interno en las subredes privadas de aplicación. El ALB distribuye solicitudes a servicios en ECS Fargate, redundantes en ambas zonas y sin IP pública. La VPC separa subredes públicas para NAT Gateways, privadas de aplicación y privadas de datos. Cada zona tiene NAT para salida controlada a Internet. VPC Endpoints mantienen privado el acceso a servicios AWS: S3 mediante Gateway Endpoint; ECR, Secrets Manager y CloudWatch Logs mediante Interface Endpoints/PrivateLink. La descarga de imágenes ECR también requiere acceso a S3 para las capas.

Los dominios funcionales propuestos son Usuario y Roles, Académico (cursos y clases), Tareas, Evaluaciones, Archivos, Streaming y Notificaciones. Las llamadas internas se reservan para respuestas inmediatas; eventos como tarea creada, evaluación publicada o archivo procesado pueden fluir de forma asíncrona por EventBridge. El clúster Aurora PostgreSQL es compartido, pero cada servicio debe acceder solo a sus datos asignados. Cada registro y objeto debe quedar asociado a una institución, y la autorización debe impedir cruces entre tenants.

## 5. Flujo de comunicación y responsabilidades

Route 53 resuelve el dominio; CloudFront y WAF entregan y filtran el frontend de S3. Las acciones dinámicas pasan por API Gateway, que valida identidad y autorización con Cognito/JWT. VPC Link conserva la integración privada con el ALB, que deriva a tareas saludables de ECS Fargate en más de una zona.

EventBridge recibe eventos del dominio y los enruta a procesos asíncronos, por ejemplo Lambda para auditoría, recordatorios o procesamiento de archivos, SNS para notificaciones y Kinesis Video Streams para clases en vivo. Aurora almacena los datos transaccionales; S3 conserva materiales, archivos y entregas. CloudWatch concentra logs, métricas y alarmas, mientras AWS Backup centraliza políticas de respaldo. Los microservicios no deben tener comunicación directa indiscriminada; contratos claros y eventos reducen acoplamiento.

## 6. Justificación de componentes

- **Route 53:** resolución DNS y desacoplamiento del dominio respecto de los recursos de atención.
- **CloudFront y AWS WAF:** distribución global del frontend, caché y filtrado de solicitudes mediante Web ACL.
- **S3 para frontend:** aloja HTML, JavaScript, CSS e imágenes por separado de las APIs.
- **API Gateway y Cognito:** entrada central de APIs, controles y emisión/validación de identidad; la institución, rol y permisos se complementan en la aplicación.
- **VPC, subredes y Availability Zones:** límites de red y separación de capas para reducir exposición y tolerar fallos localizados.
- **Internet Gateway y NAT Gateways:** salida controlada; NAT por zona evita depender de un único gateway para toda la VPC.
- **VPC Endpoints y PrivateLink:** acceso privado a servicios compatibles. ECR necesita endpoints de API y Docker Registry, además de acceso a S3 para capas de imagen.
- **VPC Link y Application Load Balancer:** integración privada desde API Gateway y distribución hacia destinos saludables.
- **ECS con Fargate:** ejecución de contenedores sin administrar instancias EC2; cada servicio puede tener capacidad y escalamiento propios.
- **Microservicios LMS:** separan dominios funcionales para evolucionarlos y desplegarlos de manera independiente; requieren contratos y comunicación controlada.
- **Aurora PostgreSQL:** datos transaccionales con writer y réplica en otra zona, preparada para lectura o failover. El aislamiento multi-tenant también depende de autorización en la aplicación.
- **S3 para materiales y entregas:** almacenamiento de objetos separado de la base transaccional y de discos de contenedores; políticas IAM y de bucket deben restringirlo por tenant.
- **EventBridge y Lambda:** enrutamiento de eventos y tareas breves; reintentos y tratamiento posterior evitan perder el seguimiento de errores asíncronos.
- **Kinesis Video Streams:** opción para video de clases en vivo, sujeta a mediciones de latencia, volumen y costo antes de producción.
- **SNS:** distribución de notificaciones sin bloquear la transacción académica principal.
- **Secrets Manager:** secretos fuera del código y de imágenes, con permisos mínimos y acceso privado.
- **GitHub, CodePipeline y ECR:** fuente, pipeline de integración/despliegue e imágenes versionadas; un build fallido no debe promoverse a producción.
- **CloudWatch:** logs, métricas y alarmas para APIs, ECS, Lambda y objetivos operativos; sin secretos ni datos sensibles innecesarios.
- **AWS Backup:** políticas centralizadas complementarias a las capacidades nativas; deben probarse restauraciones periódicamente.

## 7. Escenarios de error y respuesta

1. **Pérdida de una Availability Zone:** el ALB dirige tráfico a tareas saludables de la otra zona y Aurora puede usar una réplica; la capacidad puede reducirse temporalmente.
2. **Falla de una tarea ECS:** health checks la retiran del balanceo; ECS crea una tarea de reemplazo y CloudWatch registra el evento y puede alertar.
3. **Falla del writer Aurora:** se promueve una réplica; el backend usa el endpoint de clúster y reintentos controlados ante errores transitorios.
4. **Falla de autenticación:** token inválido o rol insuficiente se rechaza antes de operaciones protegidas; intentos anómalos quedan registrados.
5. **Sobrecarga:** CloudFront atiende contenido estático, ECS Service Auto Scaling incrementa tareas y WAF limita patrones abusivos. Si se excede capacidad, se priorizan funciones críticas y alarmas.
6. **Falla de Lambda/EventBridge:** el evento se reintenta y, si persiste el error, se envía a una DLQ para revisión. No se revierte una operación académica confirmada sin dependencia funcional.
7. **Pérdida de salida a Internet desde subred privada:** los servicios con VPC Endpoint conservan rutas privadas; destinos solo públicos pueden verse afectados. NAT por zona limita el alcance de una falla.
8. **Acceso anómalo o ataque web:** WAF inspecciona solicitudes en CloudFront, con reglas administradas y limitación por IP; métricas de bloqueos, errores y latencia alimentan alarmas. Las reglas deben ajustarse para no bloquear tráfico legítimo durante picos.

## 8. SLA, disponibilidad y recuperación

Los objetivos internos son disponibilidad mensual ≥ 99,9 %, P95 de operaciones críticas menor de 2 s, pruebas progresivas hasta 100 000 concurrentes, RTO máximo de 30 min y RPO máximo de 5 min para datos priorizados. Se busca detectar degradación dentro de 5 min, automatizar respaldos de datos críticos con restauraciones programadas, retener inicialmente logs operativos 90 días y habilitar autoescalamiento por servicio según métricas reales.

Como supuesto, una solicitud cada 10 segundos por cada usuario concurrente produciría cerca de 10 000 solicitudes por segundo con 100 000 usuarios. Debe contrastarse con cuotas de API Gateway y otros servicios, solicitando ampliaciones antes de pruebas si hiciera falta. La disponibilidad compuesta depende de servicios encadenados y podría ser menor que el objetivo; los objetivos requieren medición y pruebas. Una interrupción que consuma 30 minutos dejaría poco presupuesto del máximo mensual estimado de 43 minutos.

## 9. Conclusiones

La propuesta separa frontend, APIs, servicios, base de datos, archivos y procesos asíncronos para permitir crecimiento por componente. La distribución en dos zonas y los VPC Endpoints aclaran la redundancia y la conectividad privada: las tareas no necesitan exposición directa a Internet y los NAT se reservan para destinos sin endpoint adecuado.

Aurora, ECS Fargate, CloudWatch y AWS Backup apoyan continuidad, observabilidad y recuperación, pero requieren pruebas reales. Las metas de un millón de usuarios registrados y 100 000 concurrentes deben validarse gradualmente. La protección multi-tenant también depende del software: autorización, acceso a datos, objetos S3 y trazabilidad deben mantener el aislamiento entre instituciones.

## 10. Referencias

- AWS, [Amazon Route 53](https://aws.amazon.com/route53/).
- AWS, [CloudFront Developer Guide](https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/Introduction.html) y [AWS WAF con CloudFront](https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/distribution-web-awswaf.html).
- AWS, [Amazon S3](https://docs.aws.amazon.com/s3/) y [Gateway Endpoints para S3](https://docs.aws.amazon.com/vpc/latest/privatelink/vpc-endpoints-s3.html).
- AWS, [API Gateway](https://docs.aws.amazon.com/apigateway/latest/developerguide/welcome.html), [Cognito](https://docs.aws.amazon.com/cognito/latest/developerguide/iam-roles.html) y [VPC Link](https://docs.aws.amazon.com/apigateway/latest/api/API_VpcLink.html).
- AWS, [Configuración de subredes VPC](https://docs.aws.amazon.com/vpc/latest/userguide/configure-subnets.html), [Secrets Manager](https://docs.aws.amazon.com/secretsmanager/) y [Lambda](https://docs.aws.amazon.com/lambda/).
- AWS, [Kinesis Video Streams](https://docs.aws.amazon.com/kinesisvideostreams/latest/dg/what-is-kinesis-video.html), [ECS Fargate](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/AWS_Fargate.html), [ECR](https://docs.aws.amazon.com/ecr/) y [EventBridge](https://docs.aws.amazon.com/eventbridge/).
- AWS, [CloudWatch](https://docs.aws.amazon.com/cloudwatch/), [SNS](https://docs.aws.amazon.com/sns/), [AWS Backup para RDS](https://docs.aws.amazon.com/aws-backup/latest/devguide/rds-backup.html), [alta disponibilidad de Aurora](https://docs.aws.amazon.com/AmazonRDS/latest/AuroraUserGuide/Concepts.AuroraHighAvailability.html), [endpoints VPC de ECR](https://docs.aws.amazon.com/AmazonECR/latest/userguide/vpc-endpoints.html), [PrivateLink para S3](https://docs.aws.amazon.com/AmazonS3/latest/userguide/privatelink-interface-endpoints.html), [endpoint VPC de Secrets Manager](https://docs.aws.amazon.com/secretsmanager/latest/userguide/vpc-endpoint-overview.html) y [endpoints de CloudWatch Logs](https://docs.aws.amazon.com/AmazonCloudWatch/latest/logs/cloudwatch-logs-and-interface-VPC.html).
- Material del curso: “Actividad: Informe de Primera Unidad – Arquitectura en la Nube con AWS”.
