import { useEffect, useRef, useState } from 'react'
import { useLocation, useNavigate } from 'react-router-dom'
import { AuthPage } from './AuthPage'
import { ResetPassword, VerifyEmail } from './EmailLink'
import { authApi, type AuthState, type User } from '@/api/auth'
import { toast } from '@/components/effects'
import { clearSearch } from '@/features/shared/search'
import { resetCache, setUnauthorizedHandler } from '@/lib/http'
import { setOwner } from '@/lib/own'
import { type Session, SessionContext } from '@/lib/session'

/** Báo cho các tab khác khi đăng nhập, đăng xuất hoặc đổi hồ sơ. */
const channel = 'BroadcastChannel' in window ? new BroadcastChannel('devpath:session') : null
const announce = () => channel?.postMessage('changed')

/** Chưa đăng nhập thì hiện màn đăng nhập/đăng ký; đã đăng nhập thì hiện app. */
export function AuthGate({ children }: { children: React.ReactNode }) {
  const { pathname } = useLocation()
  const navigate = useNavigate()
  const [state, setState] = useState<AuthState | null>(null)
  const [error, setError] = useState('')
  const [notice, setNotice] = useState('')
  const current = useRef<number | undefined>(undefined)
  current.current = state?.user?.id

  /** Đổi người dùng: bỏ mọi thứ đã nhớ của người trước rồi mới hiện app. */
  const forgetUser = (user: User | null) => { resetCache(); clearSearch(); setOwner(user?.id) }
  const enter = (user: User | null, message = '') => {
    forgetUser(user); setNotice(message)
    setState(s => ({ hasUsers: true, canRegister: s?.canRegister ?? true, canEmail: s?.canEmail ?? false, user }))
    announce()
  }
  const load = () => authApi.me().then(s => {
    if (s.user?.id !== current.current) forgetUser(s.user)
    setState(s); setError('')
  }, e => setError((e as Error).message))

  useEffect(() => {
    load()
    // Phiên hết hạn hoặc đã đổi mật khẩu ở máy khác: quay về màn đăng nhập
    setUnauthorizedHandler(() => {
      if (current.current === undefined) return
      setNotice('Phiên đăng nhập đã kết thúc. Hãy đăng nhập lại.')
      setState(s => s?.user ? { ...s, user: null } : s)
    })
    const sync = () => { authApi.me().then(s => { if (s.user?.id !== current.current) forgetUser(s.user); setState(s) }, () => {}) }
    channel?.addEventListener('message', sync)
    return () => channel?.removeEventListener('message', sync)
  }, []) // eslint-disable-line

  // Link trong email mở được cả khi chưa đăng nhập
  if (pathname === '/verify-email') return <VerifyEmail onDone={() => { announce(); void load(); navigate('/', { replace: true }) }} />
  if (pathname === '/reset-password') return <ResetPassword onDone={() => { announce(); void load(); navigate('/', { replace: true }) }} />

  if (error && !state) return (
    <div className="auth-page single"><div className="auth-card"><h1>Không kết nối được máy chủ</h1><p className="muted">{error}</p><button className="btn" onClick={load}>Thử lại</button></div></div>
  )
  if (!state) return <div className="auth-page" aria-busy="true" />
  if (!state.user) return <AuthPage firstUser={!state.hasUsers} canRegister={state.canRegister} canEmail={state.canEmail} notice={notice} onDone={enter} />

  const session: Session = {
    user: state.user,
    canEmail: state.canEmail,
    setUser: user => { setState(s => s && { ...s, user }); announce() },
    logout: async () => {
      try { await authApi.logout() }
      catch { toast('Chưa đăng xuất được', 'Không gọi được máy chủ, bạn vẫn đang đăng nhập. Kiểm tra mạng rồi thử lại.', '⚠️'); return }
      navigate('/', { replace: true })   // người đăng nhập sau không rơi vào trang của người trước
      enter(null, 'Bạn đã đăng xuất.')
    },
  }
  return <SessionContext.Provider value={session}>{children}</SessionContext.Provider>
}
