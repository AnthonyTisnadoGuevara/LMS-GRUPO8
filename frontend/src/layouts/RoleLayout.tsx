import { useState } from 'react'
import { BookOpenCheck, BookOpenText, CalendarDays, ClipboardCheck, ClipboardList, GraduationCap, LayoutDashboard, LogOut, Menu, NotebookTabs, UserRound, UsersRound, X } from 'lucide-react'
import { NavLink, Outlet, useNavigate } from 'react-router-dom'
import { toast } from 'sonner'
import { useAuth } from '../hooks/useAuth'
import type { UserRole } from '../types/auth'

const navigation: Record<UserRole, { label: string; path: string; icon: typeof LayoutDashboard }[]> = {
  ADMIN: [
    { label: 'Dashboard', path: '', icon: LayoutDashboard }, { label: 'Usuarios', path: '/users', icon: UsersRound },
    { label: 'Estudiantes', path: '/students', icon: GraduationCap }, { label: 'Cursos', path: '/courses', icon: BookOpenText }, { label: 'Matrículas', path: '/enrollments', icon: ClipboardCheck },
    { label: 'Docentes', path: '/teachers', icon: GraduationCap }, { label: 'Asignación docente', path: '/teacher-assignments', icon: NotebookTabs }, { label: 'Reportes', path: '/reports', icon: NotebookTabs }, { label: 'Mi perfil', path: '/profile', icon: UserRound },
  ],
  TEACHER: [
    { label: 'Dashboard', path: '', icon: LayoutDashboard }, { label: 'Mis cursos', path: '/courses', icon: BookOpenText },
    { label: 'Módulos y clases', path: '/modules', icon: NotebookTabs }, { label: 'Materiales', path: '/materials', icon: BookOpenCheck },
    { label: 'Tareas y entregas', path: '/assignments', icon: ClipboardList }, { label: 'Exámenes', path: '/exams', icon: ClipboardCheck },
    { label: 'Calificaciones', path: '/grades', icon: GraduationCap }, { label: 'Videoclases', path: '/live-classes', icon: CalendarDays },
    { label: 'Asistencia', path: '/attendance', icon: UsersRound }, { label: 'Reportes', path: '/reports', icon: NotebookTabs }, { label: 'Mi perfil', path: '/profile', icon: UserRound },
  ],
  STUDENT: [
    { label: 'Inicio', path: '', icon: LayoutDashboard }, { label: 'Mis cursos', path: '/courses', icon: BookOpenText },
    { label: 'Contenido de aprendizaje', path: '/content', icon: NotebookTabs }, { label: 'Materiales', path: '/materials', icon: BookOpenCheck }, { label: 'Mis tareas', path: '/assignments', icon: ClipboardList },
    { label: 'Exámenes', path: '/exams', icon: ClipboardCheck }, { label: 'Mis calificaciones', path: '/grades', icon: GraduationCap },
    { label: 'Videoclases', path: '/live-classes', icon: CalendarDays }, { label: 'Mi asistencia', path: '/attendance', icon: UsersRound }, { label: 'Mi progreso', path: '/progress', icon: NotebookTabs }, { label: 'Mi perfil', path: '/profile', icon: UserRound },
  ],
}

const roleNames: Record<UserRole, string> = { ADMIN: 'Administración', TEACHER: 'Docencia', STUDENT: 'Estudiante' }

export function RoleLayout({ role }: { role: UserRole }) {
  const { user, logout } = useAuth()
  const navigate = useNavigate()
  const [open, setOpen] = useState(false)

  const handleLogout = async () => {
    try { await logout() } catch { toast.error('No se pudo cerrar la sesión en el servidor.') }
    finally { navigate('/', { replace: true }); toast.success('Sesión cerrada') }
  }

  const base = `/${role.toLowerCase()}`
  return (
    <div className="min-h-screen bg-[#f7f8fc] text-slate-800">
      {open && <button aria-label="Cerrar menú" onClick={() => setOpen(false)} className="fixed inset-0 z-30 bg-slate-950/30 lg:hidden" />}
      <aside className={`fixed inset-y-0 left-0 z-40 flex w-[270px] flex-col border-r border-slate-200/80 bg-white px-4 py-5 transition-transform lg:translate-x-0 ${open ? 'translate-x-0' : '-translate-x-full'}`}>
        <div className="flex items-center justify-between px-2">
          <div className="flex items-center gap-3"><span className="grid h-10 w-10 place-items-center rounded-xl bg-[#5946c7] text-white"><BookOpenCheck size={20} /></span><span className="font-extrabold tracking-tight text-slate-900">LMS<span className="text-[#6654cf]">IAC</span></span></div>
          <button onClick={() => setOpen(false)} className="rounded-lg p-2 text-slate-400 hover:bg-slate-100 lg:hidden" aria-label="Cerrar menú"><X size={18} /></button>
        </div>
        <div className="mx-2 mb-3 mt-9 text-[11px] font-bold uppercase tracking-[0.14em] text-slate-400">{roleNames[role]}</div>
        <nav className="space-y-1">
          {navigation[role].map(({ label, path, icon: Icon }) => <NavLink key={label} to={base + path} end={!path} onClick={() => setOpen(false)} className={({ isActive }) => `flex items-center gap-3 rounded-xl px-3 py-2.5 text-sm font-medium transition ${isActive ? 'bg-violet-50 text-violet-700' : 'text-slate-500 hover:bg-slate-50 hover:text-slate-800'}`}><Icon size={18} />{label}</NavLink>)}
        </nav>
        <div className="mt-auto border-t border-slate-100 pt-4">
          <div className="flex items-center gap-3 rounded-xl bg-slate-50 p-3"><span className="grid h-9 w-9 place-items-center rounded-full bg-violet-100 text-xs font-bold text-violet-700">{user?.firstName.slice(0, 1)}{user?.lastName.slice(0, 1)}</span><div className="min-w-0"><p className="truncate text-sm font-semibold">{user?.firstName} {user?.lastName}</p><p className="truncate text-xs text-slate-500">{user?.email}</p></div></div>
          <button onClick={handleLogout} className="mt-3 flex w-full items-center gap-3 rounded-xl px-3 py-2.5 text-sm font-medium text-slate-500 transition hover:bg-rose-50 hover:text-rose-700"><LogOut size={18} />Cerrar sesión</button>
        </div>
      </aside>
      <div className="min-h-screen lg:pl-[270px]">
        <header className="sticky top-0 z-20 flex h-[70px] items-center justify-between border-b border-slate-200/80 bg-white/85 px-5 backdrop-blur-xl sm:px-8">
          <button onClick={() => setOpen(true)} className="rounded-lg p-2 text-slate-600 hover:bg-slate-100 lg:hidden" aria-label="Abrir menú"><Menu size={20} /></button>
          <div className="hidden text-sm text-slate-500 sm:block">LMSIAC <span className="mx-2 text-slate-300">/</span><span className="font-semibold text-slate-700">{roleNames[role]}</span></div>
          <div className="ml-auto flex items-center gap-3"><span className="hidden text-sm text-slate-500 sm:inline">Hola, {user?.firstName}</span><span className="grid h-9 w-9 place-items-center rounded-full bg-violet-100 text-xs font-bold text-violet-700">{user?.firstName.slice(0, 1)}{user?.lastName.slice(0, 1)}</span></div>
        </header>
        <main className="mx-auto max-w-7xl p-5 sm:p-8"><Outlet /></main>
      </div>
    </div>
  )
}
