import { useMemo, useState, type FormEvent } from 'react'
import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query'
import { toast } from 'sonner'
import { Field, FormField, PageHeading, Panel, PrimaryButton, QuietButton, Select, Table, TextArea, StatusBadge, EmptyState } from '../components/ui'
import { lmsService } from '../services/api/lmsService'
import type { CourseView, UserView } from '../types/lms'
import type { UserRole } from '../types/auth'

export function UsersPage({ teachersOnly = false, studentsOnly = false }: { teachersOnly?: boolean; studentsOnly?: boolean }) {
  const [search, setSearch] = useState('')
  const [roleFilter, setRoleFilter] = useState(teachersOnly ? 'TEACHER' : studentsOnly ? 'STUDENT' : 'ALL')
  const [stateFilter, setStateFilter] = useState('ALL')
  const qc = useQueryClient()
  const users = useQuery({ queryKey: ['users'], queryFn: lmsService.users })
  const refresh = () => void qc.invalidateQueries({ queryKey: ['users'] })
  const createMutation = useMutation({ mutationFn: lmsService.createUser, onSuccess: () => { refresh(); toast.success('Usuario creado') }, onError: () => toast.error('No se pudo crear el usuario') })
  const roleMutation = useMutation({ mutationFn: ({ id, role }: { id: string; role: UserRole }) => lmsService.setUserRole(id, role), onSuccess: () => { refresh(); toast.success('Rol actualizado') }, onError: () => toast.error('No se pudo cambiar el rol') })
  const activeMutation = useMutation({ mutationFn: ({ id, active }: { id: string; active: boolean }) => lmsService.setUserActive(id, active), onSuccess: () => { refresh(); toast.success('Estado actualizado') }, onError: () => toast.error('No se pudo actualizar el estado') })
  const rows = useMemo(() => (users.data ?? []).filter((user) => (!teachersOnly || user.role === 'TEACHER') && (!studentsOnly || user.role === 'STUDENT') && (roleFilter === 'ALL' || user.role === roleFilter) && (stateFilter === 'ALL' || String(user.active) === stateFilter) && `${user.firstName} ${user.lastName} ${user.email}`.toLowerCase().includes(search.toLowerCase())), [users.data, search, roleFilter, stateFilter, teachersOnly, studentsOnly])

  const onCreate = (event: FormEvent<HTMLFormElement>) => {
    event.preventDefault(); const data = new FormData(event.currentTarget)
    createMutation.mutate({ email: String(data.get('email')), password: String(data.get('password')), firstName: String(data.get('firstName')), lastName: String(data.get('lastName')), role: String(data.get('role')) as UserRole })
    event.currentTarget.reset()
  }

  return <>
    <PageHeading title={teachersOnly ? 'Docentes' : studentsOnly ? 'Estudiantes' : 'Usuarios'} description={teachersOnly ? 'Consulta y administra las cuentas con rol docente.' : studentsOnly ? 'Consulta y administra las cuentas con rol estudiante.' : 'Crea cuentas y gestiona roles y estados de acceso.'} />
    {!teachersOnly && !studentsOnly && <Panel title="Crear usuario" className="mb-6"><form onSubmit={onCreate} className="grid gap-4 sm:grid-cols-2 xl:grid-cols-5">
      <FormField label="Nombres"><Field name="firstName" required maxLength={100} /></FormField><FormField label="Apellidos"><Field name="lastName" required maxLength={100} /></FormField><FormField label="Correo"><Field name="email" type="email" required maxLength={320} /></FormField><FormField label="Contraseña temporal (mínimo 12 caracteres)"><Field name="password" type="password" required minLength={12} maxLength={100} /></FormField><FormField label="Rol"><Select name="role" defaultValue="STUDENT"><option value="ADMIN">Administrador</option><option value="TEACHER">Docente</option><option value="STUDENT">Estudiante</option></Select></FormField>
      <div className="sm:col-span-2 xl:col-span-5"><PrimaryButton type="submit" disabled={createMutation.isPending}>{createMutation.isPending ? 'Guardando…' : 'Crear cuenta'}</PrimaryButton></div>
    </form></Panel>}
    <Panel title="Directorio">
      <div className="mb-4 flex flex-col gap-3 sm:flex-row"><Field placeholder="Buscar por nombre o correo" value={search} onChange={(e) => setSearch(e.target.value)} /><Select value={roleFilter} onChange={(e) => setRoleFilter(e.target.value)}><option value="ALL">Todos los roles</option><option value="ADMIN">Admin</option><option value="TEACHER">Docente</option><option value="STUDENT">Estudiante</option></Select><Select value={stateFilter} onChange={(e) => setStateFilter(e.target.value)}><option value="ALL">Todos los estados</option><option value="true">Activos</option><option value="false">Inactivos</option></Select></div>
      {users.isLoading ? <p className="py-6 text-sm text-slate-500">Cargando usuarios…</p> : rows.length === 0 ? <EmptyState>No hay usuarios que coincidan con la búsqueda.</EmptyState> : <Table><thead className="bg-slate-50 text-xs uppercase tracking-wide text-slate-500"><tr>{['Nombre','Correo','Rol','Estado','Acciones'].map((x) => <th key={x} className="px-4 py-3">{x}</th>)}</tr></thead><tbody>{rows.map((user: UserView) => <tr key={user.id} className="border-t border-slate-100"><td className="px-4 py-3 font-medium">{user.firstName} {user.lastName}</td><td className="px-4 py-3 text-slate-500">{user.email}</td><td className="px-4 py-3"><Select aria-label={`Rol de ${user.email}`} value={user.role} onChange={(e) => roleMutation.mutate({ id: user.id, role: e.target.value as UserRole })}><option value="ADMIN">ADMIN</option><option value="TEACHER">TEACHER</option><option value="STUDENT">STUDENT</option></Select></td><td className="px-4 py-3"><StatusBadge>{user.active ? 'Activo' : 'Inactivo'}</StatusBadge></td><td className="px-4 py-3"><QuietButton onClick={() => activeMutation.mutate({ id: user.id, active: !user.active })}>{user.active ? 'Desactivar' : 'Activar'}</QuietButton></td></tr>)}</tbody></Table>}
    </Panel>
  </>
}

export function CoursesPage({ role }: { role: UserRole }) {
  const admin = role === 'ADMIN'
  const qc = useQueryClient()
  const courses = useQuery({ queryKey: ['courses'], queryFn: lmsService.courses })
  const [editing, setEditing] = useState<CourseView | null>(null)
  const saveMutation = useMutation({ mutationFn: (body: unknown) => lmsService.saveCourse(body, editing?.id), onSuccess: () => { void qc.invalidateQueries({ queryKey: ['courses'] }); setEditing(null); toast.success(editing ? 'Curso actualizado' : 'Curso creado') }, onError: () => toast.error('No se pudo guardar el curso') })
  const archiveMutation = useMutation({ mutationFn: lmsService.deactivateCourse, onSuccess: () => { void qc.invalidateQueries({ queryKey: ['courses'] }); toast.success('Curso archivado') }, onError: () => toast.error('No se pudo archivar el curso') })
  const onSubmit = (event: FormEvent<HTMLFormElement>) => {
    event.preventDefault(); const d = new FormData(event.currentTarget)
    const date = (key: string) => d.get(key) ? new Date(String(d.get(key))).toISOString() : null
    saveMutation.mutate({ name: d.get('name'), code: d.get('code'), description: d.get('description') || null, imageUrl: d.get('imageUrl') || null, startsAt: date('startsAt'), endsAt: date('endsAt'), status: String(d.get('status') || 'DRAFT') })
  }
  return <>
    <PageHeading title={admin ? 'Gestión de cursos' : 'Mis cursos'} description={admin ? 'Crea, actualiza y archiva cursos.' : 'Cursos que la API muestra para tu cuenta.'} />
    {admin && <Panel title={editing ? `Editar: ${editing.name}` : 'Crear curso'} className="mb-6"><form key={editing?.id ?? 'new-course'} onSubmit={onSubmit} className="grid gap-4 sm:grid-cols-2 xl:grid-cols-3">
      <FormField label="Nombre"><Field name="name" required maxLength={200} defaultValue={editing?.name ?? ''} /></FormField><FormField label="Código"><Field name="code" required maxLength={40} defaultValue={editing?.code ?? ''} /></FormField><FormField label="Estado"><Select name="status" defaultValue={editing?.status ?? 'DRAFT'}><option>DRAFT</option><option>ACTIVE</option><option>ARCHIVED</option></Select></FormField>
      <FormField label="Fecha de inicio"><Field name="startsAt" type="datetime-local" defaultValue={editing?.startsAt?.slice(0, 16) ?? ''} /></FormField><FormField label="Fecha de fin"><Field name="endsAt" type="datetime-local" defaultValue={editing?.endsAt?.slice(0, 16) ?? ''} /></FormField><FormField label="URL de imagen"><Field name="imageUrl" type="url" defaultValue={editing?.imageUrl ?? ''} /></FormField><FormField label="Descripción"><TextArea name="description" maxLength={10000} defaultValue={editing?.description ?? ''} /></FormField>
      <div className="flex items-end gap-2"><PrimaryButton type="submit" disabled={saveMutation.isPending}>{editing ? 'Guardar cambios' : 'Crear curso'}</PrimaryButton>{editing && <QuietButton type="button" onClick={() => setEditing(null)}>Cancelar</QuietButton>}</div>
    </form></Panel>}
    <Panel title="Listado de cursos">{courses.isLoading ? <p className="py-6 text-sm text-slate-500">Cargando cursos…</p> : !courses.data?.length ? <EmptyState>No hay cursos disponibles para mostrar.</EmptyState> : <Table><thead className="bg-slate-50 text-xs uppercase tracking-wide text-slate-500"><tr>{['Curso','Código','Estado','Docentes',''].map((x) => <th key={x} className="px-4 py-3">{x}</th>)}</tr></thead><tbody>{courses.data.map((course) => <tr key={course.id} className="border-t border-slate-100"><td className="px-4 py-3"><p className="font-semibold">{course.name}</p><p className="mt-1 max-w-sm truncate text-xs text-slate-500">{course.description}</p></td><td className="px-4 py-3 text-slate-500">{course.code}</td><td className="px-4 py-3"><StatusBadge>{course.status}</StatusBadge></td><td className="px-4 py-3 text-slate-500">{course.teachers.map((t) => `${t.firstName} ${t.lastName}`).join(', ') || 'Sin asignar'}</td><td className="px-4 py-3">{admin && <div className="flex gap-2"><QuietButton onClick={() => setEditing(course)}>Editar</QuietButton>{course.status !== 'ARCHIVED' && <QuietButton onClick={() => { if (confirm(`¿Archivar ${course.name}?`)) archiveMutation.mutate(course.id) }}>Archivar</QuietButton>}</div>}</td></tr>)}</tbody></Table>}</Panel>
  </>
}

export function EnrollmentPage() {
  const qc = useQueryClient()
  const courses = useQuery({ queryKey: ['courses'], queryFn: lmsService.courses })
  const users = useQuery({ queryKey: ['users'], queryFn: lmsService.users })
  const [courseId, setCourseId] = useState('')
  const selectedCourseId = courseId || courses.data?.[0]?.id || ''
  const rows = useQuery({ queryKey: ['enrollments', selectedCourseId], queryFn: () => lmsService.enrollmentsForCourse(selectedCourseId), enabled: Boolean(selectedCourseId) })
  const enroll = useMutation({ mutationFn: (studentId: string) => lmsService.enroll(selectedCourseId, studentId), onSuccess: () => { void qc.invalidateQueries({ queryKey: ['enrollments', selectedCourseId] }); toast.success('Estudiante matriculado') }, onError: () => toast.error('No se pudo matricular. Puede que ya exista una matrícula activa.') })
  const withdraw = useMutation({ mutationFn: (studentId: string) => lmsService.withdraw(selectedCourseId, studentId), onSuccess: () => { void qc.invalidateQueries({ queryKey: ['enrollments', selectedCourseId] }); toast.success('Matrícula retirada') }, onError: () => toast.error('No se pudo retirar la matrícula') })
  const students = (users.data ?? []).filter((user) => user.role === 'STUDENT' && user.active && !(rows.data ?? []).some((row) => row.studentId === user.id && row.status === 'ACTIVE'))
  return <>
    <PageHeading title="Matrículas" description="Consulta las matrículas de un curso y registra estudiantes." />
    <Panel title="Selecciona curso" className="mb-6"><Select value={selectedCourseId} onChange={(e) => setCourseId(e.target.value)}><option value="">Selecciona…</option>{(courses.data ?? []).map((course) => <option key={course.id} value={course.id}>{course.name} · {course.code}</option>)}</Select></Panel>
    <Panel title="Matricular estudiante" className="mb-6"><form onSubmit={(e) => { e.preventDefault(); const data = new FormData(e.currentTarget); enroll.mutate(String(data.get('studentId'))) }} className="flex flex-col gap-3 sm:flex-row"><Select name="studentId" required defaultValue=""><option value="" disabled>Selecciona un estudiante</option>{students.map((student) => <option key={student.id} value={student.id}>{student.firstName} {student.lastName} · {student.email}</option>)}</Select><PrimaryButton disabled={!selectedCourseId || enroll.isPending}>Matricular</PrimaryButton></form></Panel>
    <Panel title="Estudiantes matriculados">{rows.isLoading ? <p className="py-5 text-sm text-slate-500">Cargando matrículas…</p> : !rows.data?.length ? <EmptyState>Este curso todavía no tiene matrículas.</EmptyState> : <Table><thead className="bg-slate-50 text-xs uppercase text-slate-500"><tr>{['Estudiante','Correo','Estado','Fecha',''].map((x) => <th key={x} className="px-4 py-3">{x}</th>)}</tr></thead><tbody>{rows.data.map((row) => <tr key={row.id} className="border-t border-slate-100"><td className="px-4 py-3 font-medium">{row.studentName}</td><td className="px-4 py-3 text-slate-500">{row.studentEmail}</td><td className="px-4 py-3"><StatusBadge>{row.status}</StatusBadge></td><td className="px-4 py-3 text-slate-500">{new Date(row.enrolledAt).toLocaleDateString('es-PE')}</td><td className="px-4 py-3">{row.status === 'ACTIVE' && <QuietButton onClick={() => { if (confirm(`¿Retirar a ${row.studentName} del curso?`)) withdraw.mutate(row.studentId) }}>Retirar</QuietButton>}</td></tr>)}</tbody></Table>}</Panel>
  </>
}

export function TeacherAssignmentsPage() {
  const qc = useQueryClient()
  const courses = useQuery({ queryKey: ['courses'], queryFn: lmsService.courses })
  const users = useQuery({ queryKey: ['users'], queryFn: lmsService.users })
  const [courseId, setCourseId] = useState('')
  const selectedId = courseId || courses.data?.[0]?.id || ''
  const course = (courses.data ?? []).find((item) => item.id === selectedId)
  const [teacherId, setTeacherId] = useState('')
  const assign = useMutation({ mutationFn: () => lmsService.assignTeacher(selectedId, teacherId), onSuccess: () => { void qc.invalidateQueries({ queryKey: ['courses'] }); toast.success('Docente asignado') }, onError: () => toast.error('No se pudo asignar el docente') })
  const unassign = useMutation({ mutationFn: (id: string) => lmsService.unassignTeacher(selectedId, id), onSuccess: () => { void qc.invalidateQueries({ queryKey: ['courses'] }); toast.success('Asignación retirada') }, onError: () => toast.error('No se pudo retirar la asignación') })
  const available = (users.data ?? []).filter((u) => u.role === 'TEACHER' && u.active && !course?.teachers.some((t) => t.id === u.id))
  return <>
    <PageHeading title="Asignación de docentes" description="Asigna uno o varios docentes a cada curso." />
    <Panel title="Curso" className="mb-6"><Select value={selectedId} onChange={(e) => setCourseId(e.target.value)}><option value="">Selecciona curso</option>{(courses.data ?? []).map((c) => <option key={c.id} value={c.id}>{c.name}</option>)}</Select></Panel>
    <Panel title="Agregar docente" className="mb-6"><div className="flex flex-col gap-3 sm:flex-row"><Select value={teacherId} onChange={(e) => setTeacherId(e.target.value)}><option value="">Selecciona un docente activo</option>{available.map((t) => <option key={t.id} value={t.id}>{t.firstName} {t.lastName} · {t.email}</option>)}</Select><PrimaryButton disabled={!selectedId || !teacherId || assign.isPending} onClick={() => assign.mutate()}>Asignar</PrimaryButton></div></Panel>
    <Panel title="Docentes asignados">{!course?.teachers.length ? <EmptyState>No hay docentes asignados a este curso.</EmptyState> : <div className="space-y-3">{course.teachers.map((teacher) => <div key={teacher.id} className="flex items-center justify-between rounded-xl border border-slate-100 p-4"><div><p className="font-semibold">{teacher.firstName} {teacher.lastName}</p><p className="text-sm text-slate-500">{teacher.email}</p></div><QuietButton onClick={() => { if (confirm('¿Retirar esta asignación docente?')) unassign.mutate(teacher.id) }}>Retirar</QuietButton></div>)}</div>}</Panel>
  </>
}
