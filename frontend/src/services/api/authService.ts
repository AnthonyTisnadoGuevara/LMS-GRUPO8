import { apiClient, authStorage } from './client'
import type { LoginRequest, RefreshRequest, TokenResponse } from '../../types/auth'
import { fetchAuthSession, signIn, signOut } from 'aws-amplify/auth'
import { isCognitoAuth } from './cognito'

export const authService = {
  async login(credentials: LoginRequest): Promise<TokenResponse> {
    if (isCognitoAuth) {
      const result = await signIn({ username: credentials.email, password: credentials.password })
      if (!result.isSignedIn) throw new Error(`Cognito requiere completar el paso: ${result.nextStep.signInStep}`)
      const { tokens } = await fetchAuthSession()
      const accessToken = tokens?.accessToken.toString()
      if (!accessToken) throw new Error('Cognito no devolvió un access token.')
      const { data } = await apiClient.get<TokenResponse['user']>('/auth/me')
      const response = { accessToken, refreshToken: '', tokenType: 'Bearer', expiresIn: 0, user: data }
      authStorage.save(response)
      return response
    }
    const { data } = await apiClient.post<TokenResponse>('/auth/login', credentials)
    authStorage.save(data)
    return data
  },

  async refresh(refreshToken: string): Promise<TokenResponse> {
    if (isCognitoAuth) throw new Error('La renovación de sesión la administra Cognito.')
    const body: RefreshRequest = { refreshToken }
    const { data } = await apiClient.post<TokenResponse>('/auth/refresh', body)
    authStorage.save(data)
    return data
  },

  async logout(): Promise<void> {
    if (isCognitoAuth) {
      try { await signOut() } finally { authStorage.clear() }
      return
    }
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
