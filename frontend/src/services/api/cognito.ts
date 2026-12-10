import { Amplify } from 'aws-amplify'
import { cognitoUserPoolsTokenProvider } from 'aws-amplify/auth/cognito'
import { sessionStorage } from 'aws-amplify/utils'
import { fetchAuthSession } from 'aws-amplify/auth'

const enabled = import.meta.env.VITE_AUTH_PROVIDER === 'cognito'

if (enabled) {
  const userPoolId = import.meta.env.VITE_COGNITO_USER_POOL_ID
  const userPoolClientId = import.meta.env.VITE_COGNITO_APP_CLIENT_ID
  if (!userPoolId || !userPoolClientId) {
    throw new Error('El modo Cognito requiere VITE_COGNITO_USER_POOL_ID y VITE_COGNITO_APP_CLIENT_ID.')
  }
  Amplify.configure({ Auth: { Cognito: { userPoolId, userPoolClientId } } })
  cognitoUserPoolsTokenProvider.setKeyValueStorage(sessionStorage)
}

export const isCognitoAuth = enabled

export async function cognitoAccessToken(forceRefresh = false): Promise<string | null> {
  if (!enabled) return null
  try {
    const { tokens } = await fetchAuthSession({ forceRefresh })
    return tokens?.accessToken.toString() ?? null
  } catch (error) {
    window.dispatchEvent(new Event('lms:auth-expired'))
    throw error
  }
}
