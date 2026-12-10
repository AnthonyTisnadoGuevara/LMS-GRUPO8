import { useMemo, useState } from 'react'
import { useQuery } from '@tanstack/react-query'
import { Download, FileBarChart2, Search } from 'lucide-react'
import { EmptyState, Field, PageHeading, Panel, Select, StatusBadge, Table } from '../components/ui'
import { lmsService } from '../services/api/lmsService'
import type { UserRole } from '../types/auth'
import { filterAssignmentRows, filterExamRows, serializeCsv } from './reportUtils'

function exportCsv(rows: unknown[][], filename: string) {
  const csv=serializeCsv(rows)
  const url=URL.createObjectURL(new Blob([csv],{type:'text/csv;charset=utf-8'}))
  const anchor=document.createElement('a');anchor.href=url;anchor.download=filename;anchor.click();URL.revokeObjectURL(url)
}
function Metric({label,value}:{label:string;value:number|string}) { return <div className="rounded-xl border border-slate-100 bg-white p-4 shadow-sm"><p className="text-sm text-slate-500">{label}</p><p className="mt-2 text-2xl font-bold text-slate-900">{value}</p></div> }
function PercentBar({label,value}:{label:string;value:number|null}) { const amount=Math.max(0,Math.min(100,value??0));return <div className="space-y-1"><div className="flex justify-between text-xs"><span>{label}</span><span>{value===null?'Sin datos':`${amount.toFixed(1)}%`}</span></div><div className="h-2 overflow-hidden rounded-full bg-slate-100"><div className="h-full rounded-full bg-violet-600" style={{width:`${amount}%`}}/></div></div> }
function LoadingError({loading,error}:{loading:boolean;error:boolean}) { if(loading)return <p className="py-6 text-sm text-slate-500">Cargando información real…</p>;if(error)return <p role="alert" className="py-6 text-sm text-rose-700">No se pudieron cargar los reportes. Comprueba tu conexión y permisos.</p>;return null }

export function ReportsPage({role}:{role:UserRole}) {
  const isAdmin=role==='ADMIN',isTeacher=role==='TEACHER',isStudent=role==='STUDENT'
  const reportQuery=useQuery({queryKey:['reports',role],queryFn:()=>isAdmin?lmsService.adminReport():lmsService.teacherReport(),enabled:!isStudent})
  const studentQuery=useQuery({queryKey:['reports','student'],queryFn:lmsService.studentReport,enabled:isStudent})
  const studentsQuery=useQuery({queryKey:['report-students'],queryFn:()=>lmsService.adminReportStudents(),enabled:isAdmin})
  const [courseId,setCourseId]=useState(''),[teacher,setTeacher]=useState(''),[studentId,setStudentId]=useState(''),[from,setFrom]=useState(''),[to,setTo]=useState(''),[status,setStatus]=useState('')
  const bundle=reportQuery.data
  const studentReport=studentQuery.data
  const selectedStudentQuery=useQuery({queryKey:['report-student',studentId],queryFn:()=>lmsService.adminStudentReport(studentId),enabled:isAdmin&&Boolean(studentId)})
  const studentsQueryRows=studentsQuery.data?.content??[]
  const courses=bundle?.courses??[]
  const teacherNames=Array.from(new Set(courses.flatMap(row=>row.teachers))).sort()
  const filteredCourses=courses.filter(row=>(!courseId||row.courseId===courseId)&&(!teacher||row.teachers.includes(teacher)))
  const reportFilter={courseId,status,from,to}
  const allowedCourses=new Set(filteredCourses.map(row=>row.courseId))
  const filteredAssignments=filterAssignmentRows(bundle?.assignments??[],reportFilter).filter(row=>allowedCourses.has(row.courseId))
  const filteredExams=filterExamRows(bundle?.exams??[],reportFilter).filter(row=>allowedCourses.has(row.courseId))
  const teacherRoster=useQuery({queryKey:['teacher-report-students',courseId],queryFn:()=>lmsService.teacherCourseStudents(courseId),enabled:isTeacher&&Boolean(courseId)})
  const filteredRoster=useMemo(()=>teacherRoster.data?.content??[],[teacherRoster.data])

  const exportData=()=>exportCsv([
    ['Tipo','Actividad','Curso','Estado','Cantidad','Pendientes','Calificadas','Promedio %'],
    ...filteredAssignments.map(row=>['Tarea',row.title,row.courseName,row.status,row.submissions,row.pendingStudents,row.graded,row.averagePercent??'']),
    ...filteredExams.map(row=>['Examen',row.title,row.courseName,row.status,row.completedAttempts,row.pendingManual,'',row.averagePercent??'']),
    ...filteredCourses.map(row=>['Curso',row.name,row.code,'',row.students,'','','',row.averagePercent??'']),
  ],'reporte-academico.csv')

  return <>
    <PageHeading title={isStudent?'Mi progreso académico':'Reportes académicos'} description={isAdmin?'Indicadores agregados de la plataforma. Los reportes usan registros actuales de la API.':isTeacher?'Resultados limitados a tus cursos asignados.':'Seguimiento de tus cursos, actividades y notas publicadas.'}/>
    <LoadingError loading={isStudent?studentQuery.isLoading:reportQuery.isLoading} error={isStudent?studentQuery.isError:reportQuery.isError}/>
    {bundle&&<>
      {isAdmin&&<div className="mb-6 grid gap-3 sm:grid-cols-2 xl:grid-cols-3">{Object.entries({Usuarios:bundle.dashboard.users,Estudiantes:bundle.dashboard.students,Docentes:bundle.dashboard.teachers,Cursos:bundle.dashboard.courses,'Matrículas activas':bundle.dashboard.activeEnrollments,Tareas:bundle.dashboard.assignments,Exámenes:bundle.dashboard.exams,Entregas:bundle.dashboard.submissions,'Intentos de examen':bundle.dashboard.examAttempts}).map(([label,value])=><Metric key={label} label={label} value={value}/>)}</div>}
      <Panel title={isAdmin?'Filtros de reportes':'Filtros de mis cursos'} className="mb-6"><div className="grid gap-3 sm:grid-cols-2 lg:grid-cols-5"><Select aria-label="Filtrar por curso" value={courseId} onChange={e=>setCourseId(e.target.value)}><option value="">Todos los cursos</option>{courses.map(c=><option key={c.courseId} value={c.courseId}>{c.name} · {c.code}</option>)}</Select>{isAdmin&&<Select aria-label="Filtrar por docente" value={teacher} onChange={e=>setTeacher(e.target.value)}><option value="">Todos los docentes</option>{teacherNames.map(name=><option key={name}>{name}</option>)}</Select>}{isAdmin&&<Select aria-label="Filtrar por estudiante" value={studentId} onChange={e=>setStudentId(e.target.value)}><option value="">Detalle de estudiante…</option>{studentsQueryRows.map(s=><option key={s.id} value={s.id}>{s.name} · {s.email}</option>)}</Select>}<Field aria-label="Desde" type="date" value={from} onChange={e=>setFrom(e.target.value)}/><Field aria-label="Hasta" type="date" value={to} onChange={e=>setTo(e.target.value)}/><Select aria-label="Filtrar por estado" value={status} onChange={e=>setStatus(e.target.value)}><option value="">Todos los estados</option>{['PUBLISHED','CLOSED','SUBMITTED','GRADED','EXPIRED','IN_PROGRESS'].map(value=><option key={value}>{value}</option>)}</Select><button onClick={exportData} className="inline-flex items-center justify-center gap-2 rounded-lg border border-violet-200 px-3 py-2 text-sm font-semibold text-violet-700 hover:bg-violet-50"><Download size={16}/>Exportar CSV</button></div></Panel>
      {isAdmin&&studentId&&<Panel title="Progreso del estudiante" className="mb-6"><LoadingError loading={selectedStudentQuery.isLoading} error={selectedStudentQuery.isError}/>{selectedStudentQuery.data&&<StudentReportContent data={selectedStudentQuery.data}/>}</Panel>}
      <Panel title="Matrículas y rendimiento por curso" className="mb-6">{!filteredCourses.length?<EmptyState>No hay cursos para estos filtros.</EmptyState>:<div className="space-y-4">{filteredCourses.map(row=><div key={row.courseId} className="grid gap-4 rounded-xl border p-4 md:grid-cols-[1fr_1.2fr]"><div><p className="font-semibold">{row.name} <span className="text-sm font-normal text-slate-500">{row.code}</span></p><p className="mt-1 text-xs text-slate-500">Docentes: {row.teachers.join(', ')||'Sin asignar'} · {row.students} estudiantes activos · {row.assignments} tareas · {row.exams} exámenes</p></div><PercentBar label="Promedio de calificaciones normalizadas" value={row.averagePercent}/></div>)}</div>}</Panel>
      <Panel title="Reporte de tareas" className="mb-6">{!filteredAssignments.length?<EmptyState>No hay tareas en este filtro.</EmptyState>:<div className="overflow-x-auto"><Table><thead><tr>{['Tarea','Curso','Estado','Entregas','Pendientes','Calificadas','Tardías','Promedio %'].map(x=><th key={x} className="px-3 py-2 text-left">{x}</th>)}</tr></thead><tbody>{filteredAssignments.map(row=><tr key={row.id} className="border-t"><td className="px-3 py-2">{row.title}</td><td className="px-3 py-2">{row.courseName}</td><td className="px-3 py-2"><StatusBadge>{row.status}</StatusBadge></td><td className="px-3 py-2">{row.submissions}</td><td className="px-3 py-2">{row.pendingStudents}</td><td className="px-3 py-2">{row.graded}</td><td className="px-3 py-2">{row.late}</td><td className="px-3 py-2">{row.averagePercent===null?'—':`${row.averagePercent}%`}</td></tr>)}</tbody></Table></div>}</Panel>
      <Panel title="Reporte de exámenes">{!filteredExams.length?<EmptyState>No hay exámenes en este filtro.</EmptyState>:<div className="overflow-x-auto"><Table><thead><tr>{['Examen','Curso','Estado','Estudiantes que rindieron','Intentos completados','Pendientes manual','Promedio %'].map(x=><th key={x} className="px-3 py-2 text-left">{x}</th>)}</tr></thead><tbody>{filteredExams.map(row=><tr key={row.id} className="border-t"><td className="px-3 py-2">{row.title}</td><td className="px-3 py-2">{row.courseName}</td><td className="px-3 py-2"><StatusBadge>{row.status}</StatusBadge></td><td className="px-3 py-2">{row.attemptedStudents}</td><td className="px-3 py-2">{row.completedAttempts}</td><td className="px-3 py-2">{row.pendingManual}</td><td className="px-3 py-2">{row.averagePercent===null?'—':`${row.averagePercent}%`}</td></tr>)}</tbody></Table></div>}</Panel>
      {isTeacher&&courseId&&<Panel title="Seguimiento de estudiantes del curso" className="mt-6"><LoadingError loading={teacherRoster.isLoading} error={teacherRoster.isError}/>{filteredRoster.length===0&&!teacherRoster.isLoading?<EmptyState>No hay estudiantes matriculados en el curso.</EmptyState>:<div className="space-y-3">{filteredRoster.map(row=><div key={row.studentId} className="grid gap-2 rounded-lg border p-3 md:grid-cols-[1fr_1fr]"><div><p className="font-semibold">{row.studentName}</p><p className="text-xs text-slate-500">{row.studentEmail} · tareas {row.submittedTasks}/{row.publishedTasks} · exámenes {row.completedExams}/{row.publishedExams}</p></div><PercentBar label="Avance por actividades" value={row.progressPercent}/></div>)}</div>}</Panel>}
    </>}
    {studentReport&&<StudentReportContent data={studentReport}/>}
    {isTeacher&&bundle&&<p className="mt-4 text-xs text-slate-500"><Search size={14} className="mr-1 inline"/>Los informes y el roster se limitan en el backend a cursos asignados.</p>}
    {isAdmin&&!studentsQuery.isLoading&&studentsQuery.isError&&<p role="alert" className="mt-3 text-sm text-rose-700">No se pudo cargar la lista de estudiantes para el filtro.</p>}
    {(isAdmin||isTeacher)&&!bundle&&!reportQuery.isLoading&&!reportQuery.isError&&<EmptyState><FileBarChart2 className="mr-2 inline" size={18}/>No hay información para reportar.</EmptyState>}
  </>
}

function StudentReportContent({data}:{data:Awaited<ReturnType<typeof lmsService.studentReport>>}) {
  return <div className="space-y-6"><div className="grid gap-3 sm:grid-cols-2"><Metric label="Cursos activos" value={data.courses.length}/><Metric label="Calificaciones publicadas" value={data.grades.length}/></div><Panel title="Progreso por curso">{!data.courses.length?<EmptyState>No tienes cursos activos.</EmptyState>:<div className="space-y-4">{data.courses.map(row=><div key={row.courseId} className="rounded-xl border p-4"><div className="mb-3 flex flex-wrap justify-between gap-2"><p className="font-semibold">{row.courseName} · {row.courseCode}</p><span className="text-xs text-slate-500">Tareas {row.submittedTasks}/{row.publishedTasks} · exámenes {row.completedExams}/{row.publishedExams}</span></div><PercentBar label="Avance (actividades completadas ÷ actividades publicadas)" value={row.progressPercent}/><p className="mt-2 text-xs text-slate-500">Pendientes: {row.pendingTasks} tareas · promedio publicado: {row.averagePercent===null?'Sin datos':`${row.averagePercent}%`}</p></div>)}</div>}</Panel><Panel title="Calificaciones y retroalimentación">{!data.grades.length?<EmptyState>Aún no hay calificaciones publicadas.</EmptyState>:<div className="overflow-x-auto"><Table><thead><tr>{['Actividad','Curso','Nota','Promedio %','Fecha','Observaciones'].map(x=><th key={x} className="px-3 py-2 text-left">{x}</th>)}</tr></thead><tbody>{data.grades.map(row=><tr key={row.id} className="border-t"><td className="px-3 py-2">{row.title}</td><td className="px-3 py-2">{row.courseName}</td><td className="px-3 py-2">{row.score}/{row.maxScore}</td><td className="px-3 py-2">{row.percent===null?'—':`${row.percent}%`}</td><td className="px-3 py-2">{new Date(row.gradedAt).toLocaleDateString('es-PE')}</td><td className="px-3 py-2">{row.feedback||'—'}</td></tr>)}</tbody></Table></div>}</Panel></div>
}
