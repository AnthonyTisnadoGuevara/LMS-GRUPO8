# LMSIAC data dictionary

Schema is the post-`V5` PostgreSQL schema defined by Flyway migrations V1–V5. `uuid` primary keys default to `gen_random_uuid()`. `timestamptz` stores an absolute instant. `created_at` and `updated_at` default to `now()` where present; application updates must refresh `updated_at` unless a trigger is added later. `?` means nullable. Foreign key actions are listed where useful.

## `profiles`

| Column | Type | Rules and meaning |
|---|---|---|
| id | uuid | PK; generated UUID. |
| email | varchar(320) | Required, unique login email; application normalizes to lowercase. |
| password_hash | varchar(100) | Required BCrypt hash; never return via API. |
| first_name | varchar(100) | Required given name. |
| last_name | varchar(100) | Required family name. |
| role | varchar(20) | Required; CHECK `ADMIN`, `TEACHER`, `STUDENT`; maps to Java `Role`. |
| active | boolean | Required, defaults true; inactive accounts cannot authenticate. |
| created_at | timestamptz | Required, defaults now. |
| updated_at | timestamptz | Required, defaults now; JPA lifecycle callback updates it. |

## `refresh_tokens`

| Column | Type | Rules and meaning |
|---|---|---|
| id | uuid | PK. |
| profile_id | uuid | Required FK to `profiles`, cascade delete. |
| token_hash | varchar(64) | Required, unique SHA-256 hex digest. `V3` aligns the former `char(64)` type with JPA. |
| expires_at | timestamptz | Required expiration. |
| created_at | timestamptz | Required creation time. |
| updated_at | timestamptz | Required last update; JPA callback updates it. |
| revoked_at | timestamptz | ? Revocation instant; null means not explicitly revoked. |

## `courses`

| Column | Type | Rules and meaning |
|---|---|---|
| id | uuid | PK. |
| name | varchar(200) | Required course name. |
| code | varchar(40) | Required unique course code. |
| description | text | ? Course description. |
| image_url | text | ? Image reference. |
| starts_at | timestamptz | ? Planned start. |
| ends_at | timestamptz | ? Planned end; after start when both are present. |
| status | varchar(20) | Required, defaults `DRAFT`; CHECK `DRAFT`, `ACTIVE`, `ARCHIVED`. |
| created_at | timestamptz | Required creation time. |
| updated_at | timestamptz | Required update time. |

## `course_teachers`

| Column | Type | Rules and meaning |
|---|---|---|
| course_id | uuid | PK component; FK `courses`, cascade delete. |
| teacher_id | uuid | PK component; FK `profiles`, restrict delete. Intended teacher profile; role checked by service. |
| assigned_at | timestamptz | Required assignment time. |

## `enrollments`

| Column | Type | Rules and meaning |
|---|---|---|
| id | uuid | PK. |
| course_id | uuid | Required FK `courses`, cascade delete. |
| student_id | uuid | Required FK `profiles`, restrict delete. Intended student profile; role checked by service. |
| status | varchar(20) | Required, defaults `ACTIVE`; CHECK `ACTIVE`, `WITHDRAWN`, `COMPLETED`. |
| enrolled_at | timestamptz | Required enrollment time. |
| created_at | timestamptz | Required, added in `V5`, defaults to `now()`. |
| updated_at | timestamptz | Required update time. |

Unique `(course_id, student_id)` prevents duplicate rows; re-enrollment should reactivate the existing row.

## `modules`

| Column | Type | Rules and meaning |
|---|---|---|
| id | uuid | PK. |
| course_id | uuid | Required FK `courses`, cascade delete. |
| title | varchar(200) | Required module title. |
| description | text | ? Description. |
| position | integer | Required, nonnegative, unique within course. |
| published | boolean | Required, defaults false. |
| created_at | timestamptz | Required creation time. |
| updated_at | timestamptz | Required update time. |

`V3` adds unique `(course_id, id)` as a composite-FK target.

## `lessons`

| Column | Type | Rules and meaning |
|---|---|---|
| id | uuid | PK. |
| module_id | uuid | Required FK `modules`, cascade delete. |
| title | varchar(200) | Required lesson title. |
| content | text | ? Lesson content. |
| position | integer | Required, nonnegative, unique within module. |
| published | boolean | Required, defaults false. |
| created_at | timestamptz | Required creation time. |
| updated_at | timestamptz | Required update time. |

`V3` adds unique `(module_id, id)` for material scope validation.

## `materials`

| Column | Type | Rules and meaning |
|---|---|---|
| id | uuid | PK. |
| course_id | uuid | Required FK `courses`, cascade delete. |
| module_id | uuid | ? Module in the same course (`V3` composite FK), cascade with module. |
| lesson_id | uuid | ? Lesson in the selected module (`V3` composite FK); requires module_id. |
| title | varchar(200) | Required material title. |
| description | text | ? Description. |
| material_type | varchar(20) | Required CHECK `FILE`, `VIDEO`, `LINK`. |
| storage_bucket | varchar(100) | ? Private Storage bucket for FILE. |
| storage_key | text | ? Object key for FILE. |
| external_url | text | ? Required for VIDEO/LINK. |
| mime_type | varchar(150) | ? Validated media type. |
| size_bytes | bigint | ? Nonnegative size. |
| created_by | uuid | Required FK to creator profile, restrict delete. |
| deleted_at | timestamptz | ? Logical deletion time. |
| created_at | timestamptz | Required creation time. |
| updated_at | timestamptz | Required update time. |

## `assignments`

| Column | Type | Rules and meaning |
|---|---|---|
| id | uuid | PK. |
| course_id | uuid | Required FK `courses`, cascade delete. |
| module_id | uuid | ? Module in the same course (`V3` composite FK). |
| title | varchar(200) | Required assignment title. |
| description | text | ? Student-facing description. |
| instructions | text | ? Submission instructions. |
| published_at | timestamptz | ? Publication time. |
| due_at | timestamptz | ? Due time; not before publication when both are set. |
| max_score | numeric(8,2) | Required, greater than zero. |
| max_attempts | integer | Required, defaults 1, greater than zero. |
| allow_late | boolean | Required, defaults false. |
| status | varchar(20) | Required, defaults `DRAFT`; CHECK `DRAFT`, `PUBLISHED`, `CLOSED`. |
| created_by | uuid | Required FK creator profile, restrict delete. |
| created_at | timestamptz | Required creation time. |
| updated_at | timestamptz | Required update time. |

## `submissions`

| Column | Type | Rules and meaning |
|---|---|---|
| id | uuid | PK. |
| assignment_id | uuid | Required FK `assignments`, cascade delete. |
| student_id | uuid | Required FK `profiles`, restrict delete. |
| attempt_number | integer | Required, positive; unique per assignment/student. |
| submitted_at | timestamptz | Required, defaults now. |
| comments | text | ? Student comment. |
| status | varchar(20) | Required CHECK `SUBMITTED`, `LATE`, `GRADED`, `RETURNED`. |
| score | numeric(8,2) | ? Nonnegative score. |
| feedback | text | ? Teacher feedback; expose only when authorized/published. |
| created_at | timestamptz | Required creation time. |
| updated_at | timestamptz | Required update time. |

## `exams`

| Column | Type | Rules and meaning |
|---|---|---|
| id | uuid | PK. |
| course_id | uuid | Required FK `courses`, cascade delete. |
| module_id | uuid | ? Module in the same course (`V3` composite FK). |
| title | varchar(200) | Required exam title. |
| description | text | ? Description. |
| opens_at | timestamptz | ? Opening instant. |
| closes_at | timestamptz | ? Closing instant; after opening when both are set. |
| duration_minutes | integer | Required and positive. |
| max_attempts | integer | Required, defaults 1, positive. |
| randomize_questions | boolean | Required, defaults false. |
| status | varchar(20) | Required, defaults `DRAFT`; CHECK `DRAFT`, `PUBLISHED`, `CLOSED`. |
| created_by | uuid | Required FK creator profile, restrict delete. |
| created_at | timestamptz | Required creation time. |
| updated_at | timestamptz | Required update time. |

## `questions`

| Column | Type | Rules and meaning |
|---|---|---|
| id | uuid | PK. |
| exam_id | uuid | Required FK `exams`, cascade delete. |
| question_type | varchar(20) | Required CHECK `SINGLE_CHOICE`, `MULTIPLE_CHOICE`, `TRUE_FALSE`, `ESSAY`. |
| prompt | text | Required prompt. |
| points | numeric(8,2) | Required, positive. |
| position | integer | Required, nonnegative, unique within exam. |
| created_at | timestamptz | Required creation time. |
| updated_at | timestamptz | Required update time. |

## `answer_options`

| Column | Type | Rules and meaning |
|---|---|---|
| id | uuid | PK. |
| question_id | uuid | Required FK `questions`, cascade delete. |
| option_text | text | Required option text. |
| is_correct | boolean | Required, defaults false; confidential grading data, never student-facing. |
| position | integer | Required, nonnegative, unique within question. |
| created_at | timestamptz | Required; added in `V3`. |
| updated_at | timestamptz | Required; added in `V3`. |

## Important indexes and integrity rules

The following are the named indexes and constraints established by migrations V1–V5. PostgreSQL also creates indexes to support primary and unique constraints.

- Unique keys: `profiles.email`; `refresh_tokens.token_hash`; `(course_id, teacher_id)` in `course_teachers`; `(course_id, student_id)` in `enrollments`; `(module_id, position)` in `lessons`; `(student_id, assignment_id)` in `submissions`; `(exam_id, student_id, attempt_number)` in `exam_attempts`; `(exam_id, position)` in `questions`; `(question_id, position)` in `answer_options`; `(live_class_id, student_id)` in `attendance`.
- V3 composite unique keys bind child rows to their parent scope: `uq_modules_course_id`, `uq_lessons_module_id`, `uq_questions_exam_id`, `uq_exam_attempts_exam_id`, `uq_answer_options_question_id`, and `uq_exam_answers_id_question`.
- V3 composite foreign keys ensure materials, assignments, exams, questions, attempts, answers, and selected options reference records in the same course, module, exam, question, or attempt as applicable. See the column descriptions above for each relationship.
- Checks constrain role and status values, positive ordering/durations/attempt numbers, nonnegative scores and points, and valid score ranges. `materials` has a V3 check for its course/module/lesson hierarchy. Grades cannot reference both a submission and an exam attempt at once.
- Named lookup indexes include `idx_refresh_tokens_profile`, `idx_course_teachers_teacher`, `idx_enrollments_student_status`, `idx_materials_course`, `idx_materials_module`, `idx_materials_lesson`, `idx_assignments_course_due`, `idx_assignments_module`, `idx_submissions_student`, `idx_submissions_assignment_status`, `idx_exams_course_open_close`, `idx_exams_module`, `idx_exam_attempts_student`, `idx_answer_options_question`, `idx_exam_answers_question`, `idx_exam_answer_options_question`, `idx_exam_answer_options_option`, `idx_grades_student_course`, `idx_grades_course_student`, `idx_grades_graded_by`, `idx_live_classes_course_start`, `idx_live_classes_teacher_start`, `idx_attendance_student`, and `idx_notifications_recipient_unread`.
- Partial indexes cover active/non-deleted materials, assignments with a module, exams with a module, unread notifications, and unique active storage object keys (`uq_materials_active_storage_object`). These predicates are defined by the migrations.

## Row-level security and runtime grants

V3 enables RLS on the academic tables. V4 adds the `lms_backend_access` policy for `lms_app` and grants that runtime role CRUD access to the academic tables when the role exists. The policy permits the backend role at the SQL layer; per-user and per-role authorization is enforced by the Spring application. `profiles` and `refresh_tokens` are handled separately by the migration grants. Do not expose the database runtime credentials to the browser.

## `exam_attempts`

| Column | Type | Rules and meaning |
|---|---|---|
| id | uuid | PK. |
| exam_id | uuid | Required FK `exams`, cascade delete. |
| student_id | uuid | Required FK `profiles`, restrict delete. |
| attempt_number | integer | Required, positive, unique per exam/student. |
| started_at | timestamptz | Required, defaults now. |
| deadline_at | timestamptz | Required, after started_at. |
| submitted_at | timestamptz | ? Submission time. |
| status | varchar(20) | Required, defaults `IN_PROGRESS`; CHECK `IN_PROGRESS`, `SUBMITTED`, `GRADED`, `EXPIRED`. |
| score | numeric(8,2) | ? Nonnegative, confidential until release. |
| created_at | timestamptz | Required creation time. |
| updated_at | timestamptz | Required update time. |

## `exam_answers`

| Column | Type | Rules and meaning |
|---|---|---|
| id | uuid | PK. |
| exam_id | uuid | Required; added in `V3` and constrained to match attempt and question exams. |
| attempt_id | uuid | Required FK to an attempt in `exam_id`, cascade delete. |
| question_id | uuid | Required FK to a question in `exam_id`, restrict delete. |
| answer_text | text | ? Free-text response. |
| is_correct | boolean | ? Confidential grading result; never student-facing before release. |
| awarded_points | numeric(8,2) | ? Nonnegative, confidential score for this answer. |
| graded_at | timestamptz | ? Grading instant. |
| created_at | timestamptz | Required creation time. |
| updated_at | timestamptz | Required update time. |

## `exam_answer_options`

Added in `V3` to model selected options for single/multiple-choice answers.

| Column | Type | Rules and meaning |
|---|---|---|
| exam_answer_id | uuid | PK component; composite FK to `exam_answers`, cascade delete. |
| question_id | uuid | Required; composite FKs ensure option and answer question match. |
| answer_option_id | uuid | PK component; FK to an option for question_id, restrict delete. |
| created_at | timestamptz | Required selection creation time. |

## `grades`

| Column | Type | Rules and meaning |
|---|---|---|
| id | uuid | PK. |
| course_id | uuid | Required FK `courses`, cascade delete. |
| student_id | uuid | Required FK `profiles`, restrict delete. |
| source_type | varchar(20) | Required CHECK `ASSIGNMENT`, `EXAM`, `MANUAL`. |
| submission_id | uuid | ? FK `submissions`, set null on deletion. Mutually exclusive with exam_attempt_id. |
| exam_attempt_id | uuid | ? FK `exam_attempts`, set null on deletion. Mutually exclusive with submission_id. |
| title | varchar(200) | Required grade label. |
| score | numeric(8,2) | Required, nonnegative, no greater than max_score. |
| max_score | numeric(8,2) | Required, positive. |
| feedback | text | ? Feedback; privacy-controlled. |
| graded_by | uuid | Required FK grader profile, restrict delete. |
| graded_at | timestamptz | Required grading instant. |
| created_at | timestamptz | Required creation time. |
| updated_at | timestamptz | Required update time. |

## `live_classes`

| Column | Type | Rules and meaning |
|---|---|---|
| id | uuid | PK. |
| course_id | uuid | Required FK `courses`, cascade delete. |
| teacher_id | uuid | Required FK teacher profile, restrict delete. |
| title | varchar(200) | Required session title. |
| description | text | ? Description. |
| starts_at | timestamptz | Required start instant. |
| duration_minutes | integer | Required, positive. |
| access_url | text | Required provider URL; issue only to authorized enrollees. |
| status | varchar(20) | Required, defaults `SCHEDULED`; CHECK `SCHEDULED`, `LIVE`, `COMPLETED`, `CANCELLED`. |
| created_at | timestamptz | Required creation time. |
| updated_at | timestamptz | Required update time. |

## `attendance`

| Column | Type | Rules and meaning |
|---|---|---|
| id | uuid | PK. |
| live_class_id | uuid | Required FK `live_classes`, cascade delete. |
| student_id | uuid | Required FK `profiles`, restrict delete. |
| status | varchar(20) | Required CHECK `PRESENT`, `LATE`, `ABSENT`, `EXCUSED`. |
| joined_at | timestamptz | ? Join instant. |
| left_at | timestamptz | ? Leave instant. |
| marked_by | uuid | ? FK to marker profile, set null on delete. |
| created_at | timestamptz | Required creation time. |
| updated_at | timestamptz | Required update time. |

Unique `(live_class_id, student_id)` permits one attendance record per student/session.

## `notifications`

| Column | Type | Rules and meaning |
|---|---|---|
| id | uuid | PK. |
| recipient_id | uuid | Required FK `profiles`, cascade delete. |
| notification_type | varchar(40) | Required application-defined category. |
| title | varchar(200) | Required title. |
| message | text | Required message. |
| resource_type | varchar(40) | ? Related resource kind. |
| resource_id | uuid | ? Related resource UUID (polymorphic, no FK). |
| read_at | timestamptz | ? Read instant; null means unread. |
| created_at | timestamptz | Required creation time. |
| updated_at | timestamptz | Required; added in `V3`. |
