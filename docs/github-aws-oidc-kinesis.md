# Preparar GitHub Actions y AWS OIDC para Kinesis

Esta guía prepara los requisitos para usar los workflows de Terraform de la demo. **No ejecuta operaciones AWS**. La infraestructura existente se limita al stream `lms-kinesis-demo` y las dos políticas IAM de productor/lector declaradas en `infra/terraform/kinesis-demo`; no incluye ECS, VPC, Aurora, NAT, ALB, backups ni transmisión de video.

## 1. Identificar los workflows y sus protecciones

| Nombre visible en Actions | Archivo | Activación | Environment protegido |
|---|---|---|---|
| Validar Terraform AWS LMS | `.github/workflows/terraform-validate.yml` | Push a `feature/github-actions-cd` cuando cambian archivos Terraform; PR a `develop`; ejecución manual. | Ninguno. Solo pruebas locales con backend deshabilitado y proveedor AWS simulado. |
| Terraform · desplegar demo Kinesis Video | `.github/workflows/kinesis-demo-deploy.yml` | Solo `workflow_dispatch`, rama `feature/github-actions-cd`. | `kinesis-demo`, en el job `aplicar`, después de mostrar el plan. |
| Terraform · eliminar demo Kinesis Video | `.github/workflows/kinesis-demo-destroy.yml` | Solo `workflow_dispatch`, rama `feature/github-actions-cd`; exige escribir `ELIMINAR demo`. | `kinesis-demo`, en el job `destruir`, después de mostrar el plan de destrucción. |

Crear **un Environment** con el nombre exacto `kinesis-demo`. Ambos jobs destructivos/de escritura usan el mismo grupo de revisores, pero GitHub pide aprobación por separado en cada ejecución. El Environment no se usa en los jobs `plan`; estos producen el plan, que se revisa antes de aprobar el job `aplicar` o `destruir`.

### Configurar el Environment `kinesis-demo`

1. En el repositorio, abre **Settings → Environments → New environment** y escribe `kinesis-demo`.
2. En **Deployment protection rules**, activa **Required reviewers** y agrega a las personas responsables de aprobar operaciones sobre AWS. GitHub permite hasta seis revisores y basta la aprobación de uno; el equipo debe elegir responsables que puedan revisar planes de creación y destrucción.
3. Activa **Prevent self-review** para impedir que quien inició el flujo apruebe su propio job. Desactiva el bypass de administradores cuando la opción esté disponible.
4. En **Deployment branches and tags**, permite únicamente la rama `feature/github-actions-cd`. No uses `All branches`.
5. Guarda el Environment antes de configurar los flags de habilitación indicados abajo.

Los jobs `aplicar` y `destruir` declaran `environment: name: kinesis-demo`. La protección del Environment es la pausa de aprobación real; los flags adicionales son compuertas para que una configuración incompleta falle cerrada. En este repositorio público, GitHub permite configurar required reviewers; si cambia a privado, comprueba que el plan de GitHub mantenga esa regla disponible.

## 2. Variables de repositorio en GitHub

Abre **Settings → Secrets and variables → Actions → Variables** y crea estas variables. Son valores de configuración, no credenciales. No pongas access keys, tokens, contraseñas ni JSON de credenciales en variables o secretos de GitHub.

| Variable | Valor requerido | Consumida por |
|---|---|---|
| `AWS_REGION` | Región AWS autorizada para la demo. | Plan y apply/destroy. |
| `AWS_ACCOUNT_ID` | ID real de 12 dígitos de la cuenta de destino. | Planes y construcción de ARN del módulo. |
| `KINESIS_PLAN_ROLE_TO_ASSUME` | ARN real del rol IAM OIDC de solo lectura para los jobs `plan`. | Jobs `plan`/`plan-destroy`; no permite crear ni eliminar recursos. |
| `KINESIS_AWS_ROLE_TO_ASSUME` | ARN real del rol IAM OIDC de escritura para apply/destroy. | Solo jobs `aplicar`/`destruir`, después de aprobación. |
| `TF_STATE_BUCKET` | Nombre del bucket S3 persistente, ya creado para estados Terraform. | Init y operaciones Terraform. |
| `TF_STATE_REGION` | Región del bucket de estado. | Backend S3. |
| `KINESIS_APPLY_GATE_ENABLED` | Omitir o dejar distinto de `true` hasta terminar configuración y revisión; habilitar con `true` al estar listo. | Preflight de despliegue. |
| `KINESIS_DESTROY_GATE_ENABLED` | Omitir o dejar distinto de `true` hasta terminar configuración y revisión; habilitar con `true` al estar listo. | Preflight de eliminación. |

Los valores de `AWS_REGION`, cuenta, bucket y roles no están fijados en el repositorio. `KINESIS_PLAN_ROLE_TO_ASSUME` y `KINESIS_AWS_ROLE_TO_ASSUME` son independientes de `AWS_ROLE_TO_ASSUME`, que conserva la configuración previa del pipeline ECS/ECR. No cambies esa variable ECS al configurar Kinesis. La separación impide que un job `plan` disponga de permisos para mutar recursos.

El backend espera el estado en `kinesis-demo/demo/terraform.tfstate` y usa bloqueo S3 nativo (`use_lockfile=true`). El bucket debe existir previamente, ser privado, tener versionado y cifrado. No forma parte del módulo y no puede borrarlo este workflow. El rol solo necesita leer/escribir ese objeto y gestionar su lock file, no crear ni eliminar el bucket.

## 3. Cómo ejecutar y supervisar

Los archivos de workflow manual deben estar primero en la **rama predeterminada** para que GitHub los muestre en Actions. Cuando se integren mediante el PR aprobado, abre **Actions**, selecciona por nombre el workflow y pulsa **Run workflow**. En el selector de rama escoge `feature/github-actions-cd`; el job rechaza otras ramas.

### Desplegar

1. Ejecuta **Terraform · desplegar demo Kinesis Video** con ambiente `demo`.
2. Observa el job `plan`: valida variables y el flag, asume el rol OIDC de solo lectura, inicializa el estado, genera `terraform plan` y publica el detalle del plan en los logs, el resumen y el artefacto temporal `kinesis-demo-plan-demo`.
3. Revisa los recursos propuestos y el estado del job `aplicar`. GitHub lo mantendrá en espera hasta que un revisor apruebe `kinesis-demo`.
4. Después de la aprobación, el job asume el rol OIDC de escritura, descarga y aplica **el plan guardado**. Observa los logs hasta el resultado final.

### Eliminar

1. Ejecuta **Terraform · eliminar demo Kinesis Video**, ambiente `demo`, y escribe exactamente `ELIMINAR demo`.
2. Revisa el resultado `terraform plan -destroy`, el resumen y el artefacto `kinesis-demo-destroy-plan-demo`. Este job usa el rol OIDC de solo lectura. Si incluye algo distinto del stream y las políticas de demo, cancela la ejecución; no apruebes.
3. El job `destruir` espera otra aprobación del Environment `kinesis-demo`. La aprobación se solicita independientemente de cualquier despliegue anterior.
4. Tras aprobar, el job asume el rol OIDC de escritura y Terraform aplica el plan de destrucción guardado. Conserva el bucket y estado remotos; no borres ni snapshots ni versiones del bucket.

La validación automática no obtiene credenciales ni usa AWS: ejecuta `terraform fmt -check`, `terraform init -backend=false`, `terraform validate` y `terraform test`. Los workflows de apply y destroy no se activan por push ni por pull request. Los jobs de plan usan un rol de lectura; solo los jobs protegidos tienen el rol de escritura.

## 4. Proveedor OIDC de GitHub en AWS

En AWS IAM, comprueba primero si la cuenta ya tiene el proveedor de identidad para GitHub; no crees un duplicado. Si no existe, el administrador de IAM debe registrarlo con:

- URL del proveedor: `https://token.actions.githubusercontent.com`
- Audience/client ID: `sts.amazonaws.com`
- ARN resultante: `arn:aws:iam::<ACCOUNT_ID>:oidc-provider/token.actions.githubusercontent.com`

Usa el ARN real del proveedor existente en la relación de confianza. No se crean aquí recursos AWS ni se inventan account IDs.

## 5. Roles IAM y confianza OIDC

Usa **dos roles dedicados** para que los jobs de plan no tengan credenciales con permisos de creación o eliminación:

- `KINESIS_PLAN_ROLE_TO_ASSUME`: solo lectura de Kinesis/IAM y lectura del estado S3; puede gestionar el lock file para correr `terraform plan`.
- `KINESIS_AWS_ROLE_TO_ASSUME`: lectura/escritura del estado y permisos acotados para crear, modificar o eliminar el stream y las políticas IAM de la demo. Solo se asume en los jobs `aplicar` y `destruir`, que esperan aprobación del Environment.

No reutilices el rol ECS/ECR, no crees usuarios IAM ni access keys y no concedas `iam:PassRole` o `AdministratorAccess`. El ARN del proveedor contiene `<ACCOUNT_ID>` como placeholder; reemplázalo con el ID real de AWS y usa el proveedor existente.

Este repositorio se creó el 10 de diciembre de 2026, por lo que GitHub usa el formato OIDC inmutable con los IDs de owner/repository. Los IDs actuales que deben aparecer en el `sub` son `231799337` (owner) y `1490662437` (repositorio). Si el repositorio se transfiere, renombra o cambia su configuración OIDC, vuelve a verificar el `sub` real antes de guardar la confianza.

Plantilla para la relación de confianza de **cada rol**; reemplaza `<OIDC_SUBJECT_EXACTO>` por un solo sujeto exacto, sin comodines:

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "GitHubActionsUnSoloSubject",
      "Effect": "Allow",
      "Principal": {
        "Federated": "arn:aws:iam::<ACCOUNT_ID>:oidc-provider/token.actions.githubusercontent.com"
      },
      "Action": "sts:AssumeRoleWithWebIdentity",
      "Condition": {
        "StringEquals": {
          "token.actions.githubusercontent.com:aud": "sts.amazonaws.com",
          "token.actions.githubusercontent.com:sub": "<OIDC_SUBJECT_EXACTO>"
        }
      }
    }
  ]
}
```

Valores exactos de `sub` que corresponden a los workflows actuales:

```text
# Confianza del KINESIS_PLAN_ROLE_TO_ASSUME
repo:AnthonyTisnadoGuevara@231799337/LMS-GRUPO8@1490662437:ref:refs/heads/feature/github-actions-cd

# Confianza del KINESIS_AWS_ROLE_TO_ASSUME
repo:AnthonyTisnadoGuevara@231799337/LMS-GRUPO8@1490662437:environment:kinesis-demo
```

El rol de plan acepta solo el sujeto de la rama. El rol de escritura acepta solo el Environment `kinesis-demo`; GitHub sustituye el `ref` por el Environment en el `sub` de un job protegido. La restricción de rama de escritura se completa en GitHub: restringe deployment branches del Environment a `feature/github-actions-cd` y conserva el `if: github.ref == 'refs/heads/feature/github-actions-cd'` en ambos jobs. No uses `*` en las condiciones. No agregues el sujeto de Environment al rol de plan ni el sujeto de rama al rol de escritura.

## 6. Políticas de permisos de mínimo alcance

Los workflows de Terraform fijan el proveedor AWS en `.terraform.lock.hcl`. Las políticas siguientes corresponden a los recursos que usa ese módulo y al backend S3 configurado. Reemplaza `<ACCOUNT_ID>`, `<REGION>` y `<TF_STATE_BUCKET>` con los valores reales antes de crear las políticas.

### 6.1 Rol de plan: leer recursos y bloquear estado

El job `plan` no crea, actualiza ni elimina recursos AWS. El permiso S3 de escritura se limita al objeto `.tflock`, necesario para serializar el estado; no puede actualizar el objeto de estado.

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "ListarSoloPrefijoDeEstadoDemo",
      "Effect": "Allow",
      "Action": "s3:ListBucket",
      "Resource": "arn:aws:s3:::<TF_STATE_BUCKET>",
      "Condition": { "StringLike": { "s3:prefix": "kinesis-demo/demo/terraform.tfstate*" } }
    },
    {
      "Sid": "LeerEstadoDemo",
      "Effect": "Allow",
      "Action": "s3:GetObject",
      "Resource": "arn:aws:s3:::<TF_STATE_BUCKET>/kinesis-demo/demo/terraform.tfstate"
    },
    {
      "Sid": "BloquearEstadoDemo",
      "Effect": "Allow",
      "Action": ["s3:GetObject", "s3:PutObject", "s3:DeleteObject"],
      "Resource": "arn:aws:s3:::<TF_STATE_BUCKET>/kinesis-demo/demo/terraform.tfstate.tflock"
    },
    {
      "Sid": "LeerStreamDemo",
      "Effect": "Allow",
      "Action": ["kinesisvideo:DescribeStream", "kinesisvideo:ListTagsForStream"],
      "Resource": "arn:aws:kinesisvideo:<REGION>:<ACCOUNT_ID>:stream/lms-kinesis-demo/*"
    },
    {
      "Sid": "LeerPoliticasDemo",
      "Effect": "Allow",
      "Action": ["iam:GetPolicy", "iam:GetPolicyVersion", "iam:ListPolicyVersions", "iam:ListPolicyTags"],
      "Resource": "arn:aws:iam::<ACCOUNT_ID>:policy/LMSKinesisDemo*"
    }
  ]
}
```

### 6.2 Rol de escritura: solo los recursos temporales Kinesis

Este rol se configura en `KINESIS_AWS_ROLE_TO_ASSUME` y solo puede ser asumido después de la aprobación del Environment. No crea el bucket S3 del estado ni administra identidades o servicios ajenos a la demo.

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "ListarSoloPrefijoDeEstadoDemo",
      "Effect": "Allow",
      "Action": "s3:ListBucket",
      "Resource": "arn:aws:s3:::<TF_STATE_BUCKET>",
      "Condition": { "StringLike": { "s3:prefix": "kinesis-demo/demo/terraform.tfstate*" } }
    },
    {
      "Sid": "LeerYActualizarSoloElEstadoDemo",
      "Effect": "Allow",
      "Action": ["s3:GetObject", "s3:PutObject"],
      "Resource": "arn:aws:s3:::<TF_STATE_BUCKET>/kinesis-demo/demo/terraform.tfstate"
    },
    {
      "Sid": "GestionarSoloElLockFileDemo",
      "Effect": "Allow",
      "Action": ["s3:GetObject", "s3:PutObject", "s3:DeleteObject"],
      "Resource": "arn:aws:s3:::<TF_STATE_BUCKET>/kinesis-demo/demo/terraform.tfstate.tflock"
    },
    {
      "Sid": "GestionarStreamKinesisDeDemo",
      "Effect": "Allow",
      "Action": [
        "kinesisvideo:CreateStream",
        "kinesisvideo:DescribeStream",
        "kinesisvideo:DeleteStream",
        "kinesisvideo:TagStream",
        "kinesisvideo:UntagStream",
        "kinesisvideo:ListTagsForStream"
      ],
      "Resource": "arn:aws:kinesisvideo:<REGION>:<ACCOUNT_ID>:stream/lms-kinesis-demo/*"
    },
    {
      "Sid": "GestionarSoloPoliticasIAMDeLaDemo",
      "Effect": "Allow",
      "Action": [
        "iam:CreatePolicy",
        "iam:GetPolicy",
        "iam:GetPolicyVersion",
        "iam:ListPolicyVersions",
        "iam:CreatePolicyVersion",
        "iam:SetDefaultPolicyVersion",
        "iam:DeletePolicyVersion",
        "iam:DeletePolicy",
        "iam:TagPolicy",
        "iam:UntagPolicy",
        "iam:ListPolicyTags"
      ],
      "Resource": "arn:aws:iam::<ACCOUNT_ID>:policy/LMSKinesisDemo*"
    }
  ]
}
```

El módulo crea las políticas de productor/lector, pero no las adjunta a identidad alguna. Las acciones de data plane (`PutMedia`, `GetMedia`, `GetHLSStreamingSessionURL`, etc.) no se necesitan para planear ni administrar el stream; GitHub Actions no envía ni recibe video.

`CreateStream` admite ARN de stream según la referencia de autorización de Kinesis Video; el `*` final representa la versión/creation time asignada por AWS. Las acciones de IAM quedan limitadas al prefijo exacto de las dos políticas del módulo. No concedas `iam:AttachRolePolicy`, `iam:AttachUserPolicy`, `iam:PutRolePolicy`, `iam:CreateRole`, `iam:PassRole`, `kinesisvideo:*`, `iam:*`, `s3:*` o `Resource: "*"` como solución general.

El permiso para crear/versionar políticas IAM es sensible. Aunque el rol no puede adjuntarlas a una identidad, revisa sus documentos y mantén una permissions boundary/SCP si la organización la exige. El estado S3 usa el objeto `kinesis-demo/demo/terraform.tfstate` y el lock `.tflock`: no concedas `DeleteObject` para el objeto de estado ni `DeleteObjectVersion`. Si el bucket usa SSE-KMS con clave administrada por el cliente, configura permisos KMS puntuales para esa clave; no agregues KMS para SSE-S3.

## 7. Lista de pendientes antes de habilitar

### GitHub

- [ ] Integrar los YAML por el proceso de revisión, sin fusionar desde esta tarea.
- [ ] Crear Environment `kinesis-demo`, añadir revisores, evitar autoaprobación/bypass y restringir despliegues a `feature/github-actions-cd`.
- [ ] Crear las ocho variables de repositorio de la tabla; mantener deshabilitados ambos flags mientras falte cualquier requisito.
- [ ] Verificar que la protección de rama permita los dos jobs manuales cuando corresponda.
- [ ] Confirmar que la persona que inicia no puede aprobar su propia ejecución.

### AWS

- [ ] Confirmar cuenta y región autorizadas; no compartir secretos en el repositorio.
- [ ] Confirmar/crear el proveedor OIDC de GitHub para audiencia STS, una sola vez por cuenta.
- [ ] Crear los roles separados de solo lectura y escritura; copiar sus ARN a `KINESIS_PLAN_ROLE_TO_ASSUME` y `KINESIS_AWS_ROLE_TO_ASSUME`.
- [ ] Revisar la política de confianza y los sujetos de rama/Environment exactos.
- [ ] Crear bucket S3 persistente, privado, cifrado y versionado; verificar que nunca está bajo este estado de Terraform.
- [ ] Adjuntar la política de permisos de mínimo alcance de esta guía, reemplazando placeholders y verificando los permisos del proveedor Terraform fijado en `.terraform.lock.hcl`.
- [ ] Ejecutar revisión/simulación IAM antes de habilitar los flags; luego habilitar cada gate solo cuando Environment y OIDC estén listos.

La demo no está habilitada ni desplegada por esta guía. No se han ejecutado `terraform apply`/`destroy` ni se han creado recursos AWS.

## Referencias oficiales

- [GitHub Actions OIDC con AWS](https://docs.github.com/en/actions/how-tos/secure-your-work/security-harden-deployments/oidc-in-aws)
- [GitHub: despliegues protegidos con Environments](https://docs.github.com/en/actions/how-tos/deploy/configure-and-manage-deployments/manage-environments)
- [GitHub: ejecución manual `workflow_dispatch`](https://docs.github.com/en/actions/how-tos/manage-workflow-runs/manually-run-a-workflow)
- [AWS: autorización IAM para Kinesis Video Streams](https://docs.aws.amazon.com/service-authorization/latest/reference/list_kinesis-video-streams.html)
- [AWS: autorización IAM para IAM](https://docs.aws.amazon.com/service-authorization/latest/reference/list_iam.html)
- [Terraform AWS Provider: `aws_kinesis_video_stream`](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/kinesis_video_stream)
- [Terraform AWS Provider: `aws_iam_policy`](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_policy.html)
- [Terraform S3 backend: permisos, bloqueo y estado](https://developer.hashicorp.com/terraform/language/backend/s3)
