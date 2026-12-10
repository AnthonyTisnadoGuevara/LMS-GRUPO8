import { describe, expect, it } from 'vitest'
import { isRoleAllowed } from './authorization'

describe('role route authorization', () => {
  it('allows only roles explicitly listed for a protected route', () => {
    expect(isRoleAllowed('ADMIN', ['ADMIN'])).toBe(true)
    expect(isRoleAllowed('TEACHER', ['TEACHER'])).toBe(true)
    expect(isRoleAllowed('STUDENT', ['STUDENT'])).toBe(true)
    expect(isRoleAllowed('STUDENT', ['ADMIN'])).toBe(false)
    expect(isRoleAllowed(undefined, ['ADMIN', 'TEACHER', 'STUDENT'])).toBe(false)
  })
})
