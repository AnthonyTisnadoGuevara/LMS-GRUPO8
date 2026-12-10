-- Apply in the Supabase SQL Editor for a dedicated LMS project.
-- No public or authenticated object policies are created. The bucket stays private.
INSERT INTO storage.buckets (id, name, public)
VALUES ('lms-private', 'lms-private', false)
ON CONFLICT (id) DO UPDATE SET public = false;
