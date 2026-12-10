-- For an existing database where V3 ran before lms_app was created.
GRANT CONNECT ON DATABASE postgres TO lms_app;
GRANT USAGE ON SCHEMA public TO lms_app;
GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE public.profiles, public.refresh_tokens TO lms_app;
