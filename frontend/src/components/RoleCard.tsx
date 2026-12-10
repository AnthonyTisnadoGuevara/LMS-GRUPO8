import type { LucideIcon } from 'lucide-react'

interface RoleCardProps {
  name: string
  description: string
  icon: LucideIcon
  tone: string
}

export function RoleCard({ name, description, icon: Icon, tone }: RoleCardProps) {
  return (
    <div className="flex items-center gap-4 rounded-2xl border border-slate-100 bg-white/85 p-3.5 transition hover:border-violet-100 hover:bg-white">
      <span className={`grid h-11 w-11 shrink-0 place-items-center rounded-xl ${tone}`}><Icon size={20} /></span>
      <div className="min-w-0">
        <p className="text-sm font-semibold text-slate-800">{name}</p>
        <p className="mt-0.5 text-xs leading-5 text-slate-500">{description}</p>
      </div>
      <span className="ml-auto hidden h-1.5 w-1.5 rounded-full bg-slate-200 sm:block" />
    </div>
  )
}
