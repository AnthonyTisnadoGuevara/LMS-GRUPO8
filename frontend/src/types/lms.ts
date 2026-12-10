import type { UserRole } from './auth'

export interface UserView { id: string; email: string; firstName: string; lastName: string; role: UserRole; active: boolean }
export interface CoursePerson { id: string; email: string; firstName: string; lastName: string; role: UserRole }
export interface CourseView { id: string; name: string; code: string; description: string | null; imageUrl: string | null; startsAt: string | null; endsAt: string | null; status: 'DRAFT' | 'ACTIVE' | 'ARCHIVED'; teachers: CoursePerson[] }
export interface EnrollmentView { id: string; courseId: string; courseName: string; studentId: string; studentEmail: string; studentName: string; status: 'ACTIVE' | 'WITHDRAWN' | 'COMPLETED'; enrolledAt: string }
export interface ModuleView { id: string; courseId: string; title: string; description: string | null; position: number; published: boolean; lessons: LessonView[] }
export interface LessonView { id: string; title: string; content: string | null; position: number; published: boolean }
export interface MaterialView { id: string; courseId: string; moduleId: string | null; lessonId: string | null; title: string; description: string | null; url: string }
export interface AssignmentView { id: string; courseId: string; title: string; description: string | null; instructions: string | null; publishedAt: string | null; dueAt: string | null; maxScore: number; maxAttempts: number; allowLate: boolean; status: string }
export interface SubmissionView { id: string; assignmentId: string; studentId: string; studentName: string; attemptNumber: number; submittedAt: string; comments: string | null; status: string; score: number | null; feedback: string | null }
export interface ExamView { id: string; courseId: string; title: string; description: string | null; opensAt: string | null; closesAt: string | null; durationMinutes: number; maxAttempts: number; randomizeQuestions: boolean; status: string }
export interface ExamQuestion { id: string; type: 'SINGLE_CHOICE' | 'MULTIPLE_CHOICE' | 'TRUE_FALSE' | 'ESSAY'; prompt: string; points: number; position: number; options: { id: string; text: string; position: number }[] }
export interface ExamSolution extends Omit<ExamQuestion,'options'> { options: { id:string;text:string;position:number;correct:boolean }[] }
export interface ExamAttempt { id: string; examId: string; attemptNumber: number; startedAt: string; deadlineAt: string; submittedAt: string | null; status: string; score: number | null; questions: ExamQuestion[] }
export interface SavedExamQuestion extends ExamQuestion { answerText: string | null; selectedOptionIds: string[] }
export interface ActiveExamAttempt { id: string; examId: string; attemptNumber: number; startedAt: string; deadlineAt: string; status: string; questions: SavedExamQuestion[] }
export interface ExamAttemptReview { id: string; examId: string; attemptNumber: number; studentId: string; studentName: string; status: string; startedAt: string; deadlineAt: string; submittedAt: string | null; score: number | null; pendingManual: boolean; answers: { questionId: string; type: ExamQuestion['type']; prompt: string; maxPoints: number; answerText: string | null; selectedOptions: ExamQuestion['options']; awardedPoints: number | null; pendingManual: boolean }[] }
export interface PageResult<T> { content: T[]; totalElements: number; totalPages: number; number: number; size: number }
export interface GradeView { id: string; courseId: string; studentId: string; sourceType: string; submissionId: string | null; attemptId: string | null; title: string; score: number; maxScore: number; feedback: string | null; gradedAt: string }
export interface LiveClassView { id: string; courseId: string; title: string; description: string | null; startsAt: string; durationMinutes: number; accessUrl: string; status: string }
export interface AttendanceView { id: string; liveClassId: string; courseId: string; studentId: string; studentName: string; status: 'PRESENT' | 'LATE' | 'ABSENT' | 'EXCUSED'; joinedAt: string | null; leftAt: string | null }
