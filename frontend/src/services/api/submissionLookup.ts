import axios from 'axios'

export type SubmissionLookupFailure = { kind: 'not-found' } | { kind: 'error'; message: string }

export function isReportedByApiClient(error: unknown): boolean {
  if (!axios.isAxiosError(error)) return false
  const status = error.response?.status
  return status === 403 || (status !== undefined && status >= 500) || (!error.response && Boolean(error.request || error.code === 'ERR_NETWORK'))
}

export function classifySubmissionLookupFailure(error: unknown): SubmissionLookupFailure {
  if (!axios.isAxiosError(error)) {
    return { kind: 'error', message: 'Ocurrió un error inesperado al consultar la entrega.' }
  }

  const status = error.response?.status
  if (status === 404) return { kind: 'not-found' }
  if (status === 401) return { kind: 'error', message: 'Tu sesión expiró. Inicia sesión nuevamente.' }
  if (status === 403) return { kind: 'error', message: 'No tienes permiso para consultar esta entrega.' }
  if (status !== undefined && status >= 500) {
    return { kind: 'error', message: 'El servidor no pudo consultar la entrega. Inténtalo nuevamente.' }
  }
  if (!error.response && (error.request || error.code === 'ERR_NETWORK')) {
    return { kind: 'error', message: 'No se pudo conectar con el servidor. Revisa tu conexión e inténtalo nuevamente.' }
  }
  return { kind: 'error', message: 'No se pudo consultar la entrega. Inténtalo nuevamente.' }
}
