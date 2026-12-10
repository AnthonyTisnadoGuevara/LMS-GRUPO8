-- Ejecute en el SQL Editor de Supabase para un proyecto dedicado a LMSIAC.
-- No crea políticas para acceso público ni usuarios autenticados; el bucket permanece privado.
INSERT INTO storage.buckets (id, name, public)
VALUES ('lms-private', 'lms-private', false)
ON CONFLICT (id) DO UPDATE SET public = false;
