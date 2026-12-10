-- Incremental fixes only. V1 and V2 remain immutable.
-- Hibernate maps RefreshToken.tokenHash as varchar(64), not PostgreSQL bpchar.
ALTER TABLE refresh_tokens
    ALTER COLUMN token_hash TYPE varchar(64)
    USING btrim(token_hash)::varchar(64);

-- Keep the common audit columns consistent for notifications.
ALTER TABLE notifications
    ADD COLUMN updated_at timestamptz NOT NULL DEFAULT now();

-- Composite keys let foreign keys ensure that referenced objects belong to the same parent.
ALTER TABLE modules ADD CONSTRAINT uq_modules_course_id UNIQUE (course_id, id);
ALTER TABLE lessons ADD CONSTRAINT uq_lessons_module_id UNIQUE (module_id, id);
ALTER TABLE questions ADD CONSTRAINT uq_questions_exam_id UNIQUE (exam_id, id);
ALTER TABLE exam_attempts ADD CONSTRAINT uq_exam_attempts_exam_id UNIQUE (exam_id, id);
ALTER TABLE answer_options ADD CONSTRAINT uq_answer_options_question_id UNIQUE (question_id, id);
ALTER TABLE exam_answers ADD CONSTRAINT uq_exam_answers_id_question UNIQUE (id, question_id);

-- Ensure a material's course/module/lesson hierarchy cannot disagree.
ALTER TABLE materials
    ADD CONSTRAINT ck_materials_lesson_requires_module CHECK (lesson_id IS NULL OR module_id IS NOT NULL),
    ADD CONSTRAINT fk_materials_course_module FOREIGN KEY (course_id, module_id)
        REFERENCES modules (course_id, id) ON DELETE CASCADE,
    ADD CONSTRAINT fk_materials_module_lesson FOREIGN KEY (module_id, lesson_id)
        REFERENCES lessons (module_id, id) ON DELETE CASCADE;

-- Ensure a module attached to an assignment or exam belongs to that same course.
ALTER TABLE assignments
    ADD CONSTRAINT fk_assignments_course_module FOREIGN KEY (course_id, module_id)
        REFERENCES modules (course_id, id) ON DELETE CASCADE;
ALTER TABLE exams
    ADD CONSTRAINT fk_exams_course_module FOREIGN KEY (course_id, module_id)
        REFERENCES modules (course_id, id) ON DELETE CASCADE;

-- Bind each answer to a question from the exam that owns its attempt.
ALTER TABLE exam_answers ADD COLUMN exam_id uuid;
UPDATE exam_answers ea
SET exam_id = attempt.exam_id
FROM exam_attempts attempt
WHERE attempt.id = ea.attempt_id;
ALTER TABLE exam_answers ALTER COLUMN exam_id SET NOT NULL;
ALTER TABLE exam_answers
    ADD CONSTRAINT fk_exam_answers_attempt_exam FOREIGN KEY (exam_id, attempt_id)
        REFERENCES exam_attempts (exam_id, id) ON DELETE CASCADE,
    ADD CONSTRAINT fk_exam_answers_question_exam FOREIGN KEY (exam_id, question_id)
        REFERENCES questions (exam_id, id) ON DELETE RESTRICT;

-- Support selecting one or more objective answer options without exposing correctness
-- through a student-facing answer payload. Application DTOs must still omit is_correct.
CREATE TABLE exam_answer_options (
    exam_answer_id uuid NOT NULL,
    question_id uuid NOT NULL,
    answer_option_id uuid NOT NULL,
    created_at timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (exam_answer_id, answer_option_id),
    CONSTRAINT fk_exam_answer_options_answer FOREIGN KEY (exam_answer_id, question_id)
        REFERENCES exam_answers (id, question_id) ON DELETE CASCADE,
    CONSTRAINT fk_exam_answer_options_option FOREIGN KEY (question_id, answer_option_id)
        REFERENCES answer_options (question_id, id) ON DELETE RESTRICT
);

-- Index foreign keys and common filters not already covered by a leading unique/PK index.
CREATE INDEX idx_materials_module ON materials(module_id) WHERE module_id IS NOT NULL;
CREATE INDEX idx_materials_lesson ON materials(lesson_id) WHERE lesson_id IS NOT NULL;
CREATE INDEX idx_assignments_module ON assignments(module_id) WHERE module_id IS NOT NULL;
CREATE INDEX idx_submissions_assignment_status ON submissions(assignment_id, status);
CREATE INDEX idx_exams_course_open_close ON exams(course_id, opens_at, closes_at);
CREATE INDEX idx_exams_module ON exams(module_id) WHERE module_id IS NOT NULL;
CREATE INDEX idx_answer_options_question ON answer_options(question_id);
CREATE INDEX idx_exam_answers_question ON exam_answers(question_id);
CREATE INDEX idx_grades_graded_by ON grades(graded_by);
CREATE INDEX idx_live_classes_teacher_start ON live_classes(teacher_id, starts_at);
CREATE INDEX idx_attendance_student ON attendance(student_id, live_class_id);
CREATE INDEX idx_exam_answer_options_question ON exam_answer_options(question_id);
CREATE INDEX idx_exam_answer_options_option ON exam_answer_options(answer_option_id);

-- Supabase auto-exposed API roles receive no direct SQL privileges to LMS data.
-- The Spring service connects over PostgreSQL with a separately granted runtime role.
REVOKE ALL PRIVILEGES ON ALL TABLES IN SCHEMA public FROM PUBLIC;
ALTER DEFAULT PRIVILEGES IN SCHEMA public
    REVOKE ALL PRIVILEGES ON TABLES FROM PUBLIC;
DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'anon') THEN
        EXECUTE 'REVOKE ALL PRIVILEGES ON ALL TABLES IN SCHEMA public FROM anon';
        EXECUTE 'ALTER DEFAULT PRIVILEGES IN SCHEMA public REVOKE ALL PRIVILEGES ON TABLES FROM anon';
    END IF;
    IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'authenticated') THEN
        EXECUTE 'REVOKE ALL PRIVILEGES ON ALL TABLES IN SCHEMA public FROM authenticated';
        EXECUTE 'ALTER DEFAULT PRIVILEGES IN SCHEMA public REVOKE ALL PRIVILEGES ON TABLES FROM authenticated';
    END IF;
END $$;
ALTER TABLE answer_options
    ADD COLUMN created_at timestamptz NOT NULL DEFAULT now(),
    ADD COLUMN updated_at timestamptz NOT NULL DEFAULT now();

-- The only JPA-backed tables currently used by the Spring runtime.
DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'lms_app') THEN
        EXECUTE 'GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE profiles, refresh_tokens TO lms_app';
    END IF;
END $$;
CREATE INDEX idx_grades_course_student ON grades(course_id, student_id);
CREATE UNIQUE INDEX uq_materials_active_storage_object
    ON materials(storage_bucket, storage_key)
    WHERE storage_bucket IS NOT NULL AND storage_key IS NOT NULL AND deleted_at IS NULL;

-- Academic records default to deny for every non-owner until authorization-aware
-- policies are added with their Spring modules. Identity tables stay backend-only
-- through SQL grants because the LMS JWT is not a Supabase Auth JWT.
ALTER TABLE courses ENABLE ROW LEVEL SECURITY;
ALTER TABLE course_teachers ENABLE ROW LEVEL SECURITY;
ALTER TABLE enrollments ENABLE ROW LEVEL SECURITY;
ALTER TABLE modules ENABLE ROW LEVEL SECURITY;
ALTER TABLE lessons ENABLE ROW LEVEL SECURITY;
ALTER TABLE materials ENABLE ROW LEVEL SECURITY;
ALTER TABLE assignments ENABLE ROW LEVEL SECURITY;
ALTER TABLE submissions ENABLE ROW LEVEL SECURITY;
ALTER TABLE exams ENABLE ROW LEVEL SECURITY;
ALTER TABLE questions ENABLE ROW LEVEL SECURITY;
ALTER TABLE answer_options ENABLE ROW LEVEL SECURITY;
ALTER TABLE exam_attempts ENABLE ROW LEVEL SECURITY;
ALTER TABLE exam_answers ENABLE ROW LEVEL SECURITY;
ALTER TABLE exam_answer_options ENABLE ROW LEVEL SECURITY;
ALTER TABLE grades ENABLE ROW LEVEL SECURITY;
ALTER TABLE live_classes ENABLE ROW LEVEL SECURITY;
ALTER TABLE attendance ENABLE ROW LEVEL SECURITY;
ALTER TABLE notifications ENABLE ROW LEVEL SECURITY;