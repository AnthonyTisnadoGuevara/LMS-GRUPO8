# Cómputo de LMSIAC

El módulo `compute` publica el backend Spring Boot mediante Amazon ECR, Amazon ECS con AWS Fargate y un Application Load Balancer HTTPS. Las tareas se distribuyen entre las dos subredes privadas de aplicaciones; el balanceador utiliza las dos subredes públicas.

## Recursos administrados

- Repositorio privado de Amazon ECR para la imagen de la API, con etiquetas inmutables y análisis al subir imágenes.
- Clúster, definición de tarea Fargate y servicio ECS para el contenedor Spring Boot, que escucha en TCP 8080.
- Application Load Balancer público con listener HTTPS en TCP 443 y grupo de destino HTTP en TCP 8080. La comprobación de estado usa `/swagger-ui/index.html`, ruta disponible en la configuración del backend.
- Grupo de CloudWatch Logs con retención configurable.
- Rol de ejecución de tareas con la política administrada de ejecución ECS y permiso `secretsmanager:GetSecretValue` limitado a los ARN proporcionados.
- Endpoints VPC privados para ECR API, ECR Docker, CloudWatch Logs y Secrets Manager, además del endpoint Gateway de S3 usado para obtener capas de imágenes.
- Reglas de Security Group que permiten HTTPS entre las tareas y el Security Group de los endpoints, además de HTTPS hacia la lista administrada regional de S3 para descargar las capas ECR. La regla existente de la API hacia PostgreSQL se conserva.

El módulo consume las dos subredes públicas, las dos subredes privadas de aplicaciones, las tablas de rutas privadas, la VPC y los Security Groups de Networking y Security. No crea ni modifica PostgreSQL.

## Configuración de ejecución

La imagen debe construirse desde el `Dockerfile` de la raíz y publicarse previamente en el repositorio ECR con la etiqueta indicada. El módulo no construye ni publica imágenes.

La definición de tarea usa las variables de entorno reconocidas por `application.properties`: `SERVER_PORT`, `FRONTEND_ORIGIN`, `SUPABASE_DB_URL`, `SUPABASE_DB_USERNAME`, `SUPABASE_DB_PASSWORD`, `DB_MIGRATION_USERNAME`, `DB_MIGRATION_PASSWORD` y `JWT_SECRET`. Las credenciales y la clave JWT se referencian mediante ARN individuales de AWS Secrets Manager; sus valores no se almacenan en Terraform.

La aplicación ejecuta Flyway al iniciar. Por ello, la URL JDBC y las credenciales configuradas deben corresponder a una base PostgreSQL autorizada y alcanzable desde la capa de datos por el Security Group existente. Este módulo no proporciona una base de datos ni cambia el destino de la aplicación. No use credenciales de producción ni de Supabase para pruebas o despliegues de validación.

El listener HTTPS requiere un certificado ACM de la misma región. La imagen, certificado, origen CORS, capacidad Fargate, cantidad de tareas, retención de logs y ARN de secretos son entradas obligatorias para no asumir decisiones operativas. Los endpoints de interfaz generan cargos de AWS por hora y por transferencia; el endpoint Gateway de S3 no tiene cargo horario de endpoint.

La prueba `compute.tftest.hcl` utiliza un proveedor simulado y valores ficticios limitados al contexto de prueba. No crea recursos AWS ni valida la existencia de una imagen, certificado, secretos o cuenta reales.
