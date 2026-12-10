-- Read-only smoke checks after Flyway has run against the intended Supabase project.
-- Ejecute desde el SQL Editor de Supabase con una cuenta administradora; no es una migración.
SELECT installed_rank, version, description, success
FROM public.flyway_schema_history
ORDER BY installed_rank;

WITH required(table_name) AS (
    VALUES ('profiles'),('refresh_tokens'),('courses'),('course_teachers'),('enrollments'),
           ('modules'),('lessons'),('materials'),('assignments'),('submissions'),('exams'),
           ('questions'),('answer_options'),('exam_attempts'),('exam_answers'),('grades'),
           ('live_classes'),('attendance'),('notifications'),('exam_answer_options')
)
SELECT required.table_name, to_regclass('public.' || quote_ident(required.table_name)) IS NOT NULL AS exists
FROM required
ORDER BY required.table_name;

SELECT c.relname AS table_name, c.relrowsecurity AS rls_enabled,
       c.relforcerowsecurity AS rls_forced
FROM pg_class c JOIN pg_namespace n ON n.oid=c.relnamespace
WHERE n.nspname='public' AND c.relkind='r'
  AND c.relname IN ('courses','course_teachers','enrollments','modules','lessons','materials',
      'assignments','submissions','exams','questions','answer_options','exam_attempts',
      'exam_answers','exam_answer_options','grades','live_classes','attendance','notifications')
ORDER BY c.relname;

SELECT rolname, rolcanlogin, rolsuper, rolbypassrls
FROM pg_roles WHERE rolname IN ('lms_app','anon','authenticated','service_role')
ORDER BY rolname;

SELECT has_table_privilege('lms_app', 'public.profiles', 'SELECT') AS app_can_read_profiles,
       has_table_privilege('lms_app', 'public.refresh_tokens', 'INSERT') AS app_can_create_refresh_token,
       has_table_privilege('lms_app', 'public.courses', 'SELECT') AS app_can_read_courses,
       has_table_privilege('anon', 'public.profiles', 'SELECT') AS anon_can_read_profiles,
       has_table_privilege('authenticated', 'public.exam_answers', 'SELECT') AS authenticated_can_read_exam_answers;
