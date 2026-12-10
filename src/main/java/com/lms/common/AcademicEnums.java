package com.lms.common;
public final class AcademicEnums {
 private AcademicEnums(){}
 public enum CourseStatus { DRAFT, ACTIVE, ARCHIVED }
 public enum EnrollmentStatus { ACTIVE, WITHDRAWN, COMPLETED }
 public enum AssignmentStatus { DRAFT, PUBLISHED, CLOSED }
 public enum SubmissionStatus { SUBMITTED, LATE, GRADED, RETURNED }
 public enum ExamStatus { DRAFT, PUBLISHED, CLOSED }
 public enum QuestionType { SINGLE_CHOICE, MULTIPLE_CHOICE, TRUE_FALSE, ESSAY }
 public enum AttemptStatus { IN_PROGRESS, SUBMITTED, GRADED, EXPIRED }
 public enum GradeSource { ASSIGNMENT, EXAM, MANUAL }
 public enum LiveClassStatus { SCHEDULED, LIVE, COMPLETED, CANCELLED }
 public enum AttendanceStatus { PRESENT, LATE, ABSENT, EXCUSED }
 public enum MaterialType { FILE, VIDEO, LINK }
}
