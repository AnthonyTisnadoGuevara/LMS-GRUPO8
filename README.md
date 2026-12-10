
<div align="center">

# LMSIAC

**Sistema de gestión del aprendizaje para cursos, actividades y seguimiento académico.**

</div>

LMSIAC es un proyecto académico con una API REST desarrollada en Spring Boot y una aplicación web React. La API controla la autenticación, autorización por roles y acceso a datos de PostgreSQL. Flyway administra la evolución del esquema.

## Objetivo

Proporcionar un espacio para administrar cursos, asignar docentes y estudiantes, publicar contenidos, gestionar tareas y exámenes y consultar calificaciones y asistencia.

## Tecnologías

- **Backend:** Java 21, Spring Boot 3.5, Spring Security, JWT, Spring Data JPA, Bean Validation y Maven.
- **Persistencia:** PostgreSQL y Flyway.
- **Frontend:** React, TypeScript, Vite, React Router, Axios, TanStack Query, React Hook Form, Zod y Tailwind CSS.
- **API:** REST bajo `/api/v1`; documentación OpenAPI/Swagger.
- **Entorno local:** Docker Compose.

## Arquitectura

El navegador usa el frontend Vite, que envía solicitudes HTTP al backend Spring Boot. El backend valida el token, aplica los permisos de ADMIN, TEACHER o STUDENT y persiste los datos en PostgreSQL. Flyway aplica las migraciones incluidas en `src/main/resources/db/migration` cuando arranca Spring Boot. En Compose, la API se conecta al servicio PostgreSQL `postgres` dentro de la red de Compose.

Los permisos académicos se validan también en los servicios del backend: cursos asignados para docentes y matrícula activa para estudiantes. La protección visual de rutas del frontend no reemplaza las reglas del servidor.

## Roles y funciones

### ADMIN

- Crear y listar usuarios, cambiar su rol y activar o desactivar cuentas.
- Crear, editar y archivar cursos; asignar o quitar docentes.
- Matricular y retirar estudiantes.
- Consultar reportes administrativos agregados y detalles permitidos.

### TEACHER

- Consultar los cursos asignados.
- Gestionar módulos, lecciones y materiales registrados como enlaces.
- Crear y gestionar tareas; consultar entregas y calificarlas.
- Crear exámenes y preguntas, revisar intentos y calificar respuestas abiertas.
- Gestionar videoclases y asistencia de cursos asignados.
- Consultar reportes y estudiantes de sus cursos.

### STUDENT

- Consultar cursos con matrícula activa y su contenido publicado.
- Consultar tareas, enviar entregas y revisar sus resultados disponibles.
- Rendir exámenes y consultar sus intentos y calificaciones permitidas.
- Consultar videoclases y su propio historial de asistencia.

Los endpoints y permisos son la fuente efectiva de autorización. Las rutas disponibles se encuentran en los controladores bajo `src/main/java/com/lms`.

## Estructura

```text
src/main/java/com/lms/              API y módulos del backend
src/main/resources/                 Configuración y migraciones Flyway V1–V5
src/test/java/com/lms/              Pruebas automatizadas del backend
frontend/src/                       Aplicación React y pruebas frontend
database/local/init/                Inicialización de rol runtime para PostgreSQL local
database/supabase/                  Scripts de referencia/operación para Supabase
database/DATA_DICTIONARY.md         Diccionario del esquema PostgreSQL
scripts/run-backend.ps1             Inicio local del backend fuera de Docker
compose.yaml                        PostgreSQL y API para desarrollo local
compose.qa.yaml                     PostgreSQL QA aislado y API local en 8081
Dockerfile                          Imagen del backend
```

## Requisitos

- Java 21 para ejecutar el backend desde el host.
- Docker Desktop con Docker Compose, si se usa el entorno Compose.
- Node.js y npm compatibles con las dependencias declaradas en `frontend/package.json`.
- PowerShell en Windows para los comandos mostrados abajo.

## Configuración local

1. Copia `.env.example` a `.env` y completa **localmente** las contraseñas de PostgreSQL y `JWT_SECRET` con valores únicos. El ejemplo no contiene credenciales utilizables. No publiques `.env` ni reutilices estos secretos en Supabase u otros entornos.
2. `frontend/.env.example` documenta `VITE_API_URL`; por defecto, el frontend local apunta a `http://localhost:8080/api/v1`. No agregues secretos a variables `VITE_`: se incorporan al código entregado al navegador.
3. El bootstrap de administrador permanece deshabilitado por defecto. Habilítalo solo en una base local aislada, por un período breve, con credenciales de prueba; vuelve a deshabilitarlo al terminar.

El `.gitignore` excluye los archivos de entorno reales. `.dockerignore` también los excluye del contexto de build.

## Ejecutar con Docker Compose

Desde la raíz del proyecto, con Docker Desktop iniciado y `.env` configurado:

```powershell
docker compose up --build
```

Compose inicia PostgreSQL y la API. PostgreSQL se publica solo en `127.0.0.1:5432` y la API en `127.0.0.1:8080`. Al arrancar la API, Flyway aplica las migraciones a la base PostgreSQL local del proyecto. No uses este flujo para apuntar a una base remota.

## Ejecutar backend y frontend por separado

Para ejecutar Spring Boot desde Windows, inicia primero un PostgreSQL **local** accesible en el host y configura `.env` con una URL JDBC local. El script rechaza destinos remotos antes de iniciar Spring/Flyway:

```powershell
.\scripts\run-backend.ps1
```

En otra terminal, inicia Vite:

```powershell
cd frontend
npm install
npm run dev
```

Abre `http://localhost:5173`. Para una URL de API diferente, define `VITE_API_URL` en el entorno del proceso Vite; nunca incluyas secretos en ella.

## Entorno QA

`compose.qa.yaml` define un PostgreSQL QA separado, sin puerto PostgreSQL publicado en el host. La API QA se publica en `127.0.0.1:8081`; el bootstrap permanece deshabilitado por defecto. Este entorno requiere el archivo local ignorado `.env.localtest` y se inicia con:

```powershell
docker compose --project-name lmsiac-qa --env-file .env.localtest --file compose.qa.yaml up --build -d
```

Para usarlo desde Vite, define temporalmente `$env:VITE_API_URL = 'http://localhost:8081/api/v1'` en la terminal antes de iniciar `npm run dev -- --host 127.0.0.1 --port 5174 --strictPort`. No conectes QA a Supabase.

## Pruebas y build

Desde la raíz, las pruebas y verificación Maven se ejecutan con:

```powershell
.\mvnw.cmd clean verify
```

Desde `frontend/`:

```powershell
npm test
npm run build
```

Las cifras registradas en la última validación previa son 28 pruebas backend, 8 frontend y build frontend exitoso. No representan una ejecución durante esta actualización documental.

## API y Swagger

Con la API local ejecutándose:

- Base API: `http://localhost:8080/api/v1`
- Swagger UI: `http://localhost:8080/swagger-ui.html`
- Especificación OpenAPI: `http://localhost:8080/v3/api-docs`

Swagger está habilitado en la configuración actual de desarrollo. No publiques el servicio en Internet sin revisar la exposición de documentación y la configuración de producción.

## Alcance y pendientes

- Los materiales se registran como enlaces externos. Supabase Storage no está operativo y no hay carga de archivos implementada.
- No se encontró un flujo de recuperación de contraseña.
- Los tokens de sesión se guardan en `sessionStorage`; evalúa un mecanismo `HttpOnly` antes de exponer el servicio fuera del entorno local.
- No se encontró limitación de intentos de login.
- El endpoint de reporte docente incluye conteos globales de usuarios aunque el docente no ve esos indicadores en la interfaz. Este punto queda pendiente.
- La asistencia requiere una videoclase registrada; no crea por sí misma una reunión del proveedor.

## Seguridad y datos

- No guardes contraseñas, JWT, tokens, claves privadas ni credenciales reales en el repositorio, ejemplos, frontend o logs.
- Los valores de `.env` y `.env.localtest` son de uso local; los secretos no deben agregarse a Git. Rota cualquier valor que se haya publicado o compartido.
- El frontend solo debe recibir configuración pública. No uses claves Supabase `service_role` en variables `VITE_`.
- Flyway se ejecuta en el arranque de Spring según `application.properties`. Antes de iniciar, confirma que la URL sea la base local prevista. `scripts/run-backend.ps1` permite solo PostgreSQL local.
- No ejecutes manualmente los scripts de `database/supabase/` salvo en el proyecto y etapa previstos: algunos cambian roles, permisos, políticas o Storage.
- La configuración y los comandos de este README son para desarrollo local, no para producción.

## Integración y entrega continuas

La automatización de CI/CD se está preparando mediante GitHub Actions en las ramas `feature/github-actions-ci` y `feature/github-actions-cd`, para revisión por Pull Request hacia `develop`.

- **Integración continua:** configura Java 21 y Maven Wrapper para ejecutar `clean verify`; en el frontend usa Node.js 24, `npm ci`, Vitest y el build de Vite. La validación Terraform ejecuta `terraform fmt -check -recursive`, `terraform init -backend=false`, `terraform validate` y `terraform test` cuando el directorio Terraform y sus pruebas están presentes.
- **Seguridad:** CodeQL analiza Java y TypeScript/JavaScript. Dependency Review comprueba vulnerabilidades altas o críticas en dependencias modificadas por un Pull Request.
- **Imagen de backend:** el workflow CD construye la imagen con el `Dockerfile` en ramas `feature/**` y Pull Requests hacia `develop`; esas ejecuciones no la publican.
- **Despliegue AWS previsto:** la publicación en ECR y el despliegue ECS Fargate requieren activación manual, ambiente protegido, variables de configuración y autenticación OIDC con un rol IAM. No se usan claves AWS permanentes.

La integración CI y el despliegue AWS aún están sujetos a revisión y configuración. El repositorio no incluye actualmente la definición de tarea ECS, el rol OIDC, los nombres de recursos ni las variables de cuenta; por tanto, esta documentación no afirma que exista un despliegue AWS activo. Consulta [la guía de configuración CD](docs/cd.md) para los requisitos pendientes.
