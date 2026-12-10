import { useState } from 'react'
import { useForm } from 'react-hook-form'
import { zodResolver } from '@hookform/resolvers/zod'
import { ArrowLeft, BookOpenCheck, Eye, EyeOff, LockKeyhole, Mail } from 'lucide-react'
import { Link, Navigate, useNavigate } from 'react-router-dom'
import { toast } from 'sonner'
import { useAuth } from '../hooks/useAuth'
import { loginSchema, type LoginFormValues } from '../schemas/authSchema'
import type { UserRole } from '../types/auth'

const roleHome: Record<UserRole, string> = { ADMIN: '/admin', TEACHER: '/teacher', STUDENT: '/student' }

export function LoginPage() {
  const { login, isAuthenticated, user } = useAuth()
  const navigate = useNavigate()
  const [showPassword, setShowPassword] = useState(false)
  const [submitting, setSubmitting] = useState(false)
  const { register, handleSubmit, formState: { errors } } = useForm<LoginFormValues>({ resolver: zodResolver(loginSchema) })

  if (isAuthenticated && user) return <Navigate to={roleHome[user.role]} replace />

  const onSubmit = handleSubmit(async (credentials) => {
    setSubmitting(true)
    try {
      const response = await login(credentials)
      toast.success(`Bienvenido, ${response.user.firstName}`)
      navigate(roleHome[response.user.role], { replace: true })
    } catch {
      toast.error('No se pudo iniciar sesión. Verifica tus credenciales e inténtalo de nuevo.')
    } finally {
      setSubmitting(false)
    }
  })

  return (
    <main className="grid min-h-screen bg-[#f7f8fc] lg:grid-cols-[1fr_0.9fr]">
      <section className="relative hidden overflow-hidden bg-gradient-to-br from-[#4536a9] via-[#6552cb] to-[#927ce4] p-12 text-white lg:flex lg:flex-col lg:justify-between">
        <div className="absolute -right-40 -top-44 h-[34rem] w-[34rem] rounded-full border border-white/10" />
        <div className="absolute -bottom-48 -left-40 h-[34rem] w-[34rem] rounded-full border border-white/10" />
        <Link to="/" className="relative inline-flex w-fit items-center gap-3 font-extrabold tracking-tight"><span className="grid h-11 w-11 place-items-center rounded-2xl bg-white/15"><BookOpenCheck size={22} /></span>LMSIAC</Link>
        <div className="relative max-w-xl pb-12">
          <p className="text-xs font-bold uppercase tracking-[0.18em] text-violet-200">Aprender con propósito</p>
          <h1 className="mt-5 text-5xl font-semibold leading-tight tracking-[-0.04em]">Tu espacio para enseñar, descubrir y crecer.</h1>
          <p className="mt-6 max-w-md text-lg leading-8 text-violet-100">Accede a tus cursos y continúa construyendo nuevas posibilidades.</p>
        </div>
        <p className="relative text-xs text-violet-200">Proyecto académico · LMSIAC</p>
      </section>
      <section className="flex items-center justify-center px-6 py-12">
        <div className="w-full max-w-md">
          <Link to="/" className="inline-flex items-center gap-2 text-sm font-medium text-slate-500 transition hover:text-violet-700"><ArrowLeft size={16} /> Volver al inicio</Link>
          <div className="mt-12">
            <span className="grid h-12 w-12 place-items-center rounded-2xl bg-violet-100 text-violet-700 lg:hidden"><BookOpenCheck size={23} /></span>
            <h2 className="mt-6 text-3xl font-semibold tracking-tight text-slate-950">Inicia sesión</h2>
            <p className="mt-2 text-sm leading-6 text-slate-500">Ingresa con la cuenta que te proporcionó tu institución.</p>
          </div>
          <form onSubmit={onSubmit} className="mt-8 space-y-5">
            <label className="block text-sm font-semibold text-slate-700">Correo electrónico
              <span className="mt-2 flex items-center gap-3 rounded-xl border border-slate-200 bg-white px-3.5 focus-within:border-violet-400 focus-within:ring-4 focus-within:ring-violet-100">
                <Mail size={17} className="text-slate-400" /><input autoComplete="email" type="email" {...register('email')} className="h-12 w-full bg-transparent text-sm font-normal outline-none placeholder:text-slate-400" placeholder="nombre@institucion.edu" />
              </span>
              {errors.email && <span className="mt-1 block text-xs font-medium text-rose-600">{errors.email.message}</span>}
            </label>
            <label className="block text-sm font-semibold text-slate-700">Contraseña
              <span className="mt-2 flex items-center gap-3 rounded-xl border border-slate-200 bg-white px-3.5 focus-within:border-violet-400 focus-within:ring-4 focus-within:ring-violet-100">
                <LockKeyhole size={17} className="text-slate-400" /><input autoComplete="current-password" type={showPassword ? 'text' : 'password'} {...register('password')} className="h-12 w-full bg-transparent text-sm font-normal outline-none" placeholder="Tu contraseña" />
                <button type="button" onClick={() => setShowPassword((value) => !value)} className="text-slate-400 hover:text-slate-700" aria-label={showPassword ? 'Ocultar contraseña' : 'Mostrar contraseña'}>{showPassword ? <EyeOff size={17} /> : <Eye size={17} />}</button>
              </span>
              {errors.password && <span className="mt-1 block text-xs font-medium text-rose-600">{errors.password.message}</span>}
            </label>
            <p className="text-xs leading-5 text-slate-400">¿Necesitas recuperar tu contraseña? Esta opción no está disponible en el backend actual. Contacta a un administrador.</p>
            <button type="submit" disabled={submitting} className="flex h-12 w-full items-center justify-center rounded-xl bg-[#5946c7] text-sm font-semibold text-white shadow-lg shadow-violet-200 transition hover:bg-[#4937b2] disabled:cursor-wait disabled:opacity-60">{submitting ? 'Validando…' : 'Ingresar a mi espacio'}</button>
          </form>
          <p className="mt-8 text-center text-xs text-slate-400">Tu acceso depende del rol asignado a tu cuenta.</p>
        </div>
      </section>
    </main>
  )
}
