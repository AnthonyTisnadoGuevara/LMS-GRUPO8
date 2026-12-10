
<div align="center">

# LMSIAC

**Sistema de gestión del aprendizaje para cursos, actividades y seguimiento académico.**

</div>

LMSIAC es un proyecto académico con una API REST desarrollada en Spring Boot y una aplicación web React. La API controla la autenticación, autorización por roles y acceso a datos de PostgreSQL. Flyway administra la evolución del esquema.

## Objetivo

Proporcionar un espacio para administrar cursos, asignar docentes y estudiantes, publicar contenidos, gestionar tareas y exámenes y consultar calificaciones y asistencia.

## Tecnologías

- **Backend:** Java 21, Spring Boot 3.5, Spring Security, JWT, Spring Data JPA, Bean Validation y Maven.
- **Persistencia:** PostgreSQL y Flyway.
- **Frontend:** React, TypeScript, Vite, React Router, Axios, TanStack Query, React Hook Form, Zod y Tailwind CSS.
- **API:** REST bajo `/api/v1`; documentación OpenAPI/Swagger.
- **Entorno local:** Docker Compose.

## Arquitectura

El navegador usa el frontend Vite, que envía solicitudes HTTP al backend Spring Boot. El backend valida el token, aplica los permisos de ADMIN, TEACHER o STUDENT y persiste los datos en PostgreSQL. Flyway aplica las migraciones incluidas en `src/main/resources/db/migration` cuando arranca Spring Boot. En Compose, la API se conecta al servicio PostgreSQL `postgres` dentro de la red de Compose.

Los permisos académicos se validan también en los servicios del backend: cursos asignados para docentes y matrícula activa para estudiantes. La protección visual de rutas del frontend no reemplaza las reglas del servidor.

## Roles y funciones

### ADMIN

- Crear y listar usuarios, cambiar su rol y activar o desactivar cuentas.
- Crear, editar y archivar cursos; asignar o quitar docentes.
- Matricular y retirar estudiantes.
- Consultar reportes administrativos agregados y detalles permitidos.

### TEACHER

- Consultar los cursos asignados.
- Gestionar módulos, lecciones y materiales registrados como enlaces.
- Crear y gestionar tareas; consultar entregas y calificarlas.
- Crear exámenes y preguntas, revisar intentos y calificar respuestas abiertas.
- Gestionar videoclases y asistencia de cursos asignados.
- Consultar reportes y estudiantes de sus cursos.

### STUDENT

- Consultar cursos con matrícula activa y su contenido publicado.
- Consultar tareas, enviar entregas y revisar sus resultados disponibles.
- Rendir exámenes y consultar sus intentos y calificaciones permitidas.
- Consultar videoclases y su propio historial de asistencia.

Los endpoints y permisos son la fuente efectiva de autorización. Las rutas disponibles se encuentran en los controladores bajo `src/main/java/com/lms`.

## Estructura

```text
src/main/java/com/lms/              API y módulos del backend
src/main/resources/                 Configuración y migraciones Flyway V1–V5
src/test/java/com/lms/              Pruebas automatizadas del backend
frontend/src/                       Aplicación React y pruebas frontend
database/local/init/                Inicialización de rol runtime para PostgreSQL local
database/supabase/                  Scripts de referencia/operación para Supabase
database/DATA_DICTIONARY.md         Diccionario del esquema PostgreSQL
scripts/run-backend.ps1             Inicio local del backend fuera de Docker
compose.yaml                        PostgreSQL y API para desarrollo local
compose.qa.yaml                     PostgreSQL QA aislado y API local en 8081
Dockerfile                          Imagen del backend
```

## Requisitos

- Java 21 para ejecutar el backend desde el host.
- Docker Desktop con Docker Compose, si se usa el entorno Compose.
- Node.js y npm compatibles con las dependencias declaradas en `frontend/package.json`.
- PowerShell en Windows para los comandos mostrados abajo.

## Configuración local

1. Copia `.env.example` a `.env` y completa **localmente** las contraseñas de PostgreSQL y `JWT_SECRET` con valores únicos. El ejemplo no contiene credenciales utilizables. No publiques `.env` ni reutilices estos secretos en Supabase u otros entornos.
2. `frontend/.env.example` documenta `VITE_API_URL`; por defecto, el frontend local apunta a `http://localhost:8080/api/v1`. No agregues secretos a variables `VITE_`: se incorporan al código entregado al navegador.
3. El bootstrap de administrador permanece deshabilitado por defecto. Habilítalo solo en una base local aislada, por un período breve, con credenciales de prueba; vuelve a deshabilitarlo al terminar.

El `.gitignore` excluye los archivos de entorno reales. `.dockerignore` también los excluye del contexto de build.

## Ejecutar con Docker Compose

Desde la raíz del proyecto, con Docker Desktop iniciado y `.env` configurado:

```powershell
docker compose up --build
```

Compose inicia PostgreSQL y la API. PostgreSQL se publica solo en `127.0.0.1:5432` y la API en `127.0.0.1:8080`. Al arrancar la API, Flyway aplica las migraciones a la base PostgreSQL local del proyecto. No uses este flujo para apuntar a una base remota.

## Ejecutar backend y frontend por separado

Para ejecutar Spring Boot desde Windows, inicia primero un PostgreSQL **local** accesible en el host y configura `.env` con una URL JDBC local. El script rechaza destinos remotos antes de iniciar Spring/Flyway:

```powershell
.\scripts\run-backend.ps1
```

En otra terminal, inicia Vite:

```powershell
cd frontend
npm install
npm run dev
```

Abre `http://localhost:5173`. Para una URL de API diferente, define `VITE_API_URL` en el entorno del proceso Vite; nunca incluyas secretos en ella.

## Entorno QA

`compose.qa.yaml` define un PostgreSQL QA separado, sin puerto PostgreSQL publicado en el host. La API QA se publica en `127.0.0.1:8081`; el bootstrap permanece deshabilitado por defecto. Este entorno requiere el archivo local ignorado `.env.localtest` y se inicia con:

```powershell
docker compose --project-name lmsiac-qa --env-file .env.localtest --file compose.qa.yaml up --build -d
```

Para usarlo desde Vite, define temporalmente `$env:VITE_API_URL = 'http://localhost:8081/api/v1'` en la terminal antes de iniciar `npm run dev -- --host 127.0.0.1 --port 5174 --strictPort`. No conectes QA a Supabase.

## Pruebas y build

Desde la raíz, las pruebas y verificación Maven se ejecutan con:

```powershell
.\mvnw.cmd clean verify
```

Desde `frontend/`:

```powershell
npm test
npm run build
```

Las cifras registradas en la última validación previa son 28 pruebas backend, 8 frontend y build frontend exitoso. No representan una ejecución durante esta actualización documental.

## API y Swagger

Con la API local ejecutándose:

- Base API: `http://localhost:8080/api/v1`
- Swagger UI: `http://localhost:8080/swagger-ui.html`
- Especificación OpenAPI: `http://localhost:8080/v3/api-docs`

Swagger está habilitado en la configuración actual de desarrollo. No publiques el servicio en Internet sin revisar la exposición de documentación y la configuración de producción.

## Alcance y pendientes

- Los materiales se registran como enlaces externos. Supabase Storage no está operativo y no hay carga de archivos implementada.
- No se encontró un flujo de recuperación de contraseña.
- Los tokens de sesión se guardan en `sessionStorage`; evalúa un mecanismo `HttpOnly` antes de exponer el servicio fuera del entorno local.
- No se encontró limitación de intentos de login.
- El endpoint de reporte docente incluye conteos globales de usuarios aunque el docente no ve esos indicadores en la interfaz. Este punto queda pendiente.
- La asistencia requiere una videoclase registrada; no crea por sí misma una reunión del proveedor.

## Seguridad y datos

- No guardes contraseñas, JWT, tokens, claves privadas ni credenciales reales en el repositorio, ejemplos, frontend o logs.
- Los valores de `.env` y `.env.localtest` son de uso local; los secretos no deben agregarse a Git. Rota cualquier valor que se haya publicado o compartido.
- El frontend solo debe recibir configuración pública. No uses claves Supabase `service_role` en variables `VITE_`.
- Flyway se ejecuta en el arranque de Spring según `application.properties`. Antes de iniciar, confirma que la URL sea la base local prevista. `scripts/run-backend.ps1` permite solo PostgreSQL local.
- No ejecutes manualmente los scripts de `database/supabase/` salvo en el proyecto y etapa previstos: algunos cambian roles, permisos, políticas o Storage.
- La configuración y los comandos de este README son para desarrollo local, no para producción.

---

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
