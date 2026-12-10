import { useQuery } from '@tanstack/react-query'
import { isAxiosError } from 'axios'
import { ArrowRight, BookOpenText, ClipboardCheck, GraduationCap, UsersRound } from 'lucide-react'
import { Link } from 'react-router-dom'
import { lmsService } from '../services/api/lmsService'
import { useAuth } from '../hooks/useAuth'
import type { UserRole } from '../types/auth'

const titles: Record<UserRole, { title: string; subtitle: string }> = {
  ADMIN: { title: 'Panel de administración', subtitle: 'Gestiona la comunidad y el espacio académico.' },
  TEACHER: { title: 'Tu espacio docente', subtitle: 'Organiza tus cursos y acompaña el aprendizaje.' },
  STUDENT: { title: 'Tu espacio de aprendizaje', subtitle: 'Continúa explorando tus cursos y actividades.' },
}

export function DashboardPage({ role }: { role: UserRole }) {
  const { user } = useAuth()
  const courses = useQuery({ queryKey: ['courses'], queryFn: lmsService.courses })
  const users = useQuery({ queryKey: ['users'], queryFn: lmsService.users, enabled: role === 'ADMIN' })
  const enrollments = useQuery({ queryKey: ['my-enrollments'], queryFn: lmsService.myEnrollments, enabled: role === 'STUDENT' })
  const courseEnrollments = useQuery({
    queryKey: ['dashboard-enrollments', courses.data?.map((course) => course.id)],
    queryFn: async () => (await Promise.all((courses.data ?? []).map((course) => lmsService.enrollmentsForCourse(course.id)))).flat(),
    enabled: (role === 'ADMIN' || role === 'TEACHER') && Boolean(courses.data),
  })
  const courseIds = (courses.data ?? []).map((course) => course.id)
  const teacherSummary = useQuery({
    queryKey: ['teacher-dashboard', courseIds],
    enabled: role === 'TEACHER' && Boolean(courses.data),
    queryFn: async () => {
      const assignmentGroups = await Promise.all(courseIds.map((id) => lmsService.assignments(id)))
      const examGroups = await Promise.all(courseIds.map((id) => lmsService.exams(id)))
      const classGroups = await Promise.all(courseIds.map((id) => lmsService.liveClasses(id)))
      const assignmentRows = assignmentGroups.flat()
      const submissionGroups = await Promise.all(assignmentRows.map((assignment) => lmsService.submissions(assignment.id)))
      const upcoming = classGroups.flat().filter((live) => Date.parse(live.startsAt) >= Date.now() && live.status !== 'CANCELLED')
      return { assignments: assignmentRows.length, exams: examGroups.flat().length, upcoming, pending: submissionGroups.flat().filter((submission) => submission.status === 'SUBMITTED' || submission.status === 'LATE').length }
    },
  })
  const studentSummary = useQuery({
    queryKey: ['student-dashboard', courseIds],
    enabled: role === 'STUDENT' && Boolean(courses.data),
    queryFn: async () => {
      const [assignmentGroups, examGroups, classGroups] = await Promise.all([
        Promise.all(courseIds.map((id) => lmsService.assignments(id))),
        Promise.all(courseIds.map((id) => lmsService.exams(id))),
        Promise.all(courseIds.map((id) => lmsService.liveClasses(id))),
      ])
      const assignmentRows = assignmentGroups.flat()
      const mine = await Promise.all(assignmentRows.map((assignment) => lmsService.mySubmission(assignment.id).then(() => true).catch((error: unknown) => {
        if (isAxiosError(error) && error.response?.status === 404) return false
        throw error
      })))
      const now = Date.now()
      return {
        tasks: assignmentRows.filter((assignment) => assignment.status === 'PUBLISHED').length,
        pending: assignmentRows.filter((assignment, index) => assignment.status === 'PUBLISHED' && !mine[index]).length,
        exams: examGroups.flat().filter((exam) => exam.status === 'PUBLISHED' && (!exam.opensAt || Date.parse(exam.opensAt) <= now) && (!exam.closesAt || Date.parse(exam.closesAt) >= now)).length,
        upcoming: classGroups.flat().filter((live) => Date.parse(live.startsAt) >= now && live.status !== 'CANCELLED'),
      }
    },
  })
  const myGrades = useQuery({ queryKey: ['my-grades'], queryFn: lmsService.myGrades, enabled: role === 'STUDENT' })
  const courseList = courses.data ?? []
  const userList = users.data ?? []
  const enrolled = role === 'STUDENT' ? (enrollments.data ?? []).length : (courseEnrollments.data ?? []).length
  const stats = role === 'ADMIN'
    ? [
      { label: 'Usuarios', value: users.data?.length, icon: UsersRound },
      { label: 'Estudiantes', value: userList.filter((item) => item.role === 'STUDENT').length, icon: GraduationCap },
      { label: 'Docentes', value: userList.filter((item) => item.role === 'TEACHER').length, icon: BookOpenText },
      { label: 'Cursos', value: courses.data?.length, icon: ClipboardCheck },
      { label: 'Matrículas', value: courseEnrollments.data?.length, icon: UsersRound },
    ]
    : role === 'TEACHER'
      ? [
        { label: 'Cursos asignados', value: courses.data?.length, icon: BookOpenText },
        { label: 'Estudiantes matriculados', value: new Set((courseEnrollments.data ?? []).filter((row) => row.status === 'ACTIVE').map((row) => row.studentId)).size, icon: UsersRound },
        { label: 'Por calificar', value: teacherSummary.data?.pending, icon: ClipboardCheck },
        { label: 'Exámenes creados', value: teacherSummary.data?.exams, icon: GraduationCap },
        { label: 'Próximas videoclases', value: teacherSummary.data?.upcoming.length, icon: UsersRound },
      ]
      : [
        { label: 'Cursos matriculados', value: enrolled, icon: BookOpenText },
        { label: 'Exámenes disponibles', value: studentSummary.data?.exams, icon: ClipboardCheck },
        { label: 'Pendientes de entregar', value: studentSummary.data?.pending, icon: GraduationCap },
        { label: 'Próximas videoclases', value: studentSummary.data?.upcoming.length, icon: UsersRound },
        { label: 'Calificaciones registradas', value: myGrades.data?.length, icon: UsersRound },
      ]

  const loading = courses.isLoading || (role === 'ADMIN' && users.isLoading) || (role !== 'STUDENT' && courseEnrollments.isLoading) || (role === 'TEACHER' && teacherSummary.isLoading) || (role === 'STUDENT' && (studentSummary.isLoading || myGrades.isLoading))
  const error = courses.isError || (role === 'ADMIN' && users.isError) || (role !== 'STUDENT' && courseEnrollments.isError) || (role === 'TEACHER' && teacherSummary.isError) || (role === 'STUDENT' && (studentSummary.isError || myGrades.isError))
  return (
    <div>
      <div className="flex flex-wrap items-end justify-between gap-4">
        <div><p className="text-sm font-medium text-violet-700">Bienvenido, {user?.firstName}</p><h1 className="mt-1 text-3xl font-semibold tracking-tight text-slate-950">{titles[role].title}</h1><p className="mt-2 text-sm text-slate-500">{titles[role].subtitle}</p></div>
        <Link to={`/${role.toLowerCase()}/courses`} className="inline-flex items-center gap-2 rounded-xl bg-[#5946c7] px-4 py-2.5 text-sm font-semibold text-white shadow-sm transition hover:bg-[#4937b2]">Ir a mis cursos <ArrowRight size={16} /></Link>
      </div>
      {error && <div className="mt-6 rounded-xl border border-rose-200 bg-rose-50 p-4 text-sm text-rose-700">No se pudieron cargar algunos datos. Intenta actualizar la página.</div>}
      <section className="mt-8 grid gap-4 sm:grid-cols-2 xl:grid-cols-4">
        {stats.map(({ label, value, icon: Icon }) => <article key={label} className="rounded-2xl border border-slate-200/70 bg-white p-5 shadow-sm"><div className="flex items-center justify-between"><span className="text-sm font-medium text-slate-500">{label}</span><span className="grid h-10 w-10 place-items-center rounded-xl bg-violet-50 text-violet-700"><Icon size={19} /></span></div><p className="mt-5 text-3xl font-semibold tracking-tight text-slate-900">{loading ? '…' : value ?? '—'}</p>{value === undefined && <p className="mt-1 text-xs text-slate-400">Disponible en una próxima integración</p>}</article>)}
      </section>
      <section className="mt-8 rounded-2xl border border-slate-200/70 bg-white p-5 shadow-sm sm:p-6">
        <div className="flex items-center justify-between"><div><h2 className="font-semibold text-slate-900">{role === 'STUDENT' ? 'Mis cursos' : 'Cursos disponibles para tu rol'}</h2><p className="mt-1 text-sm text-slate-500">Datos cargados desde la API del LMS.</p></div><BookOpenText className="text-violet-600" size={20} /></div>
        {courses.isLoading ? <div className="mt-5 h-14 animate-pulse rounded-xl bg-slate-100" /> : courseList.length === 0 ? <p className="mt-5 rounded-xl bg-slate-50 p-5 text-sm text-slate-500">Todavía no hay cursos para mostrar.</p> : <div className="mt-5 grid gap-3 md:grid-cols-2 xl:grid-cols-3">{courseList.slice(0, 6).map((course) => <div key={course.id} className="rounded-xl border border-slate-100 p-4"><div className="flex items-start justify-between gap-4"><div><p className="font-semibold text-slate-800">{course.name}</p><p className="mt-1 text-xs text-slate-500">{course.code} · {course.status}</p></div><span className="rounded-lg bg-violet-50 px-2 py-1 text-xs font-medium text-violet-700">{course.teachers.length} docentes</span></div><p className="mt-3 line-clamp-2 text-sm text-slate-500">{course.description || 'Sin descripción registrada.'}</p></div>)}</div>}
      </section>
      {role === 'ADMIN' && users.data && <section className="mt-6 rounded-2xl border border-slate-200/70 bg-white p-5 shadow-sm sm:p-6"><h2 className="font-semibold text-slate-900">Usuarios por rol</h2><div className="mt-5 space-y-4">{(['ADMIN','TEACHER','STUDENT'] as const).map((item) => { const count = userList.filter((userRow) => userRow.role === item).length; const percent = userList.length ? (count / userList.length) * 100 : 0; return <div key={item}><div className="mb-2 flex justify-between text-sm"><span className="text-slate-600">{item}</span><span className="font-semibold text-slate-800">{count}</span></div><div className="h-2 overflow-hidden rounded-full bg-slate-100"><div className="h-full rounded-full bg-violet-500" style={{ width: `${percent}%` }} /></div></div> })}</div></section>}
      {(role === 'ADMIN' || role === 'TEACHER') && courseEnrollments.data && <section className="mt-6 rounded-2xl border border-slate-200/70 bg-white p-5 shadow-sm sm:p-6"><h2 className="font-semibold text-slate-900">Matrículas activas por curso</h2>{courseList.length === 0 ? <p className="mt-4 text-sm text-slate-500">No hay cursos que mostrar.</p> : <div className="mt-5 space-y-4">{courseList.slice(0, 8).map((course) => { const count = courseEnrollments.data?.filter((row) => row.courseId === course.id && row.status === 'ACTIVE').length ?? 0; const maximum = Math.max(1, ...courseList.map((item) => courseEnrollments.data?.filter((row) => row.courseId === item.id && row.status === 'ACTIVE').length ?? 0)); return <div key={course.id}><div className="mb-2 flex justify-between gap-4 text-sm"><span className="truncate text-slate-600">{course.name}</span><span className="font-semibold text-slate-800">{count}</span></div><div className="h-2 overflow-hidden rounded-full bg-slate-100"><div className="h-full rounded-full bg-sky-400" style={{ width: `${(count / maximum) * 100}%` }} /></div></div>})}</div>}</section>}
      {role === 'STUDENT' && <section className="mt-6 grid gap-5 lg:grid-cols-2"><div className="rounded-2xl border border-slate-200/70 bg-white p-5 shadow-sm sm:p-6"><h2 className="font-semibold text-slate-900">Próximas videoclases</h2>{!studentSummary.data?.upcoming.length ? <p className="mt-4 text-sm text-slate-500">No hay sesiones próximas disponibles.</p> : <div className="mt-4 space-y-3">{studentSummary.data.upcoming.slice(0, 4).map((live) => <div key={live.id} className="rounded-xl bg-slate-50 p-3"><p className="font-medium text-slate-800">{live.title}</p><p className="mt-1 text-xs text-slate-500">{new Date(live.startsAt).toLocaleString('es-PE')}</p></div>)}</div>}</div><div className="rounded-2xl border border-slate-200/70 bg-white p-5 shadow-sm sm:p-6"><h2 className="font-semibold text-slate-900">Calificaciones recientes</h2>{!myGrades.data?.length ? <p className="mt-4 text-sm text-slate-500">Todavía no hay calificaciones registradas.</p> : <div className="mt-4 space-y-3">{myGrades.data.slice(0, 4).map((grade) => <div key={grade.id} className="flex items-center justify-between rounded-xl bg-slate-50 p-3"><span className="truncate pr-3 text-sm font-medium text-slate-700">{grade.title}</span><span className="shrink-0 text-sm font-semibold text-violet-700">{grade.score} / {grade.maxScore}</span></div>)}</div>}</div></section>}
    </div>
  )
}
