import { Navigate, Outlet } from 'react-router-dom'
import { useAuth } from '../contexts/AuthContext'
import type { UserRole } from '../types/auth'
import { isRoleAllowed } from './authorization'

export function RequireAuth() {
  const { isAuthenticated } = useAuth()
  return isAuthenticated ? <Outlet /> : <Navigate to="/" replace />
}

export function RequireRole({ allowed }: { allowed: UserRole[] }) {
  const { user } = useAuth()
  return isRoleAllowed(user?.role, allowed) ? <Outlet /> : <Navigate to="/" replace />
}
