import { useEffect, useState } from 'react'
import { authApi } from '@/api/auth'
import { Miu } from '@/components/miu'
import { PasswordField } from '@/components/ui'

/** Mã nằm sau dấu # của link. Đọc một lần rồi xóa khỏi thanh địa chỉ để không nằm lại trong lịch sử. */
function useToken() {
  const [token] = useState(() => location.hash.slice(1))
  useEffect(() => { if (location.hash) history.replaceState(history.state, '', location.pathname) }, [])
  return token
}

function Shell({ title, mood, children }: { title: string; mood: 'wave' | 'happy' | 'sad'; children: React.ReactNode }) {
  useEffect(() => { document.title = `${title} · Miu` }, [title])
  return <div className="auth-page single"><div className="auth-card"><Miu mood={mood} size={110} /><h1>{title}</h1>{children}</div></div>
}

/** Phải bấm nút mới xác minh: phần mềm quét thư tự mở link sẽ không dùng mất mã. */
export function VerifyEmail({ onDone }: { onDone: () => void }) {
  const token = useToken()
  const [state, setState] = useState<'ask' | 'busy' | 'done'>('ask')
  const [error, setError] = useState('')
  async function confirm() {
    setState('busy'); setError('')
    try { await authApi.verifyEmail(token); setState('done') }
    catch (e) { setError((e as Error).message); setState('ask') }
  }
  if (state === 'done') return (
    <Shell title="Đã xác minh email" mood="happy">
      <p className="muted">Từ giờ bạn đăng nhập được bằng email và lấy lại được mật khẩu khi quên.</p>
      <button className="btn block" onClick={onDone}>Vào học</button>
    </Shell>
  )
  return (
    <Shell title="Xác minh email" mood={error || !token ? 'sad' : 'wave'}>
      {error ? <p className="callout bad" role="alert">{error}</p> : <p className="muted">{token ? 'Bấm nút dưới đây để xác nhận email này là của bạn.' : 'Link thiếu mã xác minh. Hãy mở lại từ email.'}</p>}
      {token && !error && <button className="btn block" disabled={state === 'busy'} onClick={confirm}>{state === 'busy' ? 'Đang xác minh…' : 'Xác minh email'}</button>}
      <button className="btn ghost block" onClick={onDone}>Về trang chính</button>
    </Shell>
  )
}

export function ResetPassword({ onDone }: { onDone: () => void }) {
  const token = useToken()
  const [password, setPassword] = useState('')
  const [again, setAgain] = useState('')
  const [error, setError] = useState('')
  const [state, setState] = useState<'ask' | 'busy' | 'done'>('ask')
  async function submit(e: React.FormEvent) {
    e.preventDefault()
    if (password !== again) { setError('Hai lần nhập mật khẩu chưa khớp.'); return }
    setState('busy'); setError('')
    try { await authApi.resetPassword(token, password); setState('done') }
    catch (err) { setError((err as Error).message); setState('ask') }
  }
  if (state === 'done') return (
    <Shell title="Đã đổi mật khẩu" mood="happy">
      <p className="muted">Mọi thiết bị đã bị đăng xuất. Hãy đăng nhập bằng mật khẩu mới.</p>
      <button className="btn block" onClick={onDone}>Đăng nhập</button>
    </Shell>
  )
  if (!token) return <Shell title="Link không đúng" mood="sad"><p className="muted">Link thiếu mã. Hãy mở lại từ email.</p><button className="btn block" onClick={onDone}>Về trang chính</button></Shell>
  return (
    <Shell title="Đặt mật khẩu mới" mood="wave">
      <form className="auth-form" onSubmit={submit} noValidate>
        <PasswordField label="Mật khẩu mới" fresh autoFocus value={password} onChange={setPassword} />
        <PasswordField label="Nhập lại mật khẩu mới" fresh quiet value={again} onChange={setAgain} />
        {error && <p className="callout bad" role="alert">{error}</p>}
        <button className="btn block" disabled={state === 'busy' || !password || !again}>{state === 'busy' ? 'Đang lưu…' : 'Lưu mật khẩu mới'}</button>
      </form>
      <button className="text-btn small" onClick={onDone}>Về trang đăng nhập</button>
    </Shell>
  )
}
