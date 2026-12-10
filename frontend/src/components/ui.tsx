import type { InputHTMLAttributes, ReactNode, SelectHTMLAttributes, TextareaHTMLAttributes } from 'react'

export function PageHeading({ title, description, action }: { title: string; description: string; action?: ReactNode }) {
  return <div className="mb-7 flex flex-wrap items-end justify-between gap-4"><div><h1 className="text-3xl font-semibold tracking-tight text-slate-950">{title}</h1><p className="mt-2 text-sm text-slate-500">{description}</p></div>{action}</div>
}

export function Panel({ title, children, className = '' }: { title: string; children: ReactNode; className?: string }) {
  return <section className={`rounded-2xl border border-slate-200/70 bg-white p-5 shadow-sm sm:p-6 ${className}`}><h2 className="mb-5 font-semibold text-slate-900">{title}</h2>{children}</section>
}

const fieldClass = 'w-full rounded-xl border border-slate-200 bg-white px-3.5 py-2.5 text-sm text-slate-800 outline-none transition placeholder:text-slate-400 focus:border-violet-400 focus:ring-4 focus:ring-violet-100'

export function Field(props: InputHTMLAttributes<HTMLInputElement>) { return <input {...props} className={`${fieldClass} ${props.className ?? ''}`} /> }
export function Select(props: SelectHTMLAttributes<HTMLSelectElement>) { return <select {...props} className={`${fieldClass} ${props.className ?? ''}`} /> }
export function TextArea(props: TextareaHTMLAttributes<HTMLTextAreaElement>) { return <textarea {...props} className={`${fieldClass} min-h-24 resize-y ${props.className ?? ''}`} /> }
export function FormField({ label, children }: { label: string; children: ReactNode }) { return <label className="grid gap-1.5 text-xs font-semibold text-slate-600">{label}{children}</label> }
export function PrimaryButton({ children, ...props }: React.ButtonHTMLAttributes<HTMLButtonElement>) { return <button {...props} className={`inline-flex min-h-10 items-center justify-center rounded-xl bg-[#5946c7] px-4 py-2 text-sm font-semibold text-white transition hover:bg-[#4937b2] disabled:cursor-wait disabled:opacity-60 ${props.className ?? ''}`}>{children}</button> }
export function QuietButton({ children, ...props }: React.ButtonHTMLAttributes<HTMLButtonElement>) { return <button {...props} className={`inline-flex min-h-9 items-center justify-center rounded-lg border border-slate-200 bg-white px-3 py-1.5 text-xs font-semibold text-slate-600 transition hover:border-violet-200 hover:text-violet-700 disabled:opacity-50 ${props.className ?? ''}`}>{children}</button> }
export function EmptyState({ children }: { children: ReactNode }) { return <div className="rounded-xl bg-slate-50 px-5 py-8 text-center text-sm text-slate-500">{children}</div> }
export function StatusBadge({ children }: { children: ReactNode }) { return <span className="inline-flex rounded-full bg-violet-50 px-2.5 py-1 text-xs font-semibold text-violet-700">{children}</span> }
export function Table({ children }: { children: ReactNode }) { return <div className="overflow-x-auto"><table className="w-full min-w-[650px] border-collapse text-left text-sm">{children}</table></div> }
