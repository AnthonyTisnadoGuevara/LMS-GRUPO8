# Integración continua

La integración continua vive en `.github/workflows/ci.yml`; CodeQL y Dependency Review se ejecutan en `.github/workflows/codeql.yml` y `.github/workflows/dependency-review.yml`. CI corre en pushes a `feature/**` o `develop`, PR hacia `develop` y manualmente.

## Validaciones

- **Backend:** Java 21 y Maven Wrapper; `clean verify` compila y ejecuta las pruebas. Surefire publica los informes.
- **Frontend:** Node.js 24, `npm ci`, Vitest y build de producción Vite.
- **Terraform:** `terraform fmt -check -recursive`, y para dev, Lambda, monitoreo y demo Kinesis: `init -backend=false`, `validate` y `test` con proveedores simulados. No usa estado remoto ni credenciales AWS.
- **Python:** pruebas unitarias de handlers Lambda y productor/métricas Kinesis con mocks; no se transmite video ni se llaman APIs AWS.
- **Seguridad:** CodeQL usa consultas `security-extended` para Java y TypeScript/JavaScript. Dependency Review detiene PR con vulnerabilidad alta o crítica en dependencias agregadas o actualizadas.

## Permisos

CI solo tiene `contents: read`. CodeQL añade `security-events: write`; Dependency Review añade `pull-requests: read`. Ningún job de validación solicita `id-token: write` ni accede a AWS. Los workflows CD separados tienen sus propias compuertas, revisores y permisos OIDC.