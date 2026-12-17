import { createContext, useContext, useEffect, useState } from 'react'
import { api, resetCache, setUnauthorizedHandler, type User } from './api'

interface Session { user: User; setUser: (u: User) => void; logout: () => Promise<void> }
const SessionContext = createContext<Session | null>(null)

/** Người đang đăng nhập. Chỉ dùng bên trong AuthGate. */
export const useSession = () => useContext(SessionContext)!

/** Chưa đăng nhập thì hiện màn đăng nhập/đăng ký; đã đăng nhập thì hiện app. */
export function AuthGate({ children }: { children: React.ReactNode }) {
  const [state, setState] = useState<{ user: User | null; hasUsers: boolean } | null>(null)
  const [error, setError] = useState('')

  const load = () => api.me().then(s => { setState(s); setError('') }, e => setError((e as Error).message))
  useEffect(() => {
    load()
    // Phiên hết hạn hoặc đã đổi mật khẩu ở máy khác: quay về màn đăng nhập
    setUnauthorizedHandler(() => setState(s => s?.user ? { user: null, hasUsers: true } : s))
  }, [])

  if (error) return (
    <div className="auth-page"><div className="auth-card"><h1>Không kết nối được máy chủ</h1><p className="muted">{error}</p><button className="btn" onClick={load}>Thử lại</button></div></div>
  )
  if (!state) return <div className="auth-page" aria-busy="true" />
  if (!state.user) return <AuthPage firstUser={!state.hasUsers} onDone={user => { resetCache(); setState({ user, hasUsers: true }) }} />

  const session: Session = {
    user: state.user,
    setUser: user => setState({ user, hasUsers: true }),
    logout: async () => { await api.logout().catch(() => {}); resetCache(); setState({ user: null, hasUsers: true }) },
  }
  return <SessionContext.Provider value={session}>{children}</SessionContext.Provider>
}

const perks = [
  ['🗺️', 'Lộ trình rõ ràng', 'Học từng ngày, xong mới mở bài tiếp theo.'],
  ['📝', 'Test mỗi tuần', 'Chấm điểm ngay, có giải thích, ôn lại câu sai.'],
  ['🔥', 'Giữ chuỗi ngày học', 'Thống kê, huy hiệu, bảng xếp hạng với bạn học.'],
]

function AuthPage({ firstUser, onDone }: { firstUser: boolean; onDone: (u: User) => void }) {
  const [mode, setMode] = useState<'login' | 'register'>(firstUser ? 'register' : 'login')
  const [form, setForm] = useState({ username: '', displayName: '', password: '', confirm: '', remember: true })
  const [show, setShow] = useState(false)
  const [busy, setBusy] = useState(false)
  const [error, setError] = useState('')
  const set = (k: keyof typeof form) => (e: React.ChangeEvent<HTMLInputElement>) =>
    setForm(f => ({ ...f, [k]: e.target.type === 'checkbox' ? e.target.checked : e.target.value }))
  useEffect(() => { document.title = `${mode === 'login' ? 'Đăng nhập' : 'Đăng ký'} · DevPath` }, [mode])

  async function submit(e: React.FormEvent) {
    e.preventDefault()
    if (mode === 'register' && form.password !== form.confirm) { setError('Hai lần nhập mật khẩu chưa khớp.'); return }
    setBusy(true); setError('')
    try {
      onDone(mode === 'login'
        ? await api.login(form.username, form.password, form.remember)
        : await api.register(form.username, form.displayName.trim() || form.username, form.password))
    } catch (err) { setError((err as Error).message) }
    finally { setBusy(false) }
  }

  const switchTo = (m: typeof mode) => { setMode(m); setError('') }
  return (
    <div className="auth-page">
      <section className="auth-hero" aria-hidden>
        <b className="brand big">DevPath</b>
        <h2>Học lập trình theo lộ trình, mỗi ngày một bài.</h2>
        <ul>{perks.map(([icon, title, text]) => <li key={title}><span>{icon}</span><div><b>{title}</b><small>{text}</small></div></li>)}</ul>
      </section>

      <form className="auth-card" onSubmit={submit} noValidate>
        <b className="brand auth-mobile-brand">DevPath</b>
        <h1>{mode === 'login' ? 'Chào mừng trở lại' : 'Tạo tài khoản'}</h1>
        {firstUser && mode === 'register' && (
          <p className="callout">Bạn là người đầu tiên: tài khoản này sẽ là <b>quản trị viên</b> (được thêm bài học) và nhận toàn bộ tiến độ đang có trong app.</p>
        )}
        <div className="seg auth-tabs" role="tablist">
          <button type="button" role="tab" aria-selected={mode === 'login'} onClick={() => switchTo('login')}>Đăng nhập</button>
          <button type="button" role="tab" aria-selected={mode === 'register'} onClick={() => switchTo('register')}>Đăng ký</button>
        </div>

        <label className="field">Tên đăng nhập
          <input className="input" value={form.username} onChange={set('username')} autoComplete="username" autoCapitalize="none" spellCheck={false} required autoFocus
            placeholder="vd: minh.thai" />
          {mode === 'register' && <small>3–32 ký tự: chữ không dấu, số, dấu . _ -</small>}
        </label>
        {mode === 'register' && (
          <label className="field">Tên hiển thị
            <input className="input" value={form.displayName} onChange={set('displayName')} autoComplete="name" maxLength={50} placeholder="Tên bạn muốn mọi người thấy" />
          </label>
        )}
        <label className="field">Mật khẩu
          <span className="pw">
            <input className="input" type={show ? 'text' : 'password'} value={form.password} onChange={set('password')} required minLength={8}
              autoComplete={mode === 'login' ? 'current-password' : 'new-password'} />
            <button type="button" className="link small-link" onClick={() => setShow(!show)} aria-pressed={show}>{show ? 'Ẩn' : 'Hiện'}</button>
          </span>
          {mode === 'register' && <Strength password={form.password} />}
        </label>
        {mode === 'register' && (
          <label className="field">Nhập lại mật khẩu
            <input className="input" type={show ? 'text' : 'password'} value={form.confirm} onChange={set('confirm')} autoComplete="new-password" required />
          </label>
        )}
        {mode === 'login' && <label className="remember"><input type="checkbox" checked={form.remember} onChange={set('remember')} /> Ghi nhớ đăng nhập 30 ngày</label>}

        {error && <p className="callout bad" role="alert">{error}</p>}
        <button className="btn block" disabled={busy || !form.username || !form.password}>
          {busy ? 'Đang xử lý…' : mode === 'login' ? 'Đăng nhập' : 'Tạo tài khoản'}
        </button>
        <p className="muted small center">
          {mode === 'login' ? <>Chưa có tài khoản? <button type="button" className="text-btn" onClick={() => switchTo('register')}>Đăng ký</button></>
            : <>Đã có tài khoản? <button type="button" className="text-btn" onClick={() => switchTo('login')}>Đăng nhập</button></>}
        </p>
      </form>
    </div>
  )
}

/** Thanh độ mạnh mật khẩu (ước lượng đơn giản). */
export function Strength({ password }: { password: string }) {
  if (!password) return <small>Ít nhất 8 ký tự.</small>
  const score = [password.length >= 8, password.length >= 12, /[a-z]/.test(password) && /[A-Z]/.test(password), /\d/.test(password), /[^\w\s]/.test(password)].filter(Boolean).length
  const [label, tone] = password.length < 8 ? ['Quá ngắn', 'bad'] : score <= 2 ? ['Yếu', 'bad'] : score <= 3 ? ['Tạm được', 'mid'] : ['Mạnh', 'good']
  return <span className={`strength ${tone}`}><i style={{ width: `${Math.max(1, score) * 20}%` }} /><small>{label}</small></span>
}
