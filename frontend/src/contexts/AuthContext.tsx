import { createContext, useCallback, useContext, useEffect, useMemo, useState, type ReactNode } from 'react'
import { authStorage } from '../services/api/client'
import { authService } from '../services/api/authService'
import type { AuthUser, LoginRequest, TokenResponse } from '../types/auth'
import { apiClient } from '../services/api/client'
import { isCognitoAuth } from '../services/api/cognito'

interface AuthContextValue {
  user: AuthUser | null
  isAuthenticated: boolean
  login: (credentials: LoginRequest) => Promise<TokenResponse>
  logout: () => Promise<void>
}

const AuthContext = createContext<AuthContextValue | null>(null)

function readStoredUser(): AuthUser | null {
  try {
    const stored = authStorage.getUser()
    return stored ? (JSON.parse(stored) as AuthUser) : null
  } catch {
    authStorage.clear()
    return null
  }
}

export function AuthProvider({ children }: { children: ReactNode }) {
  const [user, setUser] = useState<AuthUser | null>(() => isCognitoAuth ? null : readStoredUser())

  useEffect(() => {
    const expireSession = () => setUser(null)
    window.addEventListener('lms:auth-expired', expireSession)
    if (isCognitoAuth) {
      apiClient.get<AuthUser>('/auth/me').then(({ data }) => setUser(data)).catch(() => setUser(null))
    }
    return () => window.removeEventListener('lms:auth-expired', expireSession)
  }, [])

  const login = useCallback(async (credentials: LoginRequest) => {
    const result = await authService.login(credentials)
    setUser(result.user)
    return result
  }, [])

  const logout = useCallback(async () => {
    await authService.logout()
    setUser(null)
  }, [])

  const value = useMemo(() => ({ user, isAuthenticated: Boolean(user), login, logout }), [user, login, logout])
  return <AuthContext.Provider value={value}>{children}</AuthContext.Provider>
}

export function useAuth() {
  const context = useContext(AuthContext)
  if (!context) throw new Error('useAuth debe utilizarse dentro de AuthProvider')
  return context
}
