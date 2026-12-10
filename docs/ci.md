# Integración continua

La integración continua se implementa en `.github/workflows/ci.yml` y `.github/workflows/codeql.yml`. Los flujos se ejecutan al publicar cambios en ramas `feature/**` o `develop`, al abrir Pull Requests hacia `develop` y, para CodeQL, semanalmente. La revisión de dependencias se ejecuta en Pull Requests hacia `develop`.

## Validaciones

- **Backend:** Java 21 (Temurin) y el Maven Wrapper del repositorio. `clean verify` compila y ejecuta las pruebas. Los informes Surefire se guardan como artefacto aunque falle el job.
- **Frontend:** Node.js 24, `npm ci` con `frontend/package-lock.json`, pruebas con Vitest y build de producción con Vite.
- **Terraform:** `terraform fmt -check -recursive`, `terraform init -backend=false`, `terraform validate` y `terraform test` cuando existan archivos de prueba `.tftest.hcl`. No se configura ni necesita acceso a AWS. Si la rama aún no contiene `terraform/`, el job informa que las validaciones quedan omitidas hasta incorporar esos archivos.
- **Análisis estático:** CodeQL con consultas `security-extended` para Java y TypeScript/JavaScript. Java se compila con pruebas deshabilitadas solo para generar la información de análisis; las pruebas se ejecutan en el job de backend.
- **Dependencias:** Dependency Review compara cambios de dependencias del Pull Request y detiene la revisión cuando una dependencia nueva o actualizada presenta una vulnerabilidad alta o crítica. No se impone una lista arbitraria de licencias.

## Seguridad del workflow

Los jobs reciben `contents: read` por defecto; solo los jobs de CodeQL reciben además `security-events: write` para publicar hallazgos en GitHub. Los flujos no solicitan secretos ni usan credenciales AWS. Terraform se inicializa sin backend remoto y nunca ejecuta `apply` ni `destroy`.

## Alcance y pendientes

La rama `feature/github-actions-ci` no contiene actualmente configuración Terraform. Los pasos Terraform detectan su ausencia y registran el motivo en el resumen del job; al incorporarse `terraform/`, se validará `terraform/environments/dev`. Las pruebas Terraform existentes usan proveedores simulados y pueden ejecutarse sin credenciales AWS. La disponibilidad de CodeQL depende de que Code Scanning esté habilitado para el repositorio.
