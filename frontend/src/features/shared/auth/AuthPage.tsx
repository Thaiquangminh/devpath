import { useEffect, useState } from 'react'
import { authApi, type User } from '@/api/auth'
import { Brand, Miu } from '@/components/miu'
import { PasswordField } from '@/components/ui'

const perks = [
  ['🗺️', 'Lộ trình lập trình', 'Học từng ngày, test mỗi tuần, xong mới mở bài tiếp theo.'],
  ['🗣️', 'Tiếng Anh có trợ lý AI', 'Đọc to được chấm phát âm, nói chuyện với Miu như thật.'],
  ['🔥', 'Giữ chuỗi ngày học', 'Miu nhắc bạn mỗi ngày, có huy hiệu và bảng xếp hạng.'],
]

type Mode = 'login' | 'register' | 'forgot'

interface Props { firstUser: boolean; canRegister: boolean; canEmail: boolean; /** Vì sao đang ở màn này, vd vừa đăng xuất */ notice: string; onDone: (u: User) => void }

export function AuthPage({ firstUser, canRegister, canEmail, notice, onDone }: Props) {
  const [mode, setMode] = useState<Mode>(firstUser ? 'register' : 'login')
  const [form, setForm] = useState({ username: '', displayName: '', email: '', password: '', confirm: '', remember: true })
  const [busy, setBusy] = useState(false)
  const [error, setError] = useState('')
  const [info, setInfo] = useState(notice)
  const set = (k: keyof typeof form) => (e: React.ChangeEvent<HTMLInputElement>) =>
    setForm(f => ({ ...f, [k]: e.target.type === 'checkbox' ? e.target.checked : e.target.value }))
  const title = { login: 'Chào mừng trở lại', register: 'Tạo tài khoản', forgot: 'Quên mật khẩu' }[mode]
  useEffect(() => { document.title = `${{ login: 'Đăng nhập', register: 'Đăng ký', forgot: 'Quên mật khẩu' }[mode]} · Miu` }, [mode])

  async function submit(e: React.FormEvent) {
    e.preventDefault()
    if (mode === 'register' && form.password !== form.confirm) { setError('Hai lần nhập mật khẩu chưa khớp.'); return }
    setBusy(true); setError(''); setInfo('')
    try {
      if (mode === 'forgot') {
        await authApi.forgotPassword(form.username)
        setInfo('Nếu tài khoản này có email đã xác minh, link đặt lại mật khẩu đang được gửi tới. Link dùng được trong 1 giờ; không thấy thì xem mục Thư rác.')
      } else onDone(mode === 'login'
        ? await authApi.login(form.username, form.password, form.remember)
        : await authApi.register(form.username, form.displayName.trim() || form.username, form.password, form.email))
    } catch (err) { setError((err as Error).message) }
    finally { setBusy(false) }
  }

  const switchTo = (m: Mode) => { setMode(m); setError(''); setInfo('') }
  return (
    <div className="auth-page">
      <section className="auth-hero" aria-hidden>
        <Brand />
        <h2>Học lập trình và tiếng Anh cùng Miu, mỗi ngày một chút.</h2>
        <ul>{perks.map(([icon, name, text]) => <li key={name}><span>{icon}</span><div><b>{name}</b><small>{text}</small></div></li>)}</ul>
        <Miu mood="wave" size={150} />
      </section>

      <form className="auth-card" onSubmit={submit} noValidate>
        <div className="auth-mobile-brand"><Miu mood="wave" size={96} /></div>
        <h1>{title}</h1>
        {firstUser && mode === 'register' && (
          <p className="callout">Bạn là người đầu tiên: tài khoản này sẽ là <b>quản trị viên</b> (được thêm bài học) và nhận toàn bộ tiến độ đang có trong app.</p>
        )}
        {canRegister && mode !== 'forgot' && <div className="seg auth-tabs" role="tablist">
          <button type="button" role="tab" aria-selected={mode === 'login'} onClick={() => switchTo('login')}>Đăng nhập</button>
          <button type="button" role="tab" aria-selected={mode === 'register'} onClick={() => switchTo('register')}>Đăng ký</button>
        </div>}
        {mode === 'forgot' && <p className="muted">{canEmail ? 'Nhập tên đăng nhập hoặc email. Miu gửi link đặt mật khẩu mới tới email đã xác minh của tài khoản.'
          : 'Máy chủ này chưa bật gửi email, nên chưa tự lấy lại mật khẩu được. Hãy hỏi người quản trị.'}</p>}

        {(mode !== 'forgot' || canEmail) && <label className="field">{mode === 'register' ? 'Tên đăng nhập' : 'Tên đăng nhập hoặc email'}
          <input className="input" value={form.username} onChange={set('username')} autoComplete="username" autoCapitalize="none" spellCheck={false} required autoFocus
            placeholder="vd: minh.thai" />
          {mode === 'register' && <small>3–32 ký tự: chữ không dấu, số, dấu . _ -</small>}
        </label>}
        {mode === 'register' && <>
          <label className="field">Tên hiển thị
            <input className="input" value={form.displayName} onChange={set('displayName')} autoComplete="name" maxLength={50} placeholder="Tên bạn muốn mọi người thấy" />
          </label>
          <label className="field">Email (không bắt buộc)
            <input className="input" type="email" value={form.email} onChange={set('email')} autoComplete="email" placeholder="ten@gmail.com" />
            <small>Để lấy lại mật khẩu khi quên. Người khác không thấy email này.</small>
          </label>
        </>}
        {mode !== 'forgot' && <PasswordField key={mode} label="Mật khẩu" fresh={mode === 'register'} value={form.password} onChange={password => setForm(f => ({ ...f, password }))} />}
        {mode === 'register' && <PasswordField label="Nhập lại mật khẩu" fresh quiet value={form.confirm} onChange={confirm => setForm(f => ({ ...f, confirm }))} />}
        {mode === 'login' && <div className="login-row">
          <label className="remember"><input type="checkbox" checked={form.remember} onChange={set('remember')} /> Ghi nhớ 30 ngày</label>
          <button type="button" className="text-btn small" onClick={() => switchTo('forgot')}>Quên mật khẩu?</button>
        </div>}

        {info && <p className="callout ok" role="status">{info}</p>}
        {error && <p className="callout bad" role="alert">{error}</p>}
        {(mode !== 'forgot' || canEmail) && <button className="btn block" disabled={busy || !form.username.trim() || (mode !== 'forgot' && !form.password)}>
          {busy ? 'Đang xử lý…' : { login: 'Đăng nhập', register: 'Tạo tài khoản', forgot: 'Gửi link đặt lại' }[mode]}
        </button>}
        <p className="muted small center">
          {mode === 'forgot' ? <button type="button" className="text-btn" onClick={() => switchTo('login')}>Quay lại đăng nhập</button>
            : !canRegister ? 'Đăng ký đang tắt. Cần tài khoản thì hỏi quản trị viên.' : mode === 'login' ? <>Chưa có tài khoản? <button type="button" className="text-btn" onClick={() => switchTo('register')}>Đăng ký</button></>
              : <>Đã có tài khoản? <button type="button" className="text-btn" onClick={() => switchTo('login')}>Đăng nhập</button></>}
        </p>
      </form>
    </div>
  )
}
