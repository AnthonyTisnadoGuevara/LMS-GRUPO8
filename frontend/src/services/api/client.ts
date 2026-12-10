import axios from 'axios'
import type { InternalAxiosRequestConfig } from 'axios'
import { toast } from 'sonner'
import { cognitoAccessToken, isCognitoAuth } from './cognito'

const API_URL = import.meta.env.VITE_API_URL || (import.meta.env.DEV ? 'http://localhost:8080/api/v1' : '')

export const apiClient = axios.create({
  baseURL: API_URL,
  headers: { 'Content-Type': 'application/json' },
})

const ACCESS_TOKEN_KEY = 'lms.accessToken'
const REFRESH_TOKEN_KEY = 'lms.refreshToken'
const USER_KEY = 'lms.user'

export const authStorage = {
  getAccessToken: () => sessionStorage.getItem(ACCESS_TOKEN_KEY),
  getRefreshToken: () => sessionStorage.getItem(REFRESH_TOKEN_KEY),
  getUser: () => sessionStorage.getItem(USER_KEY),
  save: (tokens: { accessToken: string; refreshToken: string; user: unknown }) => {
    sessionStorage.setItem(ACCESS_TOKEN_KEY, tokens.accessToken)
    sessionStorage.setItem(REFRESH_TOKEN_KEY, tokens.refreshToken)
    sessionStorage.setItem(USER_KEY, JSON.stringify(tokens.user))
  },
  clear: () => {
    sessionStorage.removeItem(ACCESS_TOKEN_KEY)
    sessionStorage.removeItem(REFRESH_TOKEN_KEY)
    sessionStorage.removeItem(USER_KEY)
  },
}

apiClient.interceptors.request.use(async (config) => {
  const token = isCognitoAuth ? await cognitoAccessToken() : authStorage.getAccessToken()
  if (token) config.headers.Authorization = `Bearer ${token}`
  return config
})

let refreshRequest: Promise<string> | null = null

apiClient.interceptors.response.use(
  (response) => response,
  async (error: unknown) => {
    if (!axios.isAxiosError(error)) throw error
    const original = error.config as (InternalAxiosRequestConfig & { _retry?: boolean }) | undefined
    const isAuthRequest = original?.url?.includes('/auth/login') || original?.url?.includes('/auth/refresh')
    if (error.response?.status === 401 && original && !original._retry && !isAuthRequest && !isCognitoAuth) {
      const refreshToken = authStorage.getRefreshToken()
      if (refreshToken) {
        original._retry = true
        try {
          refreshRequest ??= axios
            .post(`${API_URL}/auth/refresh`, { refreshToken })
            .then(({ data }) => {
              authStorage.save(data)
              return data.accessToken as string
            })
            .finally(() => { refreshRequest = null })
          original.headers.Authorization = `Bearer ${await refreshRequest}`
          return apiClient(original)
        } catch {
          authStorage.clear()
          window.dispatchEvent(new Event('lms:auth-expired'))
        }
      }
    }

    const status = error.response?.status
    if (status === 401 && isCognitoAuth) window.dispatchEvent(new Event('lms:auth-expired'))
    if (status === 403) toast.error('No tienes permiso para realizar esta acción.')
    else if (!status) toast.error('No se pudo conectar con el servidor. Revisa que el backend esté disponible.')
    else if (status >= 500) toast.error('El servidor encontró un problema. Inténtalo nuevamente.')
    throw error
  },
)
