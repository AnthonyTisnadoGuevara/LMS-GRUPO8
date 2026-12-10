# Diccionario de datos de LMSIAC

El esquema PostgreSQL documentado corresponde a las migraciones Flyway V1–V5. Las claves primarias `uuid` usan `gen_random_uuid()` como valor predeterminado. `timestamptz` almacena un instante absoluto. Las columnas `created_at` y `updated_at` usan `now()` como valor predeterminado cuando existen; JPA actualiza `updated_at` en las entidades correspondientes. El signo `?` indica que la columna admite nulos. Se indican las acciones de las claves foráneas cuando son relevantes.

## `profiles`

| Columna | Tipo | Reglas y significado |
|---|---|---|
| id | uuid | Clave primaria (PK); UUID generado. |
| email | varchar(320) | Obligatorio y único; correo de acceso normalizado a minúsculas por la aplicación. |
| password_hash | varchar(100) | Obligatorio; hash BCrypt que nunca debe exponerse mediante la API. |
| first_name | varchar(100) | Obligatorio; nombres de la persona. |
| last_name | varchar(100) | Obligatorio; apellidos de la persona. |
| role | varchar(20) | Obligatorio; CHECK `ADMIN`, `TEACHER`, `STUDENT`; corresponde a `Role` en Java. |
| active | boolean | Obligatorio, predeterminado `true`; las cuentas inactivas no pueden autenticarse. |
| created_at | timestamptz | Obligatorio; valor predeterminado `now()`. |
| updated_at | timestamptz | Obligatorio; valor predeterminado `now()`; JPA lo actualiza mediante el ciclo de vida de la entidad. |

## `refresh_tokens`

| Columna | Tipo | Reglas y significado |
|---|---|---|
| id | uuid | Clave primaria (PK). |
| profile_id | uuid | Obligatorio; FK a `profiles`, con borrado en cascada. |
| token_hash | varchar(64) | Obligatorio y único; resumen SHA-256 en formato hexadecimal. `V3` alinea el tipo anterior `char(64)` con el mapeo de JPA. |
| expires_at | timestamptz | Obligatorio; fecha y hora de expiración. |
| created_at | timestamptz | Obligatorio; fecha y hora de creación. |
| updated_at | timestamptz | Obligatorio; fecha y hora de la última actualización, actualizada por JPA. |
| revoked_at | timestamptz | ? Fecha y hora de revocación; `null` indica que no se revocó explícitamente. |

## `courses`

| Columna | Tipo | Reglas y significado |
|---|---|---|
| id | uuid | Clave primaria (PK). |
| name | varchar(200) | Obligatorio; nombre del curso. |
| code | varchar(40) | Obligatorio y único; código del curso. |
| description | text | ? Descripción del curso. |
| image_url | text | ? Referencia de imagen. |
| starts_at | timestamptz | ? Fecha y hora de inicio programadas. |
| ends_at | timestamptz | ? Fecha y hora de cierre; posterior al inicio cuando ambas están definidas. |
| status | varchar(20) | Obligatorio; valor predeterminado `DRAFT`; CHECK `DRAFT`, `ACTIVE`, `ARCHIVED`. |
| created_at | timestamptz | Obligatorio; fecha y hora de creación. |
| updated_at | timestamptz | Obligatorio; fecha y hora de actualización. |

## `course_teachers`

| Columna | Tipo | Reglas y significado |
|---|---|---|
| course_id | uuid | Parte de la PK; FK a `courses`, con borrado en cascada. |
| teacher_id | uuid | Parte de la PK; FK a `profiles`, con borrado restringido. El servicio valida que el perfil tenga rol docente. |
| assigned_at | timestamptz | Obligatorio; fecha y hora de asignación. |

## `enrollments`

| Columna | Tipo | Reglas y significado |
|---|---|---|
| id | uuid | Clave primaria (PK). |
| course_id | uuid | Obligatorio; FK a `courses`, con borrado en cascada. |
| student_id | uuid | Obligatorio; FK a `profiles`, con borrado restringido. El servicio valida que el perfil tenga rol de estudiante. |
| status | varchar(20) | Obligatorio; valor predeterminado `ACTIVE`; CHECK `ACTIVE`, `WITHDRAWN`, `COMPLETED`. |
| enrolled_at | timestamptz | Obligatorio; fecha y hora de matrícula. |
| created_at | timestamptz | Obligatorio; incorporado en `V5`, con valor predeterminado `now()`. |
| updated_at | timestamptz | Obligatorio; fecha y hora de actualización. |

La restricción única `(course_id, student_id)` impide filas duplicadas; una nueva matrícula debe reactivar la fila existente.

## `modules`

| Columna | Tipo | Reglas y significado |
|---|---|---|
| id | uuid | Clave primaria (PK). |
| course_id | uuid | Obligatorio; FK a `courses`, con borrado en cascada. |
| title | varchar(200) | Obligatorio; título del módulo. |
| description | text | ? Descripción. |
| position | integer | Obligatorio, no negativo y único dentro del curso. |
| published | boolean | Obligatorio; valor predeterminado `false`. |
| created_at | timestamptz | Obligatorio; fecha y hora de creación. |
| updated_at | timestamptz | Obligatorio; fecha y hora de actualización. |

`V3` agrega la clave única `(course_id, id)` como destino de una FK compuesta.

## `lessons`

| Columna | Tipo | Reglas y significado |
|---|---|---|
| id | uuid | Clave primaria (PK). |
| module_id | uuid | Obligatorio; FK a `modules`, con borrado en cascada. |
| title | varchar(200) | Obligatorio; título de la lección. |
| content | text | ? Contenido de la lección. |
| position | integer | Obligatorio, no negativo y único dentro del módulo. |
| published | boolean | Obligatorio; valor predeterminado `false`. |
| created_at | timestamptz | Obligatorio; fecha y hora de creación. |
| updated_at | timestamptz | Obligatorio; fecha y hora de actualización. |

`V3` agrega la clave única `(module_id, id)` para validar el alcance de los materiales.

## `materials`

| Columna | Tipo | Reglas y significado |
|---|---|---|
| id | uuid | Clave primaria (PK). |
| course_id | uuid | Obligatorio; FK a `courses`, con borrado en cascada. |
| module_id | uuid | ? Módulo del mismo curso (`V3` define la FK compuesta); se elimina en cascada con el módulo. |
| lesson_id | uuid | ? Lección del módulo seleccionado (`V3` define la FK compuesta); requiere `module_id`. |
| title | varchar(200) | Obligatorio; título del material. |
| description | text | ? Descripción. |
| material_type | varchar(20) | Obligatorio; CHECK `FILE`, `VIDEO`, `LINK`. |
| storage_bucket | varchar(100) | ? Bucket privado de Storage para materiales `FILE`. |
| storage_key | text | ? Clave del objeto para materiales `FILE`. |
| external_url | text | ? Obligatorio para `VIDEO` y `LINK`. |
| mime_type | varchar(150) | ? Tipo de medio validado. |
| size_bytes | bigint | ? Tamaño no negativo. |
| created_by | uuid | Obligatorio; FK al perfil creador, con borrado restringido. |
| deleted_at | timestamptz | ? Fecha y hora de eliminación lógica. |
| created_at | timestamptz | Obligatorio; fecha y hora de creación. |
| updated_at | timestamptz | Obligatorio; fecha y hora de actualización. |

## `assignments`

| Columna | Tipo | Reglas y significado |
|---|---|---|
| id | uuid | Clave primaria (PK). |
| course_id | uuid | Obligatorio; FK a `courses`, con borrado en cascada. |
| module_id | uuid | ? Módulo del mismo curso (`V3` define la FK compuesta). |
| title | varchar(200) | Obligatorio; título de la tarea. |
| description | text | ? Descripción visible para el estudiante. |
| instructions | text | ? Instrucciones de entrega. |
| published_at | timestamptz | ? Fecha y hora de publicación. |
| due_at | timestamptz | ? Fecha y hora límite; no puede preceder a la publicación cuando ambas están definidas. |
| max_score | numeric(8,2) | Obligatorio y mayor que cero. |
| max_attempts | integer | Obligatorio; valor predeterminado `1` y mayor que cero. |
| allow_late | boolean | Obligatorio; valor predeterminado `false`. |
| status | varchar(20) | Obligatorio; valor predeterminado `DRAFT`; CHECK `DRAFT`, `PUBLISHED`, `CLOSED`. |
| created_by | uuid | Obligatorio; FK al perfil creador, con borrado restringido. |
| created_at | timestamptz | Obligatorio; fecha y hora de creación. |
| updated_at | timestamptz | Obligatorio; fecha y hora de actualización. |

## `submissions`

| Columna | Tipo | Reglas y significado |
|---|---|---|
| id | uuid | Clave primaria (PK). |
| assignment_id | uuid | Obligatorio; FK a `assignments`, con borrado en cascada. |
| student_id | uuid | Obligatorio; FK a `profiles`, con borrado restringido. |
| attempt_number | integer | Obligatorio y positivo; único por tarea y estudiante. |
| submitted_at | timestamptz | Obligatorio; valor predeterminado `now()`. |
| comments | text | ? Comentario del estudiante. |
| status | varchar(20) | Obligatorio; CHECK `SUBMITTED`, `LATE`, `GRADED`, `RETURNED`. |
| score | numeric(8,2) | ? Puntaje no negativo. |
| feedback | text | ? Observaciones del docente; solo se exponen cuando el acceso está autorizado y el resultado está publicado. |
| created_at | timestamptz | Obligatorio; fecha y hora de creación. |
| updated_at | timestamptz | Obligatorio; fecha y hora de actualización. |

## `exams`

| Columna | Tipo | Reglas y significado |
|---|---|---|
| id | uuid | Clave primaria (PK). |
| course_id | uuid | Obligatorio; FK a `courses`, con borrado en cascada. |
| module_id | uuid | ? Módulo del mismo curso (`V3` define la FK compuesta). |
| title | varchar(200) | Obligatorio; título del examen. |
| description | text | ? Descripción. |
| opens_at | timestamptz | ? Instante de apertura. |
| closes_at | timestamptz | ? Instante de cierre; posterior a la apertura cuando ambos están definidos. |
| duration_minutes | integer | Obligatorio y positivo. |
| max_attempts | integer | Obligatorio; valor predeterminado `1` y positivo. |
| randomize_questions | boolean | Obligatorio; valor predeterminado `false`. |
| status | varchar(20) | Obligatorio; valor predeterminado `DRAFT`; CHECK `DRAFT`, `PUBLISHED`, `CLOSED`. |
| created_by | uuid | Obligatorio; FK al perfil creador, con borrado restringido. |
| created_at | timestamptz | Obligatorio; fecha y hora de creación. |
| updated_at | timestamptz | Obligatorio; fecha y hora de actualización. |

## `questions`

| Columna | Tipo | Reglas y significado |
|---|---|---|
| id | uuid | Clave primaria (PK). |
| exam_id | uuid | Obligatorio; FK a `exams`, con borrado en cascada. |
| question_type | varchar(20) | Obligatorio; CHECK `SINGLE_CHOICE`, `MULTIPLE_CHOICE`, `TRUE_FALSE`, `ESSAY`. |
| prompt | text | Obligatorio; enunciado de la pregunta. |
| points | numeric(8,2) | Obligatorio y positivo. |
| position | integer | Obligatorio, no negativo y único dentro del examen. |
| created_at | timestamptz | Obligatorio; fecha y hora de creación. |
| updated_at | timestamptz | Obligatorio; fecha y hora de actualización. |

## `answer_options`

| Columna | Tipo | Reglas y significado |
|---|---|---|
| id | uuid | Clave primaria (PK). |
| question_id | uuid | Obligatorio; FK a `questions`, con borrado en cascada. |
| option_text | text | Obligatorio; texto de la alternativa. |
| is_correct | boolean | Obligatorio; valor predeterminado `false`. Es información confidencial de calificación y no se expone al estudiante. |
| position | integer | Obligatorio, no negativo y único dentro de la pregunta. |
| created_at | timestamptz | Obligatorio; incorporado en `V3`. |
| updated_at | timestamptz | Obligatorio; incorporado en `V3`. |

## Índices y reglas de integridad

Las migraciones V1–V5 definen los índices y restricciones con nombre. PostgreSQL también crea índices para respaldar las restricciones de clave primaria y unicidad.

- Claves únicas: `profiles.email`; `refresh_tokens.token_hash`; `(course_id, teacher_id)` en `course_teachers`; `(course_id, student_id)` en `enrollments`; `(module_id, position)` en `lessons`; `(student_id, assignment_id)` en `submissions`; `(exam_id, student_id, attempt_number)` en `exam_attempts`; `(exam_id, position)` en `questions`; `(question_id, position)` en `answer_options`; `(live_class_id, student_id)` en `attendance`.
- Las claves únicas compuestas de V3 vinculan los registros hijos con el ámbito de su registro padre: `uq_modules_course_id`, `uq_lessons_module_id`, `uq_questions_exam_id`, `uq_exam_attempts_exam_id`, `uq_answer_options_question_id` y `uq_exam_answers_id_question`.
- Las claves foráneas compuestas de V3 exigen que materiales, tareas, exámenes, preguntas, intentos, respuestas y alternativas seleccionadas pertenezcan al curso, módulo, examen, pregunta o intento correspondiente. Consulte la descripción de cada columna para conocer la relación.
- Las restricciones CHECK limitan los roles y estados, exigen posiciones, duraciones y números de intento positivos, puntajes y puntos no negativos y rangos de calificación válidos. `materials` incluye en V3 una comprobación de la jerarquía curso/módulo/lección. Una calificación no puede referenciar simultáneamente una entrega y un intento de examen.
- Los índices de búsqueda con nombre incluyen `idx_refresh_tokens_profile`, `idx_course_teachers_teacher`, `idx_enrollments_student_status`, `idx_materials_course`, `idx_materials_module`, `idx_materials_lesson`, `idx_assignments_course_due`, `idx_assignments_module`, `idx_submissions_student`, `idx_submissions_assignment_status`, `idx_exams_course_open_close`, `idx_exams_module`, `idx_exam_attempts_student`, `idx_answer_options_question`, `idx_exam_answers_question`, `idx_exam_answer_options_question`, `idx_exam_answer_options_option`, `idx_grades_student_course`, `idx_grades_course_student`, `idx_grades_graded_by`, `idx_live_classes_course_start`, `idx_live_classes_teacher_start`, `idx_attendance_student` y `idx_notifications_recipient_unread`.
- Los índices parciales abarcan materiales activos/no eliminados, tareas con módulo, exámenes con módulo, notificaciones no leídas y claves únicas de objetos Storage activos (`uq_materials_active_storage_object`). Las migraciones definen sus predicados.

## Seguridad a nivel de fila y permisos del rol de ejecución

V3 habilita RLS en las tablas académicas. V4 agrega la política `lms_backend_access` para `lms_app` y concede permisos CRUD sobre esas tablas cuando el rol existe. La política autoriza al rol del backend en la capa SQL; la aplicación Spring aplica la autorización por usuario y rol. Los permisos de `profiles` y `refresh_tokens` se definen por separado en las migraciones. No exponga las credenciales de ejecución de la base de datos al navegador.

## `exam_attempts`

| Columna | Tipo | Reglas y significado |
|---|---|---|
| id | uuid | Clave primaria (PK). |
| exam_id | uuid | Obligatorio; FK a `exams`, con borrado en cascada. |
| student_id | uuid | Obligatorio; FK a `profiles`, con borrado restringido. |
| attempt_number | integer | Obligatorio y positivo; único por examen y estudiante. |
| started_at | timestamptz | Obligatorio; valor predeterminado `now()`. |
| deadline_at | timestamptz | Obligatorio; posterior a `started_at`. |
| submitted_at | timestamptz | ? Fecha y hora de envío. |
| status | varchar(20) | Obligatorio; valor predeterminado `IN_PROGRESS`; CHECK `IN_PROGRESS`, `SUBMITTED`, `GRADED`, `EXPIRED`. |
| score | numeric(8,2) | ? No negativo; confidencial hasta la publicación del resultado. |
| created_at | timestamptz | Obligatorio; fecha y hora de creación. |
| updated_at | timestamptz | Obligatorio; fecha y hora de actualización. |

## `exam_answers`

| Columna | Tipo | Reglas y significado |
|---|---|---|
| id | uuid | Clave primaria (PK). |
| exam_id | uuid | Obligatorio; incorporado en `V3` y restringido para coincidir con los exámenes del intento y la pregunta. |
| attempt_id | uuid | Obligatorio; FK a un intento del examen indicado por `exam_id`, con borrado en cascada. |
| question_id | uuid | Obligatorio; FK a una pregunta del examen indicado por `exam_id`, con borrado restringido. |
| answer_text | text | ? Respuesta de texto libre. |
| is_correct | boolean | ? Resultado de calificación confidencial; no se muestra al estudiante antes de publicarse. |
| awarded_points | numeric(8,2) | ? Puntaje no negativo y confidencial para esta respuesta. |
| graded_at | timestamptz | ? Instante de calificación. |
| created_at | timestamptz | Obligatorio; fecha y hora de creación. |
| updated_at | timestamptz | Obligatorio; fecha y hora de actualización. |

## `exam_answer_options`

Incorporada en `V3` para representar las alternativas seleccionadas en respuestas de opción ?nica o múltiple.

| Columna | Tipo | Reglas y significado |
|---|---|---|
| exam_answer_id | uuid | Parte de la PK; FK compuesta a `exam_answers`, con borrado en cascada. |
| question_id | uuid | Obligatorio; las FK compuestas exigen que coincidan la pregunta de la alternativa y la respuesta. |
| answer_option_id | uuid | Parte de la PK; FK a una alternativa de `question_id`, con borrado restringido. |
| created_at | timestamptz | Obligatorio; fecha y hora de selección. |

## `grades`

| Columna | Tipo | Reglas y significado |
|---|---|---|
| id | uuid | Clave primaria (PK). |
| course_id | uuid | Obligatorio; FK a `courses`, con borrado en cascada. |
| student_id | uuid | Obligatorio; FK a `profiles`, con borrado restringido. |
| source_type | varchar(20) | Obligatorio; CHECK `ASSIGNMENT`, `EXAM`, `MANUAL`. |
| submission_id | uuid | ? FK a `submissions`, se establece en `null` al eliminar. Es mutuamente excluyente con `exam_attempt_id`. |
| exam_attempt_id | uuid | ? FK a `exam_attempts`, se establece en `null` al eliminar. Es mutuamente excluyente con `submission_id`. |
| title | varchar(200) | Obligatorio; nombre de la calificación. |
| score | numeric(8,2) | Obligatorio, no negativo y menor o igual que `max_score`. |
| max_score | numeric(8,2) | Obligatorio y positivo. |
| feedback | text | ? Observaciones sujetas a controles de privacidad. |
| graded_by | uuid | Obligatorio; FK al perfil calificador, con borrado restringido. |
| graded_at | timestamptz | Obligatorio; instante de calificación. |
| created_at | timestamptz | Obligatorio; fecha y hora de creación. |
| updated_at | timestamptz | Obligatorio; fecha y hora de actualización. |

## `live_classes`

| Columna | Tipo | Reglas y significado |
|---|---|---|
| id | uuid | Clave primaria (PK). |
| course_id | uuid | Obligatorio; FK a `courses`, con borrado en cascada. |
| teacher_id | uuid | Obligatorio; FK al perfil docente, con borrado restringido. |
| title | varchar(200) | Obligatorio; título de la sesión. |
| description | text | ? Descripción. |
| starts_at | timestamptz | Obligatorio; instante de inicio. |
| duration_minutes | integer | Obligatorio y positivo. |
| access_url | text | Obligatorio; URL del proveedor que solo se entrega a estudiantes con acceso autorizado. |
| status | varchar(20) | Obligatorio; valor predeterminado `SCHEDULED`; CHECK `SCHEDULED`, `LIVE`, `COMPLETED`, `CANCELLED`. |
| created_at | timestamptz | Obligatorio; fecha y hora de creación. |
| updated_at | timestamptz | Obligatorio; fecha y hora de actualización. |

## `attendance`

| Columna | Tipo | Reglas y significado |
|---|---|---|
| id | uuid | Clave primaria (PK). |
| live_class_id | uuid | Obligatorio; FK a `live_classes`, con borrado en cascada. |
| student_id | uuid | Obligatorio; FK a `profiles`, con borrado restringido. |
| status | varchar(20) | Obligatorio; CHECK `PRESENT`, `LATE`, `ABSENT`, `EXCUSED`. |
| joined_at | timestamptz | ? Instante de ingreso. |
| left_at | timestamptz | ? Instante de salida. |
| marked_by | uuid | ? FK al perfil que registró la asistencia; se establece en `null` al eliminar. |
| created_at | timestamptz | Obligatorio; fecha y hora de creación. |
| updated_at | timestamptz | Obligatorio; fecha y hora de actualización. |

La restricción única `(live_class_id, student_id)` permite un registro de asistencia por estudiante y sesión.

## `notifications`

| Columna | Tipo | Reglas y significado |
|---|---|---|
| id | uuid | Clave primaria (PK). |
| recipient_id | uuid | Obligatorio; FK a `profiles`, con borrado en cascada. |
| notification_type | varchar(40) | Obligatorio; categoría definida por la aplicación. |
| title | varchar(200) | Obligatorio; título. |
| message | text | Obligatorio; mensaje. |
| resource_type | varchar(40) | ? Tipo del recurso relacionado. |
| resource_id | uuid | ? UUID del recurso relacionado (referencia polimórfica, sin FK). |
| read_at | timestamptz | ? Instante de lectura; `null` indica que no se ha leído. |
| created_at | timestamptz | Obligatorio; fecha y hora de creación. |
| updated_at | timestamptz | Obligatorio; incorporado en `V3`. |
