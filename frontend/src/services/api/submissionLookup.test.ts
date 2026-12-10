import { describe, expect, it } from 'vitest'
import { classifySubmissionLookupFailure, isReportedByApiClient } from './submissionLookup'

function axiosFailure(status?: number, request?: unknown, code?: string) {
  return Object.assign(new Error('request failed'), {
    isAxiosError: true,
    response: status === undefined ? undefined : { status },
    request,
    code,
  })
}

describe('classifySubmissionLookupFailure', () => {
  it('treats only 404 as no submission', () => {
    expect(classifySubmissionLookupFailure(axiosFailure(404))).toEqual({ kind: 'not-found' })
  })

  it('reports session expiry, forbidden access, and server failures separately', () => {
    expect(classifySubmissionLookupFailure(axiosFailure(401))).toMatchObject({ kind: 'error', message: expect.stringContaining('sesión') })
    expect(classifySubmissionLookupFailure(axiosFailure(403))).toMatchObject({ kind: 'error', message: expect.stringContaining('permiso') })
    expect(classifySubmissionLookupFailure(axiosFailure(500))).toMatchObject({ kind: 'error', message: expect.stringContaining('servidor') })
  })

  it('reports connection failures and unexpected errors without masking them as absence', () => {
    expect(classifySubmissionLookupFailure(axiosFailure(undefined, {}))).toMatchObject({ kind: 'error', message: expect.stringContaining('conectar') })
    expect(classifySubmissionLookupFailure(axiosFailure(400))).toMatchObject({ kind: 'error', message: expect.stringContaining('consultar') })
    expect(classifySubmissionLookupFailure(new Error('unexpected'))).toMatchObject({ kind: 'error', message: expect.stringContaining('inesperado') })
  })

  it('avoids repeating errors already toasted by the shared API client', () => {
    expect(isReportedByApiClient(axiosFailure(403))).toBe(true)
    expect(isReportedByApiClient(axiosFailure(503))).toBe(true)
    expect(isReportedByApiClient(axiosFailure(undefined, {}))).toBe(true)
    expect(isReportedByApiClient(axiosFailure(401))).toBe(false)
  })
})
