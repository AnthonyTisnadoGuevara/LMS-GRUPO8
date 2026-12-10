# Pipeline Terraform para demo Kinesis Video

Esta infraestructura es independiente de la aplicación ECS/ECR del workflow `cd.yml` y del workflow CI. Se limita a un stream temporal de Amazon Kinesis Video Streams y dos políticas IAM específicas para ese stream. No crea ni modifica VPC, NAT Gateway, ALB, ECS, Aurora, backups, snapshots ni el bucket que guarda el estado Terraform. No inicia productores, consumidores ni transmisiones de video.

## Workflows

| Workflow | Activación | Acciones |
|---|---|---|
| `.github/workflows/terraform-validate.yml` | Push a `feature/github-actions-cd` si cambia Terraform o el workflow; PR hacia `develop` con esos cambios; también manual. | `terraform fmt -check`, `init -backend=false`, `validate` y `test` con proveedor AWS simulado. No usa OIDC ni AWS. |
| `.github/workflows/kinesis-demo-deploy.yml` | Solo `workflow_dispatch` desde `feature/github-actions-cd`. | Valida configuración y compuerta, asume rol OIDC, muestra un plan y guarda el plan por 24 horas. `aplicar` espera el ambiente protegido `kinesis-demo-apply` y aplica exactamente el plan aprobado. |
| `.github/workflows/kinesis-demo-destroy.yml` | Solo `workflow_dispatch` desde `feature/github-actions-cd`. | Exige ambiente `demo` y escribir exactamente `ELIMINAR demo`; presenta `terraform plan -destroy`; el job `destruir` requiere la aprobación independiente `kinesis-demo-destroy` y aplica únicamente el plan aprobado. |

Terraform aplica un plan de destrucción guardado con `terraform apply destroy.tfplan`: Terraform no acepta un archivo de plan guardado como argumento de `terraform destroy`. Así la acción posterior a la aprobación ejecuta el plan de destrucción que se presentó para revisión, sin recalcular una lista distinta de recursos.

GitHub solo ofrece `workflow_dispatch` cuando el workflow ya existe en la rama predeterminada. Como esta tarea no fusiona ramas, esos dos flujos manuales estarán disponibles después de que el equipo integre los YAML mediante su revisión. Al ejecutarlos, selecciona `feature/github-actions-cd` como rama; los jobs rechazan cualquier otra referencia. La validación automática por push en esa rama y por PR hacia `develop` sí queda lista en esta rama.

Los dos workflows manuales usan el mismo grupo de concurrencia `terraform-kinesis-demo` y bloqueo de estado nativo S3 (`use_lockfile=true`). El estado queda aislado en `kinesis-demo/demo/terraform.tfstate`. El artefacto del plan no contiene el estado y expira en un día. Si el estado cambia después del plan, Terraform rechazará el plan obsoleto.

## Módulo de demostración

Ruta: `infra/terraform/kinesis-demo`.

- Crea un stream `lms-kinesis-demo` con retención de datos desactivada (`data_retention_in_hours = 0`).
- Crea políticas IAM separadas y limitadas al ARN de ese stream: una para publicar y otra para consultar video. Las políticas **no se adjuntan** a usuarios, roles ni servicios; un administrador debe decidir si un consumidor real las necesita.
- La prueba Terraform usa un ID de cuenta ficticio únicamente como dato de fixture con el proveedor AWS simulado; no es una credencial ni se envía a AWS.
- Solo admite el ambiente `demo`; el flujo no puede apuntar accidentalmente a `staging` o `production`.
- No configura cámaras, productores, consumidores ni generación de tráfico.

El destroy actúa únicamente sobre los recursos en este módulo y en su estado propio. El bucket S3 del estado es un prerrequisito persistente externo al módulo, no se declara en Terraform y no se elimina. No hay recursos de backup o snapshot que el workflow pueda borrar.

## Configuración requerida en GitHub

El administrador debe crear primero un bucket S3 privado y persistente para estados Terraform, con cifrado, versionado y bloqueo de acceso público. No usar el bucket de datos del LMS. El rol OIDC debe tener permisos mínimos para leer/escribir/bloquear solo las claves `kinesis-demo/*` del bucket configurado, leer el proveedor AWS y administrar el stream y las políticas IAM del patrón `LMSKinesisDemo-*`. Para listar/crear un stream, AWS puede exigir `Resource: "*"`; restringir las demás operaciones a los ARN de los recursos de demostración siempre que la acción lo permita. No usar `AdministratorAccess`.

Configurar estas **variables de repositorio**. Ningún valor de cuenta, región, bucket o rol está inventado en el repositorio.

| Variable | Valor requerido |
|---|---|
| `AWS_REGION` | Región real en la que se creará el stream. |
| `AWS_ACCOUNT_ID` | ID de 12 dígitos de la cuenta AWS. |
| `AWS_ROLE_TO_ASSUME` | ARN del rol IAM para las credenciales temporales OIDC. |
| `TF_STATE_BUCKET` | Bucket S3 persistente existente para Terraform state. |
| `TF_STATE_REGION` | Región donde reside ese bucket. |
| `KINESIS_APPLY_GATE_ENABLED` | Mantener ausente/distinto de `true` hasta configurar el ambiente protegido de creación. |
| `KINESIS_DESTROY_GATE_ENABLED` | Mantener ausente/distinto de `true` hasta configurar el ambiente protegido de eliminación. |

Crear manualmente los ambientes GitHub **antes** de habilitar sus compuertas:

1. `kinesis-demo-apply`, con revisores obligatorios; después configurar `KINESIS_APPLY_GATE_ENABLED=true`.
2. `kinesis-demo-destroy`, con revisores obligatorios distintos; después configurar `KINESIS_DESTROY_GATE_ENABLED=true`.

El job de Terraform no puede comprobar mediante `GITHUB_TOKEN` que un ambiente tenga revisores. Por eso los flags deben habilitarse solo después de revisar sus reglas; con la variable ausente o distinta de `true`, el workflow falla antes de solicitar el rol AWS. La aprobación del ambiente ocurre antes de que arranque el job que ejecuta `apply`.

### Confianza OIDC del rol

Habilitar el proveedor GitHub OIDC `token.actions.githubusercontent.com` en AWS si aún no existe. La relación de confianza debe aceptar únicamente este repositorio y los sujetos necesarios para planificar y aprobar cada operación:

```text
repo:AnthonyTisnadoGuevara/LMS-GRUPO8:ref:refs/heads/feature/github-actions-cd
repo:AnthonyTisnadoGuevara/LMS-GRUPO8:environment:kinesis-demo-apply
repo:AnthonyTisnadoGuevara/LMS-GRUPO8:environment:kinesis-demo-destroy
```

El sujeto con `environment:` solo se usa después de pasar la protección del ambiente respectivo. Configurar el `aud` como `sts.amazonaws.com`. No crear access keys permanentes. Los workflows solo conceden `contents: read` y `id-token: write` a los jobs que requieren AWS; la validación Terraform no tiene permiso OIDC.

## Costos y limitaciones

- La demostración no levanta cómputo, NAT, ALB ni base de datos, y no transmite video. La ingesta, consumo, almacenamiento y transferencia de video pueden generar cargos si alguien conecta productores o lectores; la retención cero reduce almacenamiento retenido, pero no es un límite de gasto.
- El bucket de estado puede tener cargos de almacenamiento y solicitudes S3. GitHub Actions puede consumir minutos/almacenamiento de artefactos.
- Una vez habilitados los ambientes, el workflow de despliegue crea un stream y dos políticas IAM de demostración; deben eliminarse manualmente con el workflow protegido cuando ya no se requieran.
- La configuración todavía no está operativa en AWS hasta que el administrador configure bucket, variables, rol OIDC y revisores. No se han ejecutado `apply` ni `destroy`, ni creado recursos reales.

Referencias: [precios de Kinesis Video Streams](https://aws.amazon.com/kinesis/video-streams/pricing/), [recurso Terraform de Kinesis Video](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/kinesis_video_stream), [GitHub Actions con OIDC en AWS](https://docs.github.com/en/actions/how-tos/secure-your-work/security-harden-deployments/oidc-in-aws).
