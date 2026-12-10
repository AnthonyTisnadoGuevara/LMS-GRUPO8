CREATE TABLE courses (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), name varchar(200) NOT NULL, code varchar(40) NOT NULL UNIQUE,
 description text, image_url text, starts_at timestamptz, ends_at timestamptz,
 status varchar(20) NOT NULL DEFAULT 'DRAFT' CHECK (status IN ('DRAFT','ACTIVE','ARCHIVED')),
 created_at timestamptz NOT NULL DEFAULT now(), updated_at timestamptz NOT NULL DEFAULT now(),
 CHECK (ends_at IS NULL OR starts_at IS NULL OR ends_at > starts_at)
);
CREATE TABLE course_teachers (
 course_id uuid NOT NULL REFERENCES courses(id) ON DELETE CASCADE,
 teacher_id uuid NOT NULL REFERENCES profiles(id) ON DELETE RESTRICT,
 assigned_at timestamptz NOT NULL DEFAULT now(), PRIMARY KEY(course_id,teacher_id)
);
CREATE INDEX idx_course_teachers_teacher ON course_teachers(teacher_id);
CREATE TABLE enrollments (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), course_id uuid NOT NULL REFERENCES courses(id) ON DELETE CASCADE,
 student_id uuid NOT NULL REFERENCES profiles(id) ON DELETE RESTRICT,
 status varchar(20) NOT NULL DEFAULT 'ACTIVE' CHECK (status IN ('ACTIVE','WITHDRAWN','COMPLETED')),
 enrolled_at timestamptz NOT NULL DEFAULT now(), updated_at timestamptz NOT NULL DEFAULT now(), UNIQUE(course_id,student_id)
);
CREATE INDEX idx_enrollments_student_status ON enrollments(student_id,status);
CREATE TABLE modules (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), course_id uuid NOT NULL REFERENCES courses(id) ON DELETE CASCADE,
 title varchar(200) NOT NULL, description text, position integer NOT NULL CHECK(position >= 0),
 published boolean NOT NULL DEFAULT false, created_at timestamptz NOT NULL DEFAULT now(), updated_at timestamptz NOT NULL DEFAULT now(), UNIQUE(course_id,position)
);
CREATE TABLE lessons (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), module_id uuid NOT NULL REFERENCES modules(id) ON DELETE CASCADE,
 title varchar(200) NOT NULL, content text, position integer NOT NULL CHECK(position >= 0),
 published boolean NOT NULL DEFAULT false, created_at timestamptz NOT NULL DEFAULT now(), updated_at timestamptz NOT NULL DEFAULT now(), UNIQUE(module_id,position)
);
CREATE TABLE materials (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), course_id uuid NOT NULL REFERENCES courses(id) ON DELETE CASCADE,
 module_id uuid REFERENCES modules(id) ON DELETE SET NULL, lesson_id uuid REFERENCES lessons(id) ON DELETE SET NULL,
 title varchar(200) NOT NULL, description text, material_type varchar(20) NOT NULL CHECK(material_type IN ('FILE','VIDEO','LINK')),
 storage_bucket varchar(100), storage_key text, external_url text, mime_type varchar(150), size_bytes bigint CHECK(size_bytes IS NULL OR size_bytes >= 0),
 created_by uuid NOT NULL REFERENCES profiles(id) ON DELETE RESTRICT, deleted_at timestamptz,
 created_at timestamptz NOT NULL DEFAULT now(), updated_at timestamptz NOT NULL DEFAULT now(),
 CHECK ((material_type='FILE' AND storage_bucket IS NOT NULL AND storage_key IS NOT NULL) OR (material_type IN ('VIDEO','LINK') AND external_url IS NOT NULL))
);
CREATE INDEX idx_materials_course ON materials(course_id) WHERE deleted_at IS NULL;
CREATE TABLE assignments (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), course_id uuid NOT NULL REFERENCES courses(id) ON DELETE CASCADE,
 module_id uuid REFERENCES modules(id) ON DELETE SET NULL, title varchar(200) NOT NULL, description text, instructions text,
 published_at timestamptz, due_at timestamptz, max_score numeric(8,2) NOT NULL CHECK(max_score > 0),
 max_attempts integer NOT NULL DEFAULT 1 CHECK(max_attempts > 0), allow_late boolean NOT NULL DEFAULT false,
 status varchar(20) NOT NULL DEFAULT 'DRAFT' CHECK(status IN ('DRAFT','PUBLISHED','CLOSED')),
 created_by uuid NOT NULL REFERENCES profiles(id) ON DELETE RESTRICT, created_at timestamptz NOT NULL DEFAULT now(), updated_at timestamptz NOT NULL DEFAULT now(),
 CHECK(due_at IS NULL OR published_at IS NULL OR due_at >= published_at)
);
CREATE INDEX idx_assignments_course_due ON assignments(course_id,due_at);
CREATE TABLE submissions (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), assignment_id uuid NOT NULL REFERENCES assignments(id) ON DELETE CASCADE,
 student_id uuid NOT NULL REFERENCES profiles(id) ON DELETE RESTRICT, attempt_number integer NOT NULL CHECK(attempt_number > 0),
 submitted_at timestamptz NOT NULL DEFAULT now(), comments text, status varchar(20) NOT NULL CHECK(status IN ('SUBMITTED','LATE','GRADED','RETURNED')),
 score numeric(8,2) CHECK(score IS NULL OR score >= 0), feedback text,
 created_at timestamptz NOT NULL DEFAULT now(), updated_at timestamptz NOT NULL DEFAULT now(), UNIQUE(assignment_id,student_id,attempt_number)
);
CREATE INDEX idx_submissions_student ON submissions(student_id,assignment_id);
CREATE TABLE exams (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), course_id uuid NOT NULL REFERENCES courses(id) ON DELETE CASCADE,
 module_id uuid REFERENCES modules(id) ON DELETE SET NULL, title varchar(200) NOT NULL, description text,
 opens_at timestamptz, closes_at timestamptz, duration_minutes integer NOT NULL CHECK(duration_minutes > 0),
 max_attempts integer NOT NULL DEFAULT 1 CHECK(max_attempts > 0), randomize_questions boolean NOT NULL DEFAULT false,
 status varchar(20) NOT NULL DEFAULT 'DRAFT' CHECK(status IN ('DRAFT','PUBLISHED','CLOSED')),
 created_by uuid NOT NULL REFERENCES profiles(id) ON DELETE RESTRICT, created_at timestamptz NOT NULL DEFAULT now(), updated_at timestamptz NOT NULL DEFAULT now(),
 CHECK(closes_at IS NULL OR opens_at IS NULL OR closes_at > opens_at)
);
CREATE TABLE questions (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), exam_id uuid NOT NULL REFERENCES exams(id) ON DELETE CASCADE,
 question_type varchar(20) NOT NULL CHECK(question_type IN ('SINGLE_CHOICE','MULTIPLE_CHOICE','TRUE_FALSE','ESSAY')),
 prompt text NOT NULL, points numeric(8,2) NOT NULL CHECK(points > 0), position integer NOT NULL CHECK(position >= 0),
 created_at timestamptz NOT NULL DEFAULT now(), updated_at timestamptz NOT NULL DEFAULT now(), UNIQUE(exam_id,position)
);
CREATE TABLE answer_options (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), question_id uuid NOT NULL REFERENCES questions(id) ON DELETE CASCADE,
 option_text text NOT NULL, is_correct boolean NOT NULL DEFAULT false, position integer NOT NULL CHECK(position >= 0), UNIQUE(question_id,position)
);
CREATE TABLE exam_attempts (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), exam_id uuid NOT NULL REFERENCES exams(id) ON DELETE CASCADE,
 student_id uuid NOT NULL REFERENCES profiles(id) ON DELETE RESTRICT, attempt_number integer NOT NULL CHECK(attempt_number > 0),
 started_at timestamptz NOT NULL DEFAULT now(), deadline_at timestamptz NOT NULL, submitted_at timestamptz,
 status varchar(20) NOT NULL DEFAULT 'IN_PROGRESS' CHECK(status IN ('IN_PROGRESS','SUBMITTED','GRADED','EXPIRED')),
 score numeric(8,2) CHECK(score IS NULL OR score >= 0), created_at timestamptz NOT NULL DEFAULT now(), updated_at timestamptz NOT NULL DEFAULT now(),
 UNIQUE(exam_id,student_id,attempt_number), CHECK(deadline_at > started_at)
);
CREATE INDEX idx_exam_attempts_student ON exam_attempts(student_id,exam_id);
CREATE TABLE exam_answers (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), attempt_id uuid NOT NULL REFERENCES exam_attempts(id) ON DELETE CASCADE,
 question_id uuid NOT NULL REFERENCES questions(id) ON DELETE RESTRICT, answer_text text, is_correct boolean,
 awarded_points numeric(8,2) CHECK(awarded_points IS NULL OR awarded_points >= 0), graded_at timestamptz,
 created_at timestamptz NOT NULL DEFAULT now(), updated_at timestamptz NOT NULL DEFAULT now(), UNIQUE(attempt_id,question_id)
);
CREATE TABLE grades (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), course_id uuid NOT NULL REFERENCES courses(id) ON DELETE CASCADE,
 student_id uuid NOT NULL REFERENCES profiles(id) ON DELETE RESTRICT,
 source_type varchar(20) NOT NULL CHECK(source_type IN ('ASSIGNMENT','EXAM','MANUAL')),
 submission_id uuid REFERENCES submissions(id) ON DELETE SET NULL, exam_attempt_id uuid REFERENCES exam_attempts(id) ON DELETE SET NULL,
 title varchar(200) NOT NULL, score numeric(8,2) NOT NULL CHECK(score >= 0), max_score numeric(8,2) NOT NULL CHECK(max_score > 0),
 feedback text, graded_by uuid NOT NULL REFERENCES profiles(id) ON DELETE RESTRICT, graded_at timestamptz NOT NULL DEFAULT now(),
 created_at timestamptz NOT NULL DEFAULT now(), updated_at timestamptz NOT NULL DEFAULT now(),
 CHECK(score <= max_score), CHECK((submission_id IS NULL OR exam_attempt_id IS NULL))
);
CREATE INDEX idx_grades_student_course ON grades(student_id,course_id);
CREATE TABLE live_classes (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), course_id uuid NOT NULL REFERENCES courses(id) ON DELETE CASCADE,
 teacher_id uuid NOT NULL REFERENCES profiles(id) ON DELETE RESTRICT, title varchar(200) NOT NULL, description text,
 starts_at timestamptz NOT NULL, duration_minutes integer NOT NULL CHECK(duration_minutes > 0), access_url text NOT NULL,
 status varchar(20) NOT NULL DEFAULT 'SCHEDULED' CHECK(status IN ('SCHEDULED','LIVE','COMPLETED','CANCELLED')),
 created_at timestamptz NOT NULL DEFAULT now(), updated_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX idx_live_classes_course_start ON live_classes(course_id,starts_at);
CREATE TABLE attendance (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), live_class_id uuid NOT NULL REFERENCES live_classes(id) ON DELETE CASCADE,
 student_id uuid NOT NULL REFERENCES profiles(id) ON DELETE RESTRICT, status varchar(20) NOT NULL CHECK(status IN ('PRESENT','LATE','ABSENT','EXCUSED')),
 joined_at timestamptz, left_at timestamptz, marked_by uuid REFERENCES profiles(id) ON DELETE SET NULL,
 created_at timestamptz NOT NULL DEFAULT now(), updated_at timestamptz NOT NULL DEFAULT now(), UNIQUE(live_class_id,student_id)
);
CREATE TABLE notifications (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), recipient_id uuid NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
 notification_type varchar(40) NOT NULL, title varchar(200) NOT NULL, message text NOT NULL,
 resource_type varchar(40), resource_id uuid, read_at timestamptz,
 created_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX idx_notifications_recipient_unread ON notifications(recipient_id,created_at DESC) WHERE read_at IS NULL;

