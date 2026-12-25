import { appHeader, json, send } from '@/lib/http'

export interface User { id: number; username: string; displayName: string; isAdmin: boolean; createdAt: string
  email: string | null; emailVerified: boolean; bio: string; /** Phiên bản ảnh đại diện, 0 là chưa có */ avatar: number }

export interface AuthState { user: User | null; hasUsers: boolean; canRegister: boolean; /** Máy chủ gửi được email (xác minh, quên mật khẩu) */ canEmail: boolean }

export const authApi = {
  me: () => send<AuthState>('/auth/me', {}),
  login: (username: string, password: string, remember: boolean) => send<User>('/auth/login', json('POST', { username, password, remember })),
  register: (username: string, displayName: string, password: string, email: string) => send<User>('/auth/register', json('POST', { username, displayName, password, email })),
  logout: () => send<void>('/auth/logout', json('POST')),
  logoutOthers: () => send<void>('/auth/logout-others', json('POST')),
  updateProfile: (displayName: string, bio: string) => send<User>('/auth/profile', json('PUT', { displayName, bio })),
  /** email rỗng: gỡ email khỏi tài khoản */
  changeEmail: (email: string, password: string) => send<User>('/auth/email', json('PUT', { email, password })),
  resendVerification: () => send<void>('/auth/email/resend', json('POST')),
  verifyEmail: (token: string) => send<void>('/auth/email/verify', json('POST', { token })),
  forgotPassword: (account: string) => send<void>('/auth/password/forgot', json('POST', { account })),
  resetPassword: (token: string, password: string) => send<void>('/auth/password/reset', json('POST', { token, password })),
  setAvatar: (image: Blob) => {
    const body = new FormData()
    body.append('file', image, 'avatar')
    return send<User>('/auth/avatar', { method: 'PUT', headers: appHeader, body })
  },
  removeAvatar: () => send<User>('/auth/avatar', json('DELETE')),
  changePassword: (current: string, next: string) => send<User>('/auth/password', json('PUT', { current, next })),
  deleteAccount: (password: string) => send<void>('/auth/account', json('DELETE', { password })),
}
