# Demostración independiente de Kinesis Video Streams

Esta raíz Terraform crea exclusivamente un `aws_kinesis_video_stream` mediante el módulo compartido `terraform/modules/kinesis-video`. No depende de Networking, Aurora, ECS, ALB, NAT Gateway ni de otras capas LMS. No inicia transmisiones de video.

## Preparación local

1. Defina región, nombre único del stream y retención en una copia local de `terraform.tfvars.example`.
2. Configure un backend S3 remoto aprobado a partir de `backend.hcl.example`. El objeto de estado de esta demo es `kinesis-video-demo/terraform.tfstate`; no comparta ese key con otros entornos.
3. Ejecute desde este directorio `terraform init -backend-config=backend.hcl`, `terraform validate` y `terraform plan`.
4. Revise el plan. Para crear recursos, utilice el workflow manual con operación `apply` y la aprobación del entorno protegido de GitHub.
5. Después de la presentación, ejecute el workflow manual de eliminación, confirme `CONFIRMAR` y apruebe el entorno protegido de destrucción.

El ejemplo de variables contiene marcadores para que se sustituyan antes de planificar. No almacene credenciales allí. Terraform AWS Provider obtiene credenciales mediante OIDC en Actions o la cadena de credenciales AWS local.

## Workflows

`kinesis-demo-create.yml` es manual. Siempre genera un plan; la operación `apply` requiere confirmación textual y el entorno GitHub `kinesis-demo-apply` configurado con revisores obligatorios. Sin ambos requisitos no continúa a la aplicación.

`kinesis-demo-destroy.yml` es manual. Muestra primero un plan de destrucción y solo ejecuta `terraform destroy` si la persona solicitante escribe `CONFIRMAR` y un revisor aprueba el entorno `kinesis-demo-destroy`. El estado remoto dedicado limita el alcance a los recursos gestionados por esta raíz.

GitHub requiere que el archivo de un workflow `workflow_dispatch` esté en la rama por defecto para ofrecer la opción Run workflow en la interfaz. Esta entrega no cambia esa rama; los workflows quedan en esta rama de demostración y necesitarán ser habilitados allí para iniciarse desde la interfaz.

## Configuración pendiente en GitHub y AWS

Configurar variables de repositorio `AWS_REGION`, `AWS_ROLE_ARN_PLAN`, `AWS_ROLE_ARN_APPLY` y `TF_STATE_BUCKET`. El rol de plan debe usar confianza OIDC para este repositorio y rama y permisos mínimos de lectura del backend/estado. El rol de aplicación debe confiar en OIDC y restringir las acciones de Kinesis Video Streams al stream de demostración, además de leer/escribir/bloquear el estado S3. No se incluyen ARN ni identificadores ficticios.

Crear los entornos `kinesis-demo-apply` y `kinesis-demo-destroy` con revisores requeridos y restringir sus despliegues a `feature/terraform-kinesis-demo`. GitHub solo aplica aprobación si la protección está configurada en los ajustes del entorno.

El bucket de estado debe existir antes de ejecutar los workflows; debe habilitar versionado, cifrado y acceso restringido. El backend usa bloqueo nativo S3 (`use_lockfile`), no DynamoDB. La política OIDC debe permitir asumir el rol desde GitHub Actions sin claves permanentes y limitar el sujeto a este repositorio, el entorno protegido y la referencia aprobada.

## Costos y alcance

No se despliegan recursos auxiliares. Kinesis Video Streams cobra según volumen de datos ingeridos, consumidos y almacenados; no tiene capa gratuita. Sin transmisión, consumo y con retención cero no se generan cargos por esos volúmenes, aunque compruebe precios y características de la región antes de la demostración. El uso de una clave KMS administrada por el cliente puede generar cargos de KMS. El bucket S3 de estado genera costos de almacenamiento, solicitudes y versiones; GitHub-hosted runners están sujetos a cuotas del repositorio. Consulte [precios de Kinesis Video Streams](https://aws.amazon.com/kinesis/video-streams/pricing/) y [preguntas frecuentes de facturación](https://aws.amazon.com/kinesis/video-streams/faqs/).

Variables adicionales requeridas: `KINESIS_STREAM_NAME` y `KINESIS_RETENTION_HOURS`. El rol de plan requiere `sts:GetCallerIdentity`, lectura del estado S3 y permisos para crear/eliminar el objeto `.tflock`; no debe tener permisos para crear ni eliminar streams. El rol de aplicacion necesita operaciones de Kinesis Video Streams para crear, consultar, actualizar, etiquetar y eliminar el stream, limitadas a los recursos aprobados, ademas de acceso al estado y su lockfile.

Los entornos protegidos tambien requieren `KINESIS_DEMO_APPROVAL_READY=true`, configurado solo despues de establecer revisores obligatorios y reglas de rama. El workflow comprueba esa variable antes de autenticarse con el rol de aplicacion.
