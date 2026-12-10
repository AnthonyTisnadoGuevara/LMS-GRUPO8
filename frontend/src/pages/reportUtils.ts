export interface ReportFilter { courseId:string; status:string; from:string; to:string }
interface DatedRow { courseId:string;status:string;dueAt?:string|null;closesAt?:string|null }

function within(date:string|null|undefined,from:string,to:string):boolean {
  if(!date)return true
  return (!from||date>=from)&&(!to||date<=`${to}T23:59:59`)
}

export function filterAssignmentRows<T extends DatedRow & {dueAt?:string|null}>(rows:T[],filter:ReportFilter):T[] {
  return rows.filter(row=>(!filter.courseId||row.courseId===filter.courseId)&&(!filter.status||row.status===filter.status)&&within(row.dueAt,filter.from,filter.to))
}
export function filterExamRows<T extends DatedRow & {closesAt?:string|null}>(rows:T[],filter:ReportFilter):T[] {
  return rows.filter(row=>(!filter.courseId||row.courseId===filter.courseId)&&(!filter.status||row.status===filter.status)&&within(row.closesAt,filter.from,filter.to))
}
export function serializeCsv(rows:unknown[][]):string {
  return '\uFEFF'+rows.map(row=>row.map(value=>`"${String(value??'').replaceAll('"','""')}"`).join(',')).join('\r\n')
}
