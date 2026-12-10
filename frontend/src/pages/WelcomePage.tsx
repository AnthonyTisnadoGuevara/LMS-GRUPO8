import { ArrowDownRight, ArrowUpRight, BookOpenCheck, BookOpenText, GraduationCap, ShieldCheck, UsersRound } from 'lucide-react'
import { RoleCard } from '../components/RoleCard'
import { Link } from 'react-router-dom'

const roles = [
  { name: 'Administración', description: 'Organiza los cursos y acompaña a la comunidad.', icon: ShieldCheck, tone: 'bg-violet-100 text-violet-700' },
  { name: 'Docencia', description: 'Comparte contenidos y sigue el progreso del aula.', icon: BookOpenText, tone: 'bg-sky-100 text-sky-700' },
  { name: 'Estudiantes', description: 'Encuentra tus clases y avanza a tu ritmo.', icon: GraduationCap, tone: 'bg-amber-100 text-amber-700' },
]

const apiDocsUrl = import.meta.env.VITE_API_DOCS_URL || (import.meta.env.DEV ? 'http://localhost:8080/swagger-ui/index.html' : '')

export function WelcomePage() {
  return (
    <main className="min-h-screen overflow-hidden bg-[#f7f8fc]">
      <div className="pointer-events-none absolute -right-40 -top-48 h-[34rem] w-[34rem] rounded-full bg-violet-200/35 blur-3xl" />
      <div className="pointer-events-none absolute -bottom-64 -left-44 h-[36rem] w-[36rem] rounded-full bg-sky-100/70 blur-3xl" />

      <header className="relative mx-auto flex max-w-7xl items-center justify-between px-6 py-6 lg:px-10">
        <a href="/" className="flex items-center gap-3" aria-label="LMSIAC inicio">
          <span className="grid h-11 w-11 place-items-center rounded-2xl bg-[#5946c7] text-white shadow-lg shadow-violet-300/50"><BookOpenCheck size={22} /></span>
          <span className="text-lg font-extrabold tracking-tight text-slate-900">LMS<span className="text-[#6654cf]">IAC</span></span>
        </a>
        <div className="flex items-center gap-3"><div className="hidden items-center gap-2 rounded-full border border-slate-200/80 bg-white/70 px-4 py-2 text-sm font-medium text-slate-600 shadow-sm sm:flex"><span className="h-2 w-2 rounded-full bg-emerald-500" />Plataforma académica</div><Link to="/login" className="rounded-xl bg-[#5946c7] px-4 py-2.5 text-sm font-semibold text-white shadow-sm transition hover:bg-[#4937b2]">Iniciar sesión</Link></div>
      </header>

      <section className="relative mx-auto grid max-w-7xl items-center gap-16 px-6 pb-20 pt-12 lg:grid-cols-[1.05fr_0.95fr] lg:px-10 lg:pb-28 lg:pt-16">
        <div className="max-w-2xl">
          <div className="mb-7 inline-flex items-center gap-2 rounded-full border border-violet-200 bg-white/80 px-3.5 py-2 text-xs font-bold uppercase tracking-[0.12em] text-violet-700 shadow-sm">
            <span className="h-1.5 w-1.5 rounded-full bg-violet-500" />
            Aprender con propósito
          </div>
          <h1 className="max-w-xl text-5xl font-semibold leading-[1.06] tracking-[-0.055em] text-slate-950 sm:text-6xl lg:text-[4.35rem]">
            Cada idea abre
            <span className="mt-2 block bg-gradient-to-r from-[#5c49c9] to-[#8c72e8] bg-clip-text text-transparent">un nuevo camino.</span>
          </h1>
          <p className="mt-7 max-w-lg text-lg leading-8 text-slate-600">
            Un espacio para enseñar, descubrir y crecer en comunidad. Bienvenido a tu próximo capítulo de aprendizaje.
          </p>
          <div className="mt-9 flex flex-wrap items-center gap-4">
            {apiDocsUrl && <a href={apiDocsUrl} target="_blank" rel="noreferrer" className="group inline-flex items-center gap-3 rounded-xl bg-[#5946c7] px-5 py-3.5 text-sm font-semibold text-white shadow-lg shadow-violet-300/50 transition hover:-translate-y-0.5 hover:bg-[#4937b2]">
              Explorar la API <ArrowUpRight size={17} className="transition group-hover:translate-x-0.5 group-hover:-translate-y-0.5" />
            </a>}
            <span className="text-sm font-medium text-slate-500">Una experiencia hecha para aprender</span>
          </div>
          <div className="mt-12 flex items-center gap-3 border-t border-slate-200/80 pt-6 text-sm text-slate-500">
            <UsersRound size={17} className="text-violet-600" />
            <span>Un mismo lugar, distintas formas de crecer.</span>
          </div>
        </div>

        <div className="relative mx-auto w-full max-w-[510px]">
          <div className="absolute -left-8 top-16 h-24 w-24 rounded-[2rem] border border-white/80 bg-white/45 rotate-12" />
          <div className="absolute -right-3 bottom-16 h-16 w-16 rounded-2xl bg-[#f2cd7b]/70 -rotate-12" />
          <div className="relative rounded-[2rem] border border-white/90 bg-white/75 p-5 shadow-[0_28px_100px_-38px_rgba(68,55,130,0.38)] backdrop-blur-xl sm:p-7">
            <div className="flex items-start justify-between">
              <div>
                <p className="text-xs font-bold uppercase tracking-[0.14em] text-violet-600">Tu espacio de aprendizaje</p>
                <h2 className="mt-2 text-xl font-semibold tracking-tight text-slate-900">Un lugar para avanzar</h2>
              </div>
              <span className="grid h-11 w-11 place-items-center rounded-2xl bg-violet-50 text-violet-700"><BookOpenText size={21} /></span>
            </div>

            <div className="my-6 rounded-2xl bg-gradient-to-br from-[#6150cb] via-[#7563d7] to-[#9580e5] p-5 text-white shadow-lg shadow-violet-200/60 sm:p-6">
              <div className="flex items-center justify-between text-violet-100">
                <span className="text-xs font-semibold uppercase tracking-[0.12em]">LMSIAC</span>
                <ArrowDownRight size={18} />
              </div>
              <p className="mt-7 max-w-xs text-2xl font-semibold leading-snug tracking-tight">Conocimiento que conecta y transforma.</p>
              <div className="mt-6 flex items-center gap-2 text-xs font-medium text-violet-100"><span className="h-px w-7 bg-white/50" /> Comunidad · Curiosidad · Progreso</div>
            </div>

            <div className="space-y-3">
              {roles.map((role) => <RoleCard key={role.name} {...role} />)}
            </div>
          </div>
          <div className="absolute -bottom-5 right-7 rounded-full border border-white bg-white/90 px-4 py-2 text-xs font-semibold text-slate-500 shadow-lg shadow-slate-200/60">Construido para aprender en comunidad</div>
        </div>
      </section>

      <footer className="relative mx-auto flex max-w-7xl flex-col gap-2 border-t border-slate-200/70 px-6 py-5 text-xs font-medium text-slate-400 sm:flex-row sm:items-center sm:justify-between lg:px-10">
        <span>© {new Date().getFullYear()} LMSIAC · Proyecto académico</span>
        <span>Aprender juntos, llegar más lejos.</span>
      </footer>
    </main>
  )
}
