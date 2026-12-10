# Auditoría de LMSIAC — estado documental

**Actualización:** 10 de diciembre de 2026
**Propósito:** registrar el estado documental y los límites de validación conocidos. Esta auditoría incluye inspección estática y validaciones automatizadas locales; no inicia servicios, aplica migraciones ni consulta bases de datos.

## Resumen

LMSIAC es un sistema académico web con una API Spring Boot, cliente React y PostgreSQL administrado mediante Flyway. El proyecto implementa tres roles y flujos para usuarios, cursos, matrículas, contenido, tareas, exámenes, calificaciones y asistencia.

Este informe separa el estado implementado del nivel de verificación disponible. No constituye una certificación de seguridad ni una validación funcional nueva. En particular, no se probaron recorridos autenticados de ADMIN, TEACHER y STUDENT durante esta actualización.

## Funcionalidades implementadas

| Área | Estado conocido por inspección/documentación |
|---|---|
| Autenticación y autorización | Login, refresh/logout, JWT, roles y rutas protegidas en backend. Los permisos efectivos deben imponerse en servidor. |
| Administración | Gestión de usuarios, cursos, asignaciones docentes y matrículas. |
| Docencia | Cursos asignados, módulos/lecciones, materiales enlazados, tareas, entregas, calificaciones, exámenes/preguntas, clases y asistencia. |
| Estudiante | Cursos matriculados, contenido publicado, tareas/entregas, exámenes, resultados permitidos y asistencia propia. |
| Reportes | Hay endpoints y pantallas de reportes; permanecen limitaciones, incluida la respuesta del reporte docente indicada abajo. |
| Persistencia | Migraciones Flyway V1–V5 describen el esquema PostgreSQL. `enrollments.created_at` se incorpora en V5. |
| Materiales | Se guardan referencias/enlaces; no hay flujo operativo de carga de archivos. |

La tabla anterior describe funcionalidades presentes, no garantiza que cada recorrido haya sido validado de extremo a extremo.

## Verificación automatizada disponible

En esta revisión se ejecutaron **28 pruebas backend aprobadas** con `mvnw clean verify`, **8 pruebas frontend aprobadas** con `npm test`, `npm run build` exitoso, `terraform validate` exitoso y **4 pruebas Terraform simuladas aprobadas**. Las pruebas de backend no conectaron a PostgreSQL. La cobertura automatizada disponible no equivale a pruebas E2E con PostgreSQL ni a una prueba de seguridad completa.

La etapa previa también añadió pruebas MVC para respuestas HTTP 401, 403, 404 y 400 y una corrección del 401 para solicitudes no autenticadas, según el historial del proyecto. Este informe no vuelve a ejecutar ni audita esos tests.

## Flujos probados manualmente

El propietario del proyecto informa que se probaron manualmente los principales flujos de usuarios, cursos, matrículas, tareas, entregas, exámenes, calificaciones y asistencia. Se registra como **confirmación del usuario**, no como ejecución de esta actualización: no se adjuntó aquí un artefacto de ejecución ni se repitieron los recorridos.

No se debe interpretar esa confirmación como evidencia individual para cada permiso, rol, estado límite, llamada directa a endpoint o caso de datos cruzados. Tampoco se atribuye a este informe una validación manual completa de ADMIN, TEACHER y STUDENT.

## Capacidades no disponibles y controles requeridos

- **Supabase Storage:** no hay flujos autorizados de carga, descarga ni eliminación de archivos. Los materiales disponibles son enlaces.
- **Recuperación de contraseña:** no se identificó un flujo implementado en los controladores de autenticación revisados anteriormente.
- **Tokens en `sessionStorage`:** evaluar el riesgo de lectura desde JavaScript/XSS y una alternativa apropiada, como cookies `HttpOnly`, antes de una exposición pública.
- **Límite de intentos de inicio de sesión:** no se identificó rate limiting/lockout en la inspección anterior; verificar e implementar una política antes de uso público.
- **Reporte docente:** la respuesta API incluye indicadores globales de usuarios aunque la interfaz no los presente. La API debe limitar la respuesta al alcance del docente; este comportamiento no se modificó aquí.
- **Recorridos E2E por rol:** falta una ejecución reproducible con cuentas ficticias en una base aislada que cubra las rutas de interfaz y llamadas HTTP de los tres roles.
- **Integración PostgreSQL:** las cifras de pruebas conocidas no demuestran una instalación limpia ni toda la persistencia contra PostgreSQL aislado.
- **Materiales adjuntos, notificaciones y recuperación de cuenta:** estas capacidades no están disponibles y no deben describirse como funcionalidad implementada.

## Riesgos de seguridad conocidos

1. **Tokens accesibles desde JavaScript:** el uso de `sessionStorage` aumenta el impacto potencial de XSS. Debe revisarse junto con salida segura, dependencias y política CSP.
2. **Intentos de login:** no se encontró límite de intentos en la revisión previa; la fuerza bruta sigue siendo una preocupación hasta verificar protección efectiva.
3. **Datos globales en reporte docente:** la respuesta del servidor incluye conteos globales que exceden el alcance esperado del docente. Que la interfaz los oculte no protege la respuesta API.
4. **Autorización dinámica no acreditada completamente:** inspección de controladores/servicios y tests de errores HTTP no sustituyen pruebas con JWT de cada rol, matrículas activas y asignaciones docentes, incluidas llamadas directas a endpoints.
5. **Secretos y configuración:** los archivos `.env` y `.env.localtest` son locales y deben quedar excluidos de Git y de imágenes. No se reprodujeron valores secretos en este documento. Los archivos de ejemplo no deben contener credenciales utilizables ni secretos reales.
6. **SQL de Supabase:** algunos scripts bajo `database/supabase/` modifican roles, grants, políticas o Storage. Deben revisarse y ejecutarse solo con el proyecto y autorización previstos; no se ejecutaron para esta actualización.
7. **RLS y servidor:** las migraciones habilitan RLS para tablas académicas y la política de runtime permite acceso de backend. La aplicación Spring debe mantener los controles de autorización por usuario; la credencial de base no debe llegar al navegador.

Esta lista describe riesgos conocidos, no un resultado de escaneo o auditoría de penetración realizada en esta etapa.

## Contexto de base de datos

El diccionario actualizado en `database/DATA_DICTIONARY.md` corresponde al esquema definido por V1–V5 e incluye `enrollments.created_at`. Esta actualización no consultó Supabase, no conectó a ninguna base, no ejecutó Flyway y no modificó datos ni migraciones. Cualquier afirmación histórica de una auditoría previa sobre Supabase no se presenta aquí como una comprobación actual.

## Historial de verificación y límites

| Evidencia | Estado y alcance |
|---|---|
| Backend: 28 pruebas | Ejecutadas en esta revisión mediante `mvnw clean verify`; todas aprobadas. |
| Frontend: 8 pruebas | Ejecutadas en esta revisión mediante `npm test`; todas aprobadas. |
| Build frontend | Ejecutado en esta revisión mediante `npm run build`; exitoso. |
| Terraform | `fmt -recursive`, `init -backend=false`, `validate` y 4 pruebas simuladas ejecutadas; todas aprobadas. No se generó un plan AWS. |
| Pruebas manuales | Confirmación del usuario sobre flujos principales; sin repetición ni artefacto adjunto en esta actualización. |
| Recorrido real completo por cada rol | No acreditado por esta actualización. |
| Supabase, migraciones y datos | Sin conexión ni cambios durante esta actualización. |

## Conclusión

El proyecto cuenta con funcionalidades académicas implementadas y resultados automatizados previos conocidos. La evidencia disponible aquí no permite afirmar que todo LMSIAC esté completamente validado ni que sea apto para producción. Antes de una publicación pública conviene cerrar o documentar los riesgos señalados, confirmar qué archivos y scripts se incluirán y ejecutar las validaciones de seguridad y E2E previstas en un entorno aislado.
