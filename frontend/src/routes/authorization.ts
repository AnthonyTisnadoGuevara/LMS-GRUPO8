import type { UserRole } from '../types/auth'

export function isRoleAllowed(role: UserRole | undefined, allowed: UserRole[]): boolean {
  return role !== undefined && allowed.includes(role)
}
