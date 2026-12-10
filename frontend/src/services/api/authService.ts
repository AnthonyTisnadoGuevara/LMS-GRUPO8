import { apiClient, authStorage } from './client'
import type { LoginRequest, RefreshRequest, TokenResponse } from '../../types/auth'

export const authService = {
  async login(credentials: LoginRequest): Promise<TokenResponse> {
    const { data } = await apiClient.post<TokenResponse>('/auth/login', credentials)
    authStorage.save(data)
    return data
  },

  async refresh(refreshToken: string): Promise<TokenResponse> {
    const body: RefreshRequest = { refreshToken }
    const { data } = await apiClient.post<TokenResponse>('/auth/refresh', body)
    authStorage.save(data)
    return data
  },

  async logout(): Promise<void> {
    const refreshToken = authStorage.getRefreshToken()
    try {
      if (refreshToken) {
        await apiClient.post<void>('/auth/logout', { refreshToken })
      }
    } finally {
      authStorage.clear()
    }
  },
}
