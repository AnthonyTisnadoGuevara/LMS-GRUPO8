# Preparar GitHub Actions y AWS OIDC para Kinesis

Esta guía corresponde a los workflows de demo integrados en `feature/preparacion-integracion-aws`. No despliega recursos por sí misma. La demo usa `terraform/demos/kinesis-video` y el módulo compartido `terraform/modules/kinesis-video`; crea un stream y dos políticas IAM con acceso limitado a su ARN. No levanta VPC, ECS, Aurora ni NAT, y no inicia transmisiones.

## Workflows unificados

| Archivo | Activación | Protecciones |
|---|---|---|
| `.github/workflows/ci.yml` | Push a `feature/**` o `develop`, PR a `develop`, o manual | Maven, frontend, Terraform sin backend remoto y pruebas Python con mocks. No usa OIDC ni llama AWS. |
| `.github/workflows/kinesis-demo-create.yml` | `workflow_dispatch` con `plan` o `apply`, desde `feature/preparacion-integracion-aws` | Plan OIDC de solo lectura. `apply` requiere escribir `APLICAR`, ambiente `kinesis-demo-apply`, gate habilitado y aprobación; aplica el plan guardado. |
| `.github/workflows/kinesis-demo-destroy.yml` | `workflow_dispatch`, desde `feature/preparacion-integracion-aws`, con confirmación `ELIMINAR demo` | Plan de destrucción OIDC de solo lectura; el job de destrucción requiere ambiente `kinesis-demo-destroy`, gate y aprobación; aplica el plan guardado. |
| `.github/workflows/cd.yml` | Push a ramas `feature/**` y PR a `develop`; despliegue ECS manual solo desde `develop` | El build automático no publica imagen. El despliegue requiere ambiente protegido y `CD_DEPLOYMENT_ENABLED=true`. |

Los dos flujos Kinesis comparten el grupo de concurrencia `kinesis-video-demo-demo` y el estado `kinesis-video-demo/demo/terraform.tfstate`; por eso no pueden operar sobre el mismo estado al mismo tiempo. Los artefactos de planes expiran en un día. La validación CI usa `terraform init -backend=false`; no requiere estado remoto ni credenciales AWS.

GitHub muestra `workflow_dispatch` cuando el workflow ya existe en la rama predeterminada, que actualmente es `main`. El PR preparado aquí apunta a `develop`; su aprobación e integración allí no publica por sí sola los workflows en `main`. Para despacharlos desde Actions, el equipo debe revisar y aprobar por separado la promoción de estos dos YAML a `main` mediante el proceso normal de PR. Luego se elige `feature/preparacion-integracion-aws` como referencia. Los gates, la confianza OIDC y los ambientes siguen rechazando cualquier otra rama. No se cambia la rama predeterminada ni se omiten controles.

## Configuración de GitHub

Crea los ambientes `kinesis-demo-apply` y `kinesis-demo-destroy` en Settings → Environments. En cada uno:

1. Añade revisores obligatorios y activa Prevent self-review; evita el bypass de administradores cuando esté disponible.
2. Restringe la rama autorizada a `feature/preparacion-integracion-aws`.
3. Añade la variable de ambiente `KINESIS_DEMO_APPROVAL_READY=true` solo después de verificar los revisores. Cada ambiente tiene su gate independiente.

Configura estas variables de repositorio en Settings → Secrets and variables → Actions → Variables:

| Variable | Propósito |
|---|---|
| `AWS_REGION` | Región AWS aprobada para el stream. |
| `TF_STATE_BUCKET` | Bucket S3 preexistente para el estado Terraform. |
| `TF_STATE_REGION` | Región del bucket de estado. |
| `KINESIS_STREAM_NAME` | Nombre aprobado del stream. |
| `KINESIS_RETENTION_HOURS` | Retención aprobada, en horas. |
| `AWS_ROLE_ARN_PLAN` | ARN real del rol OIDC de lectura/plan. |
| `AWS_ROLE_ARN_APPLY` | ARN real del rol OIDC de escritura; úsalo solo tras aprobación. |

No almacenes access keys, contraseñas ni credenciales AWS en GitHub, el repositorio o los logs. El flujo ECS/ECR utiliza por separado `AWS_ROLE_TO_ASSUME` y las variables declaradas en `docs/cd.md`.

## Ejecución supervisada

Para crear:

1. En Actions, ejecuta `Terraform - crear demo Kinesis Video` en la rama indicada y selecciona `plan` o `apply`.
2. Si eliges `apply`, escribe exactamente `APLICAR`. Revisa el plan y el resumen antes de aprobar `kinesis-demo-apply`.
3. El job aprobado descarga y aplica el mismo plan. No inicia productor ni transmisión.

Para eliminar:

1. Ejecuta `Terraform - eliminar demo Kinesis Video` y escribe exactamente `ELIMINAR demo`.
2. Revisa el resumen y el artefacto del plan. Confirma que solo enumere el stream y las dos políticas de demo.
3. Un revisor distinto aprueba `kinesis-demo-destroy`; el job usa OIDC y aplica el plan de destrucción guardado. El bucket y el estado Terraform quedan fuera del demo y no se eliminan.

## Proveedor OIDC y roles IAM

Comprueba si AWS IAM ya tiene el proveedor `token.actions.githubusercontent.com`; no crees uno duplicado. Su audiencia debe ser `sts.amazonaws.com`. No uses usuarios IAM ni claves permanentes.

La confianza del rol de plan debe aceptar únicamente este sujeto (IDs actuales del repositorio):

```text
repo:AnthonyTisnadoGuevara@231799337/LMS-GRUPO8@1490662437:ref:refs/heads/feature/preparacion-integracion-aws
```

El rol de escritura debe aceptar solo los dos sujetos de ambientes protegidos:

```text
repo:AnthonyTisnadoGuevara@231799337/LMS-GRUPO8@1490662437:environment:kinesis-demo-apply
repo:AnthonyTisnadoGuevara@231799337/LMS-GRUPO8@1490662437:environment:kinesis-demo-destroy
```

Restringe los deployment branches de ambos ambientes a la misma rama. Si el repositorio cambia de dueño, nombre o configuración OIDC, verifica los IDs y sujetos actuales antes de guardar la confianza. En ambos roles, el proveedor es `arn:aws:iam::<ACCOUNT_ID>:oidc-provider/token.actions.githubusercontent.com`; reemplaza el marcador por el ARN real, sin inventar identificadores.

Plantilla de confianza del rol de plan (para el rol de escritura, usa como `sub` la lista de los dos sujetos de ambiente anteriores):

```json
{
  "Version": "2012-10-17",
  "Statement": [{
    "Effect": "Allow",
    "Principal": {
      "Federated": "arn:aws:iam::<ACCOUNT_ID>:oidc-provider/token.actions.githubusercontent.com"
    },
    "Action": "sts:AssumeRoleWithWebIdentity",
    "Condition": { "StringEquals": {
      "token.actions.githubusercontent.com:aud": "sts.amazonaws.com",
      "token.actions.githubusercontent.com:sub": "repo:AnthonyTisnadoGuevara@231799337/LMS-GRUPO8@1490662437:ref:refs/heads/feature/preparacion-integracion-aws"
    }}
  }]
}
```

El rol de plan necesita leer el objeto de estado y permisos S3 sobre el archivo `.tflock` para bloquearlo. Solo el rol de escritura puede escribir el objeto de estado; ninguno puede borrar el bucket ni el objeto de estado. Sustituye `<TF_STATE_BUCKET>`, `<ACCOUNT_ID>`, `<REGION>` y `<STREAM_NAME>` por valores aprobados. Las políticas son ejemplos para revisar con IAM; si el bucket usa una clave KMS administrada por el cliente, añade solo los permisos de esa clave.

Ejemplo de permisos de estado compartidos por ambos roles:

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": "s3:ListBucket",
      "Resource": "arn:aws:s3:::<TF_STATE_BUCKET>",
      "Condition": { "StringLike": { "s3:prefix": ["kinesis-video-demo/demo/terraform.tfstate", "kinesis-video-demo/demo/terraform.tfstate.tflock"] } }
    },
    {
      "Effect": "Allow",
      "Action": "s3:GetObject",
      "Resource": "arn:aws:s3:::<TF_STATE_BUCKET>/kinesis-video-demo/demo/terraform.tfstate"
    },
    {
      "Effect": "Allow",
      "Action": ["s3:GetObject", "s3:PutObject", "s3:DeleteObject"],
      "Resource": "arn:aws:s3:::<TF_STATE_BUCKET>/kinesis-video-demo/demo/terraform.tfstate.tflock"
    }
  ]
}
```

El rol de plan, además, necesita `kinesisvideo:DescribeStream` y `kinesisvideo:ListTagsForStream` sobre `arn:aws:kinesisvideo:<REGION>:<ACCOUNT_ID>:stream/<STREAM_NAME>/*`, y lectura IAM (`iam:GetPolicy`, `iam:GetPolicyVersion`, `iam:ListPolicyVersions`) de `LMSKinesisDemoProducer` y `LMSKinesisDemoViewer`.

El rol de escritura requiere permisos Kinesis para el stream indicado (`CreateStream`, `DescribeStream`, `DeleteStream`, `UpdateStream`, `UpdateDataRetention`, `TagStream`, `UntagStream`, `ListTagsForStream`) y gestión de versiones de esas dos políticas (`iam:CreatePolicy`, `iam:DeletePolicy`, `iam:GetPolicy`, `iam:GetPolicyVersion`, `iam:ListPolicyVersions`, `iam:CreatePolicyVersion`, `iam:DeletePolicyVersion`). Limita Kinesis al ARN del stream y IAM a los ARNs `arn:aws:iam::<ACCOUNT_ID>:policy/LMSKinesisDemoProducer` y `.../LMSKinesisDemoViewer`. No concedas `iam:AttachRolePolicy`, `iam:PassRole` ni `AdministratorAccess`.

Las políticas de aplicación creadas por Terraform no se adjuntan automáticamente a identidades. Un administrador debe revisar y adjuntar la política productora al rol que use la demostración local, si y solo si se autoriza una transmisión.

## Requisitos pendientes

- [ ] Crear ambos ambientes con revisores independientes y variable `KINESIS_DEMO_APPROVAL_READY=true` después de revisar sus reglas.
- [ ] Configurar variables de repositorio con valores reales aprobados.
- [ ] Confirmar el proveedor GitHub OIDC y crear los roles IAM de mínimo alcance.
- [ ] Verificar en un análisis IAM que las acciones y el estado coincidan con la versión fijada del proveedor Terraform.
- [ ] Aprobar e integrar la rama antes de despachar manualmente workflows desde Actions.

No se ha ejecutado `terraform apply` ni `terraform destroy`, ni se han creado recursos en AWS.

Referencias: [GitHub Actions OIDC con AWS](https://docs.github.com/en/actions/how-tos/secure-your-work/security-harden-deployments/oidc-in-aws), [Environments protegidos](https://docs.github.com/en/actions/how-tos/deploy/configure-and-manage-deployments/manage-environments), [IAM para Kinesis Video Streams](https://docs.aws.amazon.com/service-authorization/latest/reference/list_kinesis-video-streams.html), [IAM para managed policies](https://docs.aws.amazon.com/service-authorization/latest/reference/list_iam.html), [Terraform S3 backend](https://developer.hashicorp.com/terraform/language/backend/s3).
