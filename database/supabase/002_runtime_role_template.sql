-- PLANTILLA DE REFERENCIA. Sustituya localmente la contraseña por un secreto único generado;
-- no incluya una copia con el secreto en Git. Ejecute una sola vez como propietario de la base
-- del proyecto Supabase antes de Flyway. El propietario de migraciones debe ser postgres o deben ajustarse los permisos de V3.
CREATE ROLE lms_app
    LOGIN
    PASSWORD 'REPLACE_WITH_A_UNIQUE_RANDOM_SECRET'
    NOSUPERUSER NOCREATEDB NOCREATEROLE NOINHERIT NOBYPASSRLS;
GRANT CONNECT ON DATABASE postgres TO lms_app;
GRANT USAGE ON SCHEMA public TO lms_app;
