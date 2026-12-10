import { apiClient } from './client'
import type { ActiveExamAttempt, AttendanceView, AssignmentView, CourseView, EnrollmentView, ExamAttempt, ExamAttemptReview, ExamSolution, ExamView, GradeView, LiveClassView, MaterialView, ModuleView, PageResult, SubmissionView, UserView } from '../../types/lms'
import type { LoginRequest, UserRole } from '../../types/auth'

const list = async <T,>(url: string) => (await apiClient.get<T[]>(url)).data
const create = async <T,>(url: string, body: unknown) => (await apiClient.post<T>(url, body)).data

export const lmsService = {
  users: () => list<UserView>('/users'),
  createUser: (body: LoginRequest & { firstName: string; lastName: string; role: UserRole }) => create<UserView>('/users', body),
  setUserRole: async (id: string, role: UserRole) => (await apiClient.put<UserView>(`/users/${id}/role`, { role })).data,
  setUserActive: async (id: string, value: boolean) => (await apiClient.put<UserView>(`/users/${id}/active`, null, { params: { value } })).data,

  courses: () => list<CourseView>('/courses'),
  course: async (id: string) => (await apiClient.get<CourseView>(`/courses/${id}`)).data,
  saveCourse: async (body: unknown, id?: string) => (await (id ? apiClient.put<CourseView>(`/courses/${id}`, body) : apiClient.post<CourseView>('/courses', body))).data,
  deactivateCourse: (id: string) => apiClient.delete(`/courses/${id}`),
  assignTeacher: (courseId: string, teacherId: string) => apiClient.put(`/courses/${courseId}/teachers/${teacherId}`),
  unassignTeacher: (courseId: string, teacherId: string) => apiClient.delete(`/courses/${courseId}/teachers/${teacherId}`),

  enrollmentsForCourse: (courseId: string) => list<EnrollmentView>(`/courses/${courseId}/enrollments`),
  myEnrollments: () => list<EnrollmentView>('/enrollments/me'),
  enroll: (courseId: string, studentId: string) => create<EnrollmentView>(`/courses/${courseId}/enrollments`, { studentId }),
  withdraw: (courseId: string, studentId: string) => apiClient.delete(`/courses/${courseId}/enrollments/${studentId}`),

  modules: (courseId: string) => list<ModuleView>(`/courses/${courseId}/modules`),
  saveModule: async (courseId: string, body: unknown, id?: string) => (await (id ? apiClient.put<ModuleView>(`/modules/${id}`, body) : apiClient.post<ModuleView>(`/courses/${courseId}/modules`, body))).data,
  deleteModule: (id: string) => apiClient.delete(`/modules/${id}`),
  lessons: (moduleId: string) => list<ModuleView['lessons'][number]>(`/modules/${moduleId}/lessons`),
  saveLesson: async (moduleId: string, body: unknown, id?: string) => (await (id ? apiClient.put(`/lessons/${id}`, body) : apiClient.post(`/modules/${moduleId}/lessons`, body))).data,
  deleteLesson: (id: string) => apiClient.delete(`/lessons/${id}`),

  materials: (courseId: string) => list<MaterialView>(`/courses/${courseId}/materials`),
  createMaterial: (lessonId: string, body: unknown) => create<MaterialView>(`/lessons/${lessonId}/materials`, body),
  assignments: (courseId: string) => list<AssignmentView>(`/courses/${courseId}/assignments`),
  createAssignment: (body: unknown) => create<AssignmentView>('/assignments', body),
  updateAssignment: async (id: string, body: unknown) => (await apiClient.put<AssignmentView>(`/assignments/${id}`, body)).data,
  closeAssignment: (id: string) => apiClient.delete(`/assignments/${id}`),
  submissions: (assignmentId: string) => list<SubmissionView>(`/assignments/${assignmentId}/submissions`),
  mySubmission: async (assignmentId: string) => (await apiClient.get<SubmissionView>(`/assignments/${assignmentId}/submissions/me`)).data,
  submitAssignment: (assignmentId: string, comments: string) => create<SubmissionView>(`/assignments/${assignmentId}/submissions`, { comments }),
  gradeSubmission: (id: string, body: { score: number; feedback?: string }) => apiClient.post(`/submissions/${id}/grade`, body),

  exams: (courseId: string) => list<ExamView>(`/courses/${courseId}/exams`),
  createExam: (body: unknown) => create<ExamView>('/exams', body),
  updateExam: async (id: string, body: unknown) => (await apiClient.put<ExamView>(`/exams/${id}`, body)).data,
  closeExam: (id: string) => apiClient.delete(`/exams/${id}`),
  createQuestion: (examId: string, body: unknown) => create(`/exams/${examId}/questions`, body),
  updateQuestion: async (id: string, body: unknown) => (await apiClient.put(`/questions/${id}`, body)).data,
  deleteQuestion: (id: string) => apiClient.delete(`/questions/${id}`),
  examQuestions: (examId: string) => list<ExamAttempt['questions'][number]>(`/exams/${examId}/questions`),
  examSolutions: (examId: string) => list<ExamSolution>(`/exams/${examId}/solutions`),
  startExam: async (examId: string) => (await apiClient.post<ExamAttempt>(`/exams/${examId}/attempts`)).data,
  activeExamAttempt: async (examId: string) => (await apiClient.get<ActiveExamAttempt>(`/exams/${examId}/attempts/active`)).data,
  myExamAttempts: (examId: string) => list<ExamAttempt>(`/exams/${examId}/attempts/me`),
  saveExamAnswer: async (attemptId: string, questionId: string, body: { text: string | null; optionIds: string[] }) => (await apiClient.put<{ saved: boolean; status: string; deadlineAt: string }>(`/attempts/${attemptId}/answers/${questionId}`, body)).data,
  examAttempts: async (examId: string, page = 0) => (await apiClient.get<PageResult<ExamAttemptReview>>(`/exams/${examId}/attempts`, { params: { page, size: 20, sort: 'createdAt,desc' } })).data,
  submitExam: async (attemptId: string, answers: unknown[]) => (await apiClient.post<ExamAttempt>(`/attempts/${attemptId}/submit`, { answers })).data,
  gradeAttempt: async (attemptId: string, scores: Record<string, number>, feedback: string) => (await apiClient.post<ExamAttempt>(`/attempts/${attemptId}/grade`, { scores, feedback })).data,
  getAttempt: async (id: string) => (await apiClient.get<ExamAttempt>(`/attempts/${id}`)).data,

  myGrades: () => list<GradeView>('/grades/me'),
  courseGrades: (courseId: string) => list<GradeView>(`/courses/${courseId}/grades`),
  studentGrades: (courseId: string, studentId: string) => list<GradeView>(`/courses/${courseId}/students/${studentId}/grades`),
  createGrade: (courseId: string, body: unknown) => create<GradeView>(`/courses/${courseId}/grades`, body),
  liveClasses: (courseId: string) => list<LiveClassView>(`/courses/${courseId}/live-classes`),
  createLiveClass: (body: unknown) => create<LiveClassView>('/live-classes', body),
  markAttendance: (liveClassId: string, body: { studentId: string; status: AttendanceView['status'] }) => create<AttendanceView>(`/live-classes/${liveClassId}/attendance`, body),
  myAttendance: () => list<AttendanceView>('/attendance/me'),
  studentAttendance: (courseId: string, studentId: string) => list<AttendanceView>(`/courses/${courseId}/students/${studentId}/attendance`),
  adminReport: async () => (await apiClient.get<ReportBundle>('/reports/admin')).data,
  adminReportStudents: async (page=0) => (await apiClient.get<PageResult<{id:string;name:string;email:string}>>('/reports/admin/students',{params:{page,size:100}})).data,
  adminStudentReport: async (id:string) => (await apiClient.get<StudentReport>(`/reports/admin/students/${id}`)).data,
  teacherReport: async () => (await apiClient.get<ReportBundle>('/reports/teacher')).data,
  teacherCourseStudents: async (courseId:string,page=0) => (await apiClient.get<PageResult<StudentReport['courses'][number]>>(`/reports/teacher/courses/${courseId}/students`,{params:{page,size:20}})).data,
  studentReport: async () => (await apiClient.get<StudentReport>('/reports/student')).data,
}

export interface ReportBundle {
  dashboard: { users:number; students:number; teachers:number; courses:number; activeEnrollments:number; assignments:number; exams:number; submissions:number; examAttempts:number }
  courses: { courseId:string; name:string; code:string; teachers:string[]; students:number; assignments:number; exams:number; averagePercent:number|null }[]
  assignments: { id:string; title:string; courseId:string; courseName:string; dueAt:string|null; status:string; submissions:number; pendingStudents:number; graded:number; late:number; averagePercent:number|null }[]
  exams: { id:string; title:string; courseId:string; courseName:string; closesAt:string|null; status:string; attemptedStudents:number; completedAttempts:number; pendingManual:number; averagePercent:number|null }[]
}
export interface StudentReport {
  studentName:string
  courses:{ studentId:string;studentName:string;studentEmail:string;courseId:string;courseName:string;courseCode:string;publishedTasks:number;submittedTasks:number;pendingTasks:number;publishedExams:number;completedExams:number;averagePercent:number|null;progressPercent:number }[]
  grades:{ id:string;title:string;sourceType:string;score:number;maxScore:number;percent:number|null;feedback:string|null;gradedAt:string;courseName:string }[]
}
