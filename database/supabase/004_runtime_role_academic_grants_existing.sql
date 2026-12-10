-- Run only when lms_app was created after Flyway V4 had already completed.
DO $$
DECLARE table_name text;
BEGIN
    FOREACH table_name IN ARRAY ARRAY[
        'courses','course_teachers','enrollments','modules','lessons','materials',
        'assignments','submissions','exams','questions','answer_options','exam_attempts',
        'exam_answers','exam_answer_options','grades','live_classes','attendance','notifications'
    ] LOOP
        IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname='public' AND tablename=table_name AND policyname='lms_backend_access') THEN
            EXECUTE format('CREATE POLICY lms_backend_access ON public.%I FOR ALL TO lms_app USING (true) WITH CHECK (true)', table_name);
        END IF;
        EXECUTE format('GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE public.%I TO lms_app', table_name);
    END LOOP;
END $$;
