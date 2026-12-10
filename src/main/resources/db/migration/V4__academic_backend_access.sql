-- Keep academic RLS enabled and grant access only to the private Spring runtime role.
-- Row-level ownership is enforced by Spring services using the verified JWT profile.
DO $$
DECLARE table_name text;
BEGIN
    IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'lms_app') THEN
        FOREACH table_name IN ARRAY ARRAY[
            'courses','course_teachers','enrollments','modules','lessons','materials',
            'assignments','submissions','exams','questions','answer_options','exam_attempts',
            'exam_answers','exam_answer_options','grades','live_classes','attendance','notifications'
        ] LOOP
            EXECUTE format('CREATE POLICY lms_backend_access ON public.%I FOR ALL TO lms_app USING (true) WITH CHECK (true)', table_name);
            EXECUTE format('GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE public.%I TO lms_app', table_name);
        END LOOP;
    END IF;
END $$;
