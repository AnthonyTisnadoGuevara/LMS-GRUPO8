-- Para una base existente donde V3 se aplicó antes de crear lms_app.
GRANT CONNECT ON DATABASE postgres TO lms_app;
GRANT USAGE ON SCHEMA public TO lms_app;
GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE public.profiles, public.refresh_tokens TO lms_app;
