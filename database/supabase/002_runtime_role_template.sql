-- TEMPLATE ONLY. Replace the password locally with a unique generated secret;
-- never commit a populated copy. Run once as the Supabase project database owner
-- before Flyway. The migration owner must be postgres or adjust V3 grants.
CREATE ROLE lms_app
    LOGIN
    PASSWORD 'REPLACE_WITH_A_UNIQUE_RANDOM_SECRET'
    NOSUPERUSER NOCREATEDB NOCREATEROLE NOINHERIT NOBYPASSRLS;
GRANT CONNECT ON DATABASE postgres TO lms_app;
GRANT USAGE ON SCHEMA public TO lms_app;
