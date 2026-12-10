import {describe,expect,it} from 'vitest'
import {filterAssignmentRows,filterExamRows,serializeCsv} from './reportUtils'

describe('report filters and CSV serialization',()=>{
  const filter={courseId:'c1',status:'PUBLISHED',from:'2026-01-01',to:'2026-12-31'}
  it('filters task rows by course, status and due period',()=>{
    const rows=[{id:'a',courseId:'c1',status:'PUBLISHED',dueAt:'2026-06-01T10:00:00Z'},{id:'b',courseId:'c2',status:'PUBLISHED',dueAt:'2026-06-01T10:00:00Z'},{id:'c',courseId:'c1',status:'CLOSED',dueAt:'2026-06-01T10:00:00Z'},{id:'d',courseId:'c1',status:'PUBLISHED',dueAt:'2027-06-01T10:00:00Z'}]
    expect(filterAssignmentRows(rows,filter).map(row=>row.id)).toEqual(['a'])
  })
  it('filters exam rows by close date and course',()=>{
    const rows=[{id:'a',courseId:'c1',status:'PUBLISHED',closesAt:'2026-06-01T10:00:00Z'},{id:'b',courseId:'c1',status:'PUBLISHED',closesAt:'2027-01-01T00:00:00Z'}]
    expect(filterExamRows(rows,filter).map(row=>row.id)).toEqual(['a'])
  })
  it('quotes and escapes CSV values',()=>expect(serializeCsv([['name','note'],['Ada','A "great" answer']])).toBe('\uFEFF"name","note"\r\n"Ada","A ""great"" answer"'))
})
