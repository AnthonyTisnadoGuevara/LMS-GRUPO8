import { lazy, Suspense } from 'react'
import { Navigate, Route, Routes } from 'react-router-dom'
import { RoleLayout } from '../layouts/RoleLayout'
import { RequireAuth, RequireRole } from './RequireAuth'
import { PageHeading, Panel } from '../components/ui'

const DashboardPage = lazy(() => import('../pages/DashboardPage').then((module) => ({ default: module.DashboardPage })))
const AcademicPage = lazy(() => import('../pages/AcademicPages').then((module) => ({ default: module.AcademicPage })))
const UsersPage = lazy(() => import('../pages/AdminPages').then((module) => ({ default: module.UsersPage })))
const CoursesPage = lazy(() => import('../pages/AdminPages').then((module) => ({ default: module.CoursesPage })))
const EnrollmentPage = lazy(() => import('../pages/AdminPages').then((module) => ({ default: module.EnrollmentPage })))
const TeacherAssignmentsPage = lazy(() => import('../pages/AdminPages').then((module) => ({ default: module.TeacherAssignmentsPage })))
const LoginPage = lazy(() => import('../pages/LoginPage').then((module) => ({ default: module.LoginPage })))
const WelcomePage = lazy(() => import('../pages/WelcomePage').then((module) => ({ default: module.WelcomePage })))
const ReportsPage = lazy(() => import('../pages/ReportsPage').then((module) => ({ default: module.ReportsPage })))

function LoadingRoute() { return <div className="grid min-h-[50vh] place-items-center text-sm font-medium text-slate-500">Cargando espacio…</div> }

function PendingPage({ title }: { title: string }) {
  return <><PageHeading title={title} description="Esta sección no tiene una operación equivalente disponible en la API actual." /><Panel title="Integración pendiente"><p className="text-sm leading-6 text-slate-500">El backend todavía no expone los datos o acciones necesarios para esta pantalla. La interfaz no simula resultados ni operaciones.</p></Panel></>
}

export function AppRouter() {
  return (
    <Suspense fallback={<LoadingRoute />}><Routes>
      <Route path="/" element={<WelcomePage />} />
      <Route path="/login" element={<LoginPage />} />
      <Route element={<RequireAuth />}>
        <Route element={<RequireRole allowed={['ADMIN']} />}>
          <Route path="/admin" element={<RoleLayout role="ADMIN" />}>
            <Route index element={<DashboardPage role="ADMIN" />} />
            <Route path="users" element={<UsersPage />} />
            <Route path="students" element={<UsersPage studentsOnly />} />
            <Route path="teachers" element={<UsersPage teachersOnly />} />
            <Route path="courses" element={<CoursesPage role="ADMIN" />} />
            <Route path="enrollments" element={<EnrollmentPage />} />
            <Route path="teacher-assignments" element={<TeacherAssignmentsPage />} />
            <Route path="reports" element={<ReportsPage role="ADMIN" />} />
            <Route path="profile" element={<PendingPage title="Mi perfil" />} />
          </Route>
        </Route>
        <Route element={<RequireRole allowed={['TEACHER']} />}>
          <Route path="/teacher" element={<RoleLayout role="TEACHER" />}>
            <Route index element={<DashboardPage role="TEACHER" />} />
            <Route path="courses" element={<CoursesPage role="TEACHER" />} />
            <Route path="modules" element={<AcademicPage role="TEACHER" section="modules" />} />
            <Route path="materials" element={<AcademicPage role="TEACHER" section="materials" />} />
            <Route path="assignments" element={<AcademicPage role="TEACHER" section="assignments" />} />
            <Route path="exams" element={<AcademicPage role="TEACHER" section="exams" />} />
            <Route path="grades" element={<AcademicPage role="TEACHER" section="grades" />} />
            <Route path="live-classes" element={<AcademicPage role="TEACHER" section="live-classes" />} />
            <Route path="attendance" element={<AcademicPage role="TEACHER" section="attendance" />} />
            <Route path="reports" element={<ReportsPage role="TEACHER" />} />
            <Route path="profile" element={<PendingPage title="Mi perfil" />} />
          </Route>
        </Route>
        <Route element={<RequireRole allowed={['STUDENT']} />}>
          <Route path="/student" element={<RoleLayout role="STUDENT" />}>
            <Route index element={<DashboardPage role="STUDENT" />} />
            <Route path="courses" element={<CoursesPage role="STUDENT" />} />
            <Route path="content" element={<AcademicPage role="STUDENT" section="content" />} />
            <Route path="materials" element={<AcademicPage role="STUDENT" section="materials" />} />
            <Route path="assignments" element={<AcademicPage role="STUDENT" section="assignments" />} />
            <Route path="exams" element={<AcademicPage role="STUDENT" section="exams" />} />
            <Route path="grades" element={<AcademicPage role="STUDENT" section="grades" />} />
            <Route path="live-classes" element={<AcademicPage role="STUDENT" section="live-classes" />} />
            <Route path="attendance" element={<AcademicPage role="STUDENT" section="attendance" />} />
            <Route path="progress" element={<ReportsPage role="STUDENT" />} />
            <Route path="profile" element={<PendingPage title="Mi perfil" />} />
          </Route>
        </Route>
      </Route>
      <Route path="*" element={<Navigate to="/" replace />} />
    </Routes></Suspense>
  )
}
