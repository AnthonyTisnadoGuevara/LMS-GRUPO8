# Pipeline Terraform para demo Kinesis Video

Esta demo es independiente del servicio ECS/ECR y del frontend. Reutiliza `terraform/modules/kinesis-video` para crear un stream en `terraform/demos/kinesis-video` y declara dos políticas IAM limitadas al ARN de ese stream. No crea ni modifica VPC, NAT, ALB, ECS, Aurora, backups, snapshots ni el bucket del estado. No transmite video ni adjunta las políticas a roles.

La configuración de GitHub Environments, variables y OIDC está en [Preparar GitHub Actions y AWS OIDC para Kinesis](github-aws-oidc-kinesis.md).

## Workflows

| Archivo | Activación | Acciones |
|---|---|---|
| `.github/workflows/ci.yml` | Push a `feature/**` o `develop`, PR a `develop`, o manual | Terraform fmt, init sin backend remoto, validate, test y pruebas Python con mocks. No asume roles AWS. |
| `.github/workflows/kinesis-demo-create.yml` | `workflow_dispatch` desde `feature/preparacion-integracion-aws`; operación `plan` o `apply` | Muestra el plan; para apply pide confirmación, aprobación protegida y aplica el plan revisado. |
| `.github/workflows/kinesis-demo-destroy.yml` | `workflow_dispatch` desde `feature/preparacion-integracion-aws`; exige `ELIMINAR demo` | Guarda y muestra plan destroy; exige aprobación separada y aplica ese plan guardado. |

Los workflows manuales usan un grupo de concurrencia compartido y estado S3 aislado en `kinesis-video-demo/demo/terraform.tfstate`, con `use_lockfile=true`. La operación de borrado no elimina el bucket ni el objeto de estado. La rama predeterminada del repositorio es `main`; el PR de preparación apunta a `develop`, por lo que hará falta una promoción separada y aprobada de los dos YAML a `main` para que GitHub muestre `workflow_dispatch`. Luego se selecciona `feature/preparacion-integracion-aws`, la única referencia permitida por los gates.

## Recursos de la demo

- Un stream Kinesis Video Streams. Nombre, región y retención se configuran mediante variables de workflow.
- Una política de productor, limitada a `DescribeStream`, `GetDataEndpoint` y `PutMedia` sobre el ARN del stream.
- Una política de lector, limitada a las acciones de consulta de medios sobre el mismo stream.

Las políticas IAM no se adjuntan automáticamente. No se crea productor ni se transmite tráfico automáticamente. El demo no declara el bucket del estado como recurso.

## Valores de configuración pendientes

Configura en GitHub las variables reales `AWS_REGION`, `TF_STATE_BUCKET`, `TF_STATE_REGION`, `KINESIS_STREAM_NAME`, `KINESIS_RETENTION_HOURS`, `AWS_ROLE_ARN_PLAN` y `AWS_ROLE_ARN_APPLY`. Crea los ambientes protegidos `kinesis-demo-apply` y `kinesis-demo-destroy` con revisores independientes, gate `KINESIS_DEMO_APPROVAL_READY=true` y rama permitida `feature/preparacion-integracion-aws`. Configura proveedor OIDC y roles IAM restringidos según [la guía de OIDC](github-aws-oidc-kinesis.md).

No se ejecutaron `apply` ni `destroy`, no se han creado recursos reales AWS y no se inició transmisión.

## Secuencia controlada posterior a la aprobación

1. Revisar y aprobar la publicación de los workflows en `main`; configurar proveedor OIDC, roles, variables y ambientes protegidos con valores reales autorizados.
2. Desde Actions, seleccionar `feature/preparacion-integracion-aws` y ejecutar `Terraform - crear demo Kinesis Video` en modo `plan`. Revisar que el alcance incluya solo el stream y sus dos políticas IAM.
3. En una ejecución separada, elegir `apply`, escribir `APLICAR` y esperar la aprobación del ambiente `kinesis-demo-apply`. Verificar la creación antes de continuar.
4. Preparar el productor local, archivo de video y permisos temporales autorizados. Transmitir hasta 60 segundos con `python demos/kinesis-video-client/producer.py --file <archivo-local> --stream <nombre-aprobado> --region <region-aprobada> --duration-seconds 60`.
5. Consultar las métricas y fragmentos con `python demos/kinesis-video-client/metrics.py --stream <nombre-aprobado> --region <region-aprobada> --minutes 10 --wait-seconds 60 --check-fragments`.
6. Al terminar la presentación, ejecutar `Terraform - eliminar demo Kinesis Video`, escribir exactamente `ELIMINAR demo`, revisar el plan de destrucción y esperar la aprobación independiente de `kinesis-demo-destroy`.
7. Verificar que el stream y solo sus políticas IAM de demostración ya no existan. Mantener el bucket y el estado Terraform.

Los comandos del productor y métricas se ejecutan localmente con identidad temporal autorizada y solo durante la presentación; no se ejecutan desde los workflows automáticamente. Esta secuencia queda pendiente de configuración y autorización.
