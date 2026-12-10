# Pipeline Terraform para demo Kinesis Video

Esta demo es independiente del servicio ECS/ECR y del frontend. Reutiliza `terraform/modules/kinesis-video` para crear un stream en `terraform/demos/kinesis-video` y declara dos políticas IAM limitadas al ARN de ese stream. No crea ni modifica VPC, NAT, ALB, ECS, Aurora, backups, snapshots ni el bucket del estado. No transmite video ni adjunta las políticas a roles.

La configuración de GitHub Environments, variables y OIDC está en [Preparar GitHub Actions y AWS OIDC para Kinesis](github-aws-oidc-kinesis.md).

## Workflows

| Archivo | Activación | Acciones |
|---|---|---|
| `.github/workflows/ci.yml` | Push a `feature/**` o `develop`, PR a `develop`, o manual | Terraform fmt, init sin backend remoto, validate, test y pruebas Python con mocks. No asume roles AWS. |
| `.github/workflows/kinesis-demo-create.yml` | `workflow_dispatch` desde `feature/consolidacion-final-lms`; operación `plan` o `apply` | Muestra el plan; para apply pide confirmación, aprobación protegida y aplica el plan revisado. |
| `.github/workflows/kinesis-demo-destroy.yml` | `workflow_dispatch` desde `feature/consolidacion-final-lms`; exige `ELIMINAR demo` | Guarda y muestra plan destroy; exige aprobación separada y aplica ese plan guardado. |

Los workflows manuales usan un grupo de concurrencia compartido y estado S3 aislado en `kinesis-video-demo/demo/terraform.tfstate`, con `use_lockfile=true`. La operación de borrado no elimina el bucket ni el objeto de estado. GitHub mostrará `workflow_dispatch` cuando los YAML estén presentes en la rama predeterminada; después de la integración, selecciona la rama indicada.

## Recursos de la demo

- Un stream Kinesis Video Streams. Nombre, región y retención se configuran mediante variables de workflow.
- Una política de productor, limitada a `DescribeStream`, `GetDataEndpoint` y `PutMedia` sobre el ARN del stream.
- Una política de lector, limitada a las acciones de consulta de medios sobre el mismo stream.

Las políticas IAM no se adjuntan automáticamente. No se crea productor ni se transmite tráfico automáticamente. El demo no declara el bucket del estado como recurso.

## Valores de configuración pendientes

Configura en GitHub las variables reales `AWS_REGION`, `TF_STATE_BUCKET`, `TF_STATE_REGION`, `KINESIS_STREAM_NAME`, `KINESIS_RETENTION_HOURS`, `AWS_ROLE_ARN_PLAN` y `AWS_ROLE_ARN_APPLY`. Crea los ambientes protegidos `kinesis-demo-apply` y `kinesis-demo-destroy` con revisores independientes, gate `KINESIS_DEMO_APPROVAL_READY=true` y rama permitida `feature/consolidacion-final-lms`. Configura proveedor OIDC y roles IAM restringidos según [la guía de OIDC](github-aws-oidc-kinesis.md).

No se ejecutaron `apply` ni `destroy`, no se han creado recursos reales AWS y no se inició transmisión.