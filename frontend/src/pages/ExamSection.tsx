import { useEffect, useRef, useState, type FormEvent } from 'react'
import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query'
import axios from 'axios'
import { toast } from 'sonner'
import { EmptyState, Field, FormField, Panel, PrimaryButton, QuietButton, Select, StatusBadge, TextArea } from '../components/ui'
import { lmsService } from '../services/api/lmsService'
import type { ActiveExamAttempt, CourseView, ExamAttempt, ExamAttemptReview, ExamView, SavedExamQuestion } from '../types/lms'
import type { UserRole } from '../types/auth'

type AttemptRun = Omit<ActiveExamAttempt, 'questions'> & { questions: SavedExamQuestion[]; score?: number | null; submittedAt?: string | null }
type AnswerValue = { text: string; optionIds: string[] }

function asRun(attempt: ExamAttempt): AttemptRun {
  return { ...attempt, questions: attempt.questions.map(q => ({ ...q, answerText: null, selectedOptionIds: [] })) }
}

export function ExamSection({ role, course, data, loading, createMutation, questionMutation }: {
  role: UserRole; course?: CourseView; data: ExamView[]; loading: boolean;
  createMutation: { mutate: (body: unknown) => void; isPending: boolean };
  questionMutation: { mutate: (args:{examId:string;body:unknown})=>void; isPending:boolean }
}) {
  const student = role === 'STUDENT'
  const canManage = role === 'ADMIN' || role === 'TEACHER'
  const qc = useQueryClient()
  const [selectedExamId, setSelectedExamId] = useState('')
  const [attempt, setAttempt] = useState<AttemptRun | null>(null)
  const [answers, setAnswers] = useState<Record<string, AnswerValue>>({})
  const [currentQuestion, setCurrentQuestion] = useState(0)
  const [saving, setSaving] = useState(false)
  const [remainingSeconds, setRemainingSeconds] = useState(0)
  const [reviewAttempt, setReviewAttempt] = useState<ExamAttemptReview | null>(null)
  const [editingExam, setEditingExam] = useState<ExamView | null>(null)
  const [essayScores, setEssayScores] = useState<Record<string, string>>({})
  const [gradeFeedback, setGradeFeedback] = useState('')
  const answerTimers = useRef(new Map<string, ReturnType<typeof setTimeout>>())
  const expiredNotified = useRef(false)

  const questionsQuery = useQuery({ queryKey: ['exam-solutions', selectedExamId], queryFn: () => lmsService.examSolutions(selectedExamId), enabled: canManage && Boolean(selectedExamId) })
  const reviewsQuery = useQuery({ queryKey: ['exam-attempts', selectedExamId], queryFn: () => lmsService.examAttempts(selectedExamId), enabled: canManage && Boolean(selectedExamId) })

  const startMutation = useMutation({
    mutationFn: lmsService.startExam,
    onSuccess: row => { setAttempt(asRun(row)); setAnswers(Object.fromEntries(row.questions.map(q => [q.id, { text: '', optionIds: [] }]))); setCurrentQuestion(0); expiredNotified.current = false; toast.success('Intento iniciado') },
    onError: () => toast.error('No se pudo iniciar el examen. Comprueba la disponibilidad y los intentos permitidos.'),
  })
  const submitMutation = useMutation({
    mutationFn: ({ id, body }: { id: string; body: { questionId: string; text: string | null; optionIds: string[] }[] }) => lmsService.submitExam(id, body),
    onSuccess: row => { setAttempt(asRun(row)); setAnswers({}); void qc.invalidateQueries({ queryKey: ['exam-attempts', row.examId] }); toast.success(row.status === 'GRADED' ? 'Examen enviado y calificado' : 'Examen enviado; queda pendiente la revisión docente') },
    onError: () => toast.error('No se pudo enviar el examen. Revisa tus respuestas y el tiempo disponible.'),
  })
  const closeExamMutation = useMutation({ mutationFn: lmsService.closeExam, onSuccess: () => { void qc.invalidateQueries({ queryKey: ['exams', course?.id] }); toast.success('Examen cerrado') }, onError: () => toast.error('No se pudo cerrar el examen') })
  const updateExamMutation = useMutation({ mutationFn: ({id,body}:{id:string;body:unknown})=>lmsService.updateExam(id,body), onSuccess:()=>{void qc.invalidateQueries({queryKey:['exams',course?.id]});setEditingExam(null);toast.success('Examen actualizado')},onError:()=>toast.error('No se pudo editar; puede que ya haya intentos') })
  const updateQuestionMutation = useMutation({ mutationFn: ({ id, body }: { id:string; body:unknown }) => lmsService.updateQuestion(id, body), onSuccess: () => { void qc.invalidateQueries({ queryKey: ['exam-solutions', selectedExamId] }); toast.success('Pregunta actualizada') }, onError: () => toast.error('No se pudo actualizar; puede que ya existan intentos') })
  const deleteQuestionMutation = useMutation({ mutationFn: lmsService.deleteQuestion, onSuccess: () => { void qc.invalidateQueries({ queryKey: ['exam-solutions', selectedExamId] }); toast.success('Pregunta eliminada') }, onError: () => toast.error('No se pudo eliminar; puede que ya existan intentos') })
  const manualGradeMutation = useMutation({
    mutationFn: ({ id, scores, feedback }: { id:string; scores:Record<string,number>; feedback:string }) => lmsService.gradeAttempt(id, scores, feedback),
    onSuccess: () => { void qc.invalidateQueries({ queryKey: ['exam-attempts', selectedExamId] }); setReviewAttempt(null); setEssayScores({}); setGradeFeedback(''); toast.success('Calificación manual guardada') },
    onError: () => toast.error('No se pudo guardar la calificación; verifica los puntajes máximos.'),
  })

  useEffect(() => () => { answerTimers.current.forEach(timer => clearTimeout(timer)); answerTimers.current.clear() }, [])

  useEffect(() => {
    if (!attempt || attempt.status !== 'IN_PROGRESS') return
    const update = () => {
      const left = Math.max(0, Math.ceil((new Date(attempt.deadlineAt).getTime() - Date.now()) / 1000))
      setRemainingSeconds(left)
      if (left === 0 && !expiredNotified.current) {
        expiredNotified.current = true
        void lmsService.getAttempt(attempt.id).then(row => {
          setAttempt(asRun(row)); void qc.invalidateQueries({ queryKey: ['exam-attempts', attempt.examId] })
          toast.message(row.status === 'GRADED' ? 'Tiempo finalizado; tus respuestas guardadas fueron calificadas.' : 'Tiempo finalizado; se conservaron tus respuestas para revisión.')
        }).catch(() => toast.error('No se pudo confirmar el estado final del examen.'))
      }
    }
    update()
    const interval = setInterval(update, 1000)
    return () => clearInterval(interval)
  }, [attempt, qc])

  const openExam = async (exam: ExamView) => {
    setSelectedExamId(exam.id)
    try {
      const active = await lmsService.activeExamAttempt(exam.id)
      setAttempt(active); setAnswers(Object.fromEntries(active.questions.map(q => [q.id, { text: q.answerText ?? '', optionIds: q.selectedOptionIds }]))); setCurrentQuestion(0); expiredNotified.current = false
      if (active.status === 'IN_PROGRESS') toast.success('Intento activo recuperado; tus respuestas guardadas están listas.')
      else toast.message('Este intento terminó. Consulta el resultado o la revisión docente.')
    } catch (error) {
      if (!axios.isAxiosError(error) || error.response?.status !== 404) { toast.error('No se pudo recuperar el intento activo.'); return }
      try {
        const history = await lmsService.myExamAttempts(exam.id)
        if (history.length >= exam.maxAttempts) { setAttempt(history.length ? asRun(history.at(-1)!) : null); toast.message('Ya alcanzaste el máximo de intentos.'); return }
        startMutation.mutate(exam.id)
      } catch { toast.error('No se pudo consultar el historial de intentos.') }
    }
  }

  const changeAnswer = (question: SavedExamQuestion, next: AnswerValue) => {
    setAnswers(prev => ({ ...prev, [question.id]: next }))
    const old = answerTimers.current.get(question.id)
    if (old) clearTimeout(old)
    setSaving(true)
    const timer = setTimeout(async () => {
      if (!attempt) return
      try {
        const result = await lmsService.saveExamAnswer(attempt.id, question.id, { text: next.text || null, optionIds: next.optionIds })
        if (!result.saved) {
          expiredNotified.current = true
          const row = await lmsService.getAttempt(attempt.id)
          setAttempt(asRun(row)); toast.message('El tiempo terminó; se conservaron las respuestas guardadas antes del vencimiento.')
        }
      } catch { toast.error('No se pudo guardar esta respuesta. Comprueba tu conexión antes de continuar.') }
      finally { answerTimers.current.delete(question.id); setSaving(answerTimers.current.size > 0) }
    }, 450)
    answerTimers.current.set(question.id, timer)
  }

  const submitExam = async () => {
    if (!attempt || !window.confirm('¿Enviar tus respuestas? Después del envío no podrás modificarlas.')) return
    answerTimers.current.forEach(timer => clearTimeout(timer)); answerTimers.current.clear(); setSaving(false)
    try {
      for (const question of attempt.questions) {
        const value = answers[question.id] ?? { text: '', optionIds: [] }
        const saved = await lmsService.saveExamAnswer(attempt.id, question.id, { text: value.text || null, optionIds: value.optionIds })
        if (!saved.saved) { const row = await lmsService.getAttempt(attempt.id); setAttempt(asRun(row)); return }
      }
      submitMutation.mutate({ id: attempt.id, body: attempt.questions.map(question => ({ questionId: question.id, text: answers[question.id]?.text || null, optionIds: answers[question.id]?.optionIds ?? [] })) })
    } catch { toast.error('No se pudieron guardar todas las respuestas; el examen no se envió.') }
  }

  const createQuestion = (event: FormEvent<HTMLFormElement>) => {
    event.preventDefault()
    if (!selectedExamId) return
    const form = new FormData(event.currentTarget)
    const type = String(form.get('type'))
    const choices = String(form.get('options') ?? '').split('\n').map(x=>x.trim()).filter(Boolean).map((line,position)=>{const [text,correct]=line.split('|');return {text:text?.trim(),correct:correct?.trim().toLowerCase()==='true',position}})
    const body = { type,prompt:form.get('prompt'),points:Number(form.get('points')),position:Number(form.get('position')),options:type==='ESSAY'?[]:choices }
    const selected = questionsQuery.data?.find(q=>q.position===body.position)
    if (selected) updateQuestionMutation.mutate({ id:selected.id,body })
    else questionMutation.mutate({examId:selectedExamId,body})
    event.currentTarget.reset()
  }

  const gradeSelected = (event: FormEvent<HTMLFormElement>) => {
    event.preventDefault()
    if (!reviewAttempt) return
    const scores:Record<string,number>={}
    for (const answer of reviewAttempt.answers.filter(row=>row.pendingManual)) {
      const value=Number(essayScores[answer.questionId]);
      if(!Number.isFinite(value)||value<0||value>answer.maxPoints){toast.error(`El puntaje debe estar entre 0 y ${answer.maxPoints}.`);return}
      scores[answer.questionId]=value
    }
    manualGradeMutation.mutate({id:reviewAttempt.id,scores,feedback:gradeFeedback})
  }

  const activeQuestion = attempt?.questions[currentQuestion]
  const mm = Math.floor(remainingSeconds/60).toString().padStart(2,'0')
  const ss = (remainingSeconds%60).toString().padStart(2,'0')

  return <>
    {canManage && <Panel title={editingExam?'Editar examen':'Crear examen'} className="mb-6">
      <Select value={editingExam?.id??''} onChange={event=>setEditingExam(data.find(item=>item.id===event.target.value)??null)}><option value="">{data.length?'Crear examen nuevo':'Crear primer examen'}</option>{data.filter(item=>item.status!=='CLOSED').map(item=><option key={item.id} value={item.id}>Editar: {item.title}</option>)}</Select>
      <form key={editingExam?.id??'new-exam'} onSubmit={event=>{event.preventDefault();const d=new FormData(event.currentTarget);const body={title:d.get('title'),description:d.get('description')||null,opensAt:d.get('opensAt')?new Date(String(d.get('opensAt'))).toISOString():null,closesAt:d.get('closesAt')?new Date(String(d.get('closesAt'))).toISOString():null,durationMinutes:Number(d.get('durationMinutes')),maxAttempts:Number(d.get('maxAttempts')),randomizeQuestions:d.get('randomize')==='on'};if(editingExam)updateExamMutation.mutate({id:editingExam.id,body});else createMutation.mutate({courseId:course?.id,...body})}} className="mt-4 grid gap-4 sm:grid-cols-2 xl:grid-cols-3">
        <FormField label="Titulo"><Field name="title" required maxLength={200} defaultValue={editingExam?.title}/></FormField>
        <FormField label="Duracion (minutos)"><Field name="durationMinutes" type="number" min="1" required defaultValue={editingExam?.durationMinutes??60}/></FormField>
        <FormField label="Intentos"><Field name="maxAttempts" type="number" min="1" required defaultValue={editingExam?.maxAttempts??1}/></FormField>
        <FormField label="Apertura"><Field name="opensAt" type="datetime-local" defaultValue={editingExam?.opensAt?new Date(editingExam.opensAt).toISOString().slice(0,16):''}/></FormField>
        <FormField label="Cierre"><Field name="closesAt" type="datetime-local" defaultValue={editingExam?.closesAt?new Date(editingExam.closesAt).toISOString().slice(0,16):''}/></FormField>
        <FormField label="Descripcion"><TextArea name="description" defaultValue={editingExam?.description??''}/></FormField>
        <label className="flex items-center gap-2 text-sm"><input name="randomize" type="checkbox" defaultChecked={editingExam?.randomizeQuestions??false}/>Orden aleatorio</label>
        <div className="flex gap-2"><PrimaryButton disabled={!course||createMutation.isPending||updateExamMutation.isPending}>{editingExam?'Guardar cambios':'Crear examen'}</PrimaryButton>{editingExam&&<QuietButton type="button" onClick={()=>setEditingExam(null)}>Cancelar</QuietButton>}</div>
      </form>
    </Panel>}
    {canManage && <Panel title="Preguntas y revisión docente" className="mb-6"><Select value={selectedExamId} onChange={event=>{setSelectedExamId(event.target.value);setReviewAttempt(null)}}><option value="">Selecciona examen del curso</option>{data.map(item=><option key={item.id} value={item.id}>{item.title}</option>)}</Select>{selectedExamId&&<>
      <form onSubmit={createQuestion} className="mt-4 grid gap-3 sm:grid-cols-2"><FormField label="Tipo"><Select name="type"><option value="SINGLE_CHOICE">Opción única</option><option value="MULTIPLE_CHOICE">Opción múltiple</option><option value="TRUE_FALSE">Verdadero o falso</option><option value="ESSAY">Respuesta abierta</option></Select></FormField><FormField label="Puntaje"><Field name="points" type="number" min="0.01" step="0.01" required/></FormField><FormField label="Posición"><Field name="position" type="number" min="0" defaultValue="0" required/></FormField><FormField label="Enunciado"><TextArea name="prompt" required maxLength={10000}/></FormField><FormField label="Alternativas (una por línea: texto|true/false)"><TextArea name="options" placeholder={'Opción A|true\nOpción B|false'}/></FormField><PrimaryButton disabled={questionsQuery.isLoading||updateQuestionMutation.isPending}>Guardar pregunta en posición</PrimaryButton></form>
      {questionsQuery.data?.map(q=><div key={q.id} className="mt-3 rounded-xl border p-3"><div className="flex justify-between gap-2"><p><b>{q.position+1}. {q.prompt}</b><span className="ml-2 text-sm text-slate-500">{q.points} puntos · {q.type}</span></p><QuietButton onClick={()=>{if(confirm('¿Eliminar esta pregunta?'))deleteQuestionMutation.mutate(q.id)}}>Eliminar</QuietButton></div><ul className="mt-2 list-inside list-disc text-sm text-slate-600">{q.options.map(o=><li key={o.id}>{o.text}{'correct' in o&&o.correct?' · Correcta':''}</li>)}</ul></div>)}
      <h3 className="mt-6 font-semibold">Intentos entregados</h3>{reviewsQuery.isLoading?<p className="py-3 text-sm">Cargando intentos…</p>:reviewsQuery.data?.content.map(row=><button key={row.id} onClick={()=>{setReviewAttempt(row);setEssayScores({})}} className="mt-2 flex w-full flex-wrap justify-between rounded-lg border p-3 text-left text-sm hover:bg-violet-50"><span>{row.studentName} · intento {row.attemptNumber}</span><span>{row.status}{row.pendingManual?' · pendiente de calificar':''}</span></button>)}
      {reviewAttempt&&<form onSubmit={gradeSelected} className="mt-4 space-y-3 rounded-xl bg-slate-50 p-4"><h4 className="font-semibold">Revisión de {reviewAttempt.studentName}</h4>{reviewAttempt.answers.map(answer=><div key={answer.questionId} className="rounded-lg bg-white p-3"><p className="font-medium">{answer.prompt} · máximo {answer.maxPoints}</p>{answer.type==='ESSAY'?<p className="my-2 whitespace-pre-wrap text-sm">{answer.answerText||'Sin respuesta guardada'}</p>:<p className="my-2 text-sm">Respuesta: {answer.selectedOptions.map(x=>x.text).join(', ')||answer.answerText||'Sin respuesta'} · {answer.awardedPoints??0} puntos</p>}{answer.pendingManual&&<FormField label={`Puntaje (0–${answer.maxPoints})`}><Field type="number" min="0" max={answer.maxPoints} step="0.01" required value={essayScores[answer.questionId]??''} onChange={event=>setEssayScores(prev=>({...prev,[answer.questionId]:event.target.value}))}/></FormField>}</div>)}<FormField label="Observaciones del docente"><TextArea value={gradeFeedback} onChange={event=>setGradeFeedback(event.target.value)} maxLength={10000}/></FormField><PrimaryButton disabled={manualGradeMutation.isPending}>Finalizar calificación</PrimaryButton></form>}
    </>}</Panel>}

    <Panel title="Exámenes del curso">{loading?<p className="py-5">Cargando exámenes…</p>:!data.length?<EmptyState>No hay exámenes disponibles.</EmptyState>:<div className="space-y-3">{data.map(item=><article key={item.id} className="rounded-xl border p-4"><div className="flex flex-wrap justify-between gap-3"><div><h3 className="font-semibold">{item.title}</h3><p className="text-sm text-slate-500">{item.description||'Sin descripción'} · {item.durationMinutes} min · máximo {item.maxAttempts} intentos</p><p className="text-xs text-slate-400">{item.opensAt?new Date(item.opensAt).toLocaleString('es-PE'):'Apertura inmediata'} – {item.closesAt?new Date(item.closesAt).toLocaleString('es-PE'):'Sin cierre'}</p></div><StatusBadge>{item.status}</StatusBadge></div>{student&&<PrimaryButton className="mt-3" disabled={startMutation.isPending} onClick={()=>void openExam(item)}>Continuar / comenzar</PrimaryButton>}{canManage&&item.status!=='CLOSED'&&<QuietButton className="mt-3" onClick={()=>{if(confirm(`¿Cerrar el examen ${item.title}?`))closeExamMutation.mutate(item.id)}}>Cerrar examen</QuietButton>}</article>)}</div>}</Panel>

    {student&&attempt&&<Panel title={`Intento ${attempt.attemptNumber} · ${attempt.status}`} className="mt-6">{attempt.status==='IN_PROGRESS'&&activeQuestion?<div className="space-y-4"><div className="flex flex-wrap items-center justify-between gap-2"><p className="font-semibold">Pregunta {currentQuestion+1} de {attempt.questions.length}</p><span aria-live="polite" className={`rounded-lg px-3 py-2 font-mono font-bold ${remainingSeconds<60?'bg-rose-100 text-rose-700':'bg-violet-50 text-violet-700'}`}>Tiempo restante {mm}:{ss}</span></div><div className="rounded-xl bg-slate-50 p-4"><p className="mb-3 font-semibold">{activeQuestion.prompt}<span className="ml-2 text-xs text-slate-500">{activeQuestion.points} pts</span></p>{activeQuestion.type==='ESSAY'?<TextArea value={answers[activeQuestion.id]?.text??''} onChange={event=>changeAnswer(activeQuestion,{text:event.target.value,optionIds:[]})} placeholder="Escribe tu respuesta" maxLength={10000}/>:<div className="space-y-2">{activeQuestion.options.map(option=><label key={option.id} className="flex items-center gap-2 rounded-lg border bg-white p-3"><input type={activeQuestion.type==='MULTIPLE_CHOICE'?'checkbox':'radio'} name={activeQuestion.id} checked={(answers[activeQuestion.id]?.optionIds??[]).includes(option.id)} onChange={()=>{const current=answers[activeQuestion.id]?.optionIds??[];const next=activeQuestion.type==='MULTIPLE_CHOICE'?(current.includes(option.id)?current.filter(x=>x!==option.id):[...current,option.id]):[option.id];changeAnswer(activeQuestion,{text:'',optionIds:next})}}/>{option.text}</label>)}</div>}</div><div className="flex flex-wrap items-center justify-between gap-2"><QuietButton disabled={currentQuestion===0} onClick={()=>setCurrentQuestion(i=>Math.max(0,i-1))}>Anterior</QuietButton><span className="text-xs text-slate-500" role="status">{saving?'Guardando respuesta…':'Los cambios se guardan automáticamente'}</span><PrimaryButton type="button" onClick={()=>setCurrentQuestion(i=>Math.min(attempt.questions.length-1,i+1))} disabled={currentQuestion===attempt.questions.length-1}>Siguiente</PrimaryButton></div><PrimaryButton disabled={submitMutation.isPending||saving} onClick={()=>void submitExam()}>Confirmar y enviar examen</PrimaryButton></div>:<div className="space-y-3"><p className="text-sm">{attempt.status==='SUBMITTED'?'Enviado; pendiente de calificación manual.':attempt.status==='EXPIRED'?'Tiempo finalizado.':`Estado: ${attempt.status}`}</p>{attempt.score!==null&&<p className="text-lg font-semibold">Resultado: {attempt.score}</p>}<QuietButton onClick={async()=>{try{const rows=await lmsService.myExamAttempts(attempt.examId);void qc.invalidateQueries({queryKey:['exam-attempts',attempt.examId]});if(rows.length) setAttempt(asRun(rows.at(-1)!))}catch{toast.error('No se pudo actualizar el resultado')}}}>Actualizar resultado</QuietButton></div>}</Panel>}
  </>
}
