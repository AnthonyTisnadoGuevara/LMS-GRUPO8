-- Enrollment extends BaseEntity, which maps both created_at and updated_at.
-- Keep existing rows and populate their new timestamp with the migration time.
ALTER TABLE enrollments
    ADD COLUMN created_at timestamptz NOT NULL DEFAULT now();
