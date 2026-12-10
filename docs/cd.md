# Despliegue continuo

El flujo `.github/workflows/cd.yml` valida el Dockerfile en cada push a ramas `feature/**` y en Pull Requests hacia `develop`. Esa validación construye la imagen del backend sin publicarla ni conectarse a AWS.

La publicación y despliegue quedan disponibles solo mediante ejecución manual del workflow desde `develop`, con selección de un ambiente (`staging` o `production`). El job de despliegue requiere además la variable de repositorio `CD_DEPLOYMENT_ENABLED=true`. Sin ella, el job queda omitido. Si se habilita, GitHub solicita aprobación según las reglas del ambiente antes de que inicie cualquier paso del job. La aprobación debe configurarse en **Settings → Environments**; se recomienda exigir revisores para `production` y también proteger `staging` según la política del equipo.

GitHub solo permite ejecutar manualmente un workflow que ya está presente en la rama predeterminada del repositorio. Como esta tarea no incorpora cambios directamente a `main`, el despacho manual no estará disponible hasta que el cambio pase por el proceso de revisión y llegue a la rama predeterminada. La validación de imagen por `push` a `feature/**` y Pull Request hacia `develop` sí está preparada en esta rama.

## Configuración que debe proporcionar el administrador

Definir estas variables en el ambiente GitHub correspondiente. Los valores son específicos de la cuenta e infraestructura; no se incluyen ni se inventan en el repositorio.

| Variable                   | Uso                                                                     |
| -------------------------- | ----------------------------------------------------------------------- |
| `AWS_REGION`               | Región donde se encuentran ECR y ECS.                                   |
| `AWS_ROLE_TO_ASSUME`       | ARN del rol IAM de despliegue confiado mediante OIDC de GitHub Actions. |
| `ECR_REPOSITORY`           | Nombre del repositorio ECR existente para la imagen del backend.        |
| `ECS_CLUSTER`              | Clúster ECS destino.                                                    |
| `ECS_SERVICE`              | Servicio ECS Fargate destino.                                           |
| `ECS_TASK_DEFINITION_PATH` | Ruta en el repositorio a la definición de tarea ECS en JSON.            |
| `ECS_CONTAINER_NAME`       | Nombre del contenedor dentro de esa definición de tarea.                |

El administrador debe crear y revisar el archivo JSON de definición de tarea antes de habilitar el despliegue. Debe contener familia, roles de ejecución y tarea, CPU y memoria, modo de red Fargate, puertos, health check y referencias a secretos de ejecución. Los valores sensibles deben resolverse desde AWS Secrets Manager o Parameter Store mediante referencias de ECS; no deben guardarse en el archivo, variables `VITE_`, GitHub logs ni el Dockerfile.

La variable de repositorio `CD_DEPLOYMENT_ENABLED` debe permanecer ausente o distinta de `true` hasta que las variables por ambiente, el rol IAM, los permisos y las reglas de aprobación estén configurados y revisados. No se requieren claves AWS permanentes ni secretos de acceso AWS en GitHub.

## Rol IAM y OIDC

El rol debe confiar en el proveedor OIDC de GitHub y limitar el sujeto (`sub`) al repositorio y ambiente esperados. El administrador debe usar el identificador real del repositorio y los ambientes seleccionados al crear la política de confianza. La política de permisos del rol debe restringir ECR al repositorio indicado y ECS al clúster, servicio y familia de tareas previstos; no se recomienda `AdministratorAccess`.

El workflow solicita únicamente `id-token: write` y `contents: read` en el job de despliegue. Las credenciales STS se obtienen temporalmente con `configure-aws-credentials`; no se define `AWS_ACCESS_KEY_ID` ni `AWS_SECRET_ACCESS_KEY`.

## Controles de despliegue

- Los eventos `push` y `pull_request` solo construyen la imagen para validar el Dockerfile; no la publican.
- El despliegue requiere `workflow_dispatch` desde `develop`, ambiente elegido, `CD_DEPLOYMENT_ENABLED=true` y aprobación del ambiente.
- La imagen se etiqueta con el SHA completo del commit, sin depender de una etiqueta mutable como `latest`.
- El workflow verifica variables obligatorias y que la definición de tarea exista y sea JSON válido antes de solicitar OIDC.
- El despliegue espera la estabilidad del servicio ECS. No crea clústeres, servicios, roles ni recursos de infraestructura; esos recursos deben ser provisionados y aprobados por separado.

## Alcance y limitaciones actuales

El repositorio solo contiene un `Dockerfile` para el backend. El frontend es una aplicación estática y su destino AWS aún no está definido en esta rama; por eso este pipeline no publica frontend en S3 ni cambia CloudFront. Tampoco existe actualmente una definición de tarea ECS ni están configuradas variables, rol OIDC, ECR, clúster, servicio o ambientes protegidos. El job de despliegue no puede ejecutarse con éxito hasta que el administrador proporcione y revise esa configuración. No se han creado ni desplegado recursos AWS.
