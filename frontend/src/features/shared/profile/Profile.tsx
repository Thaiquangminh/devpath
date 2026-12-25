import { useState } from 'react'
import { AvatarEditor } from './AvatarEditor'
import { authApi } from '@/api/auth'
import { toast } from '@/components/effects'
import { Avatar, Icon, Page, PasswordField } from '@/components/ui'
import { useTitle } from '@/hooks/useTitle'
import { useSession } from '@/lib/session'

/** Chạy một lệnh ghi, giữ trạng thái bận và thông báo của riêng khối đó. */
function useAction() {
  const [busy, setBusy] = useState(false)
  const [message, setMessage] = useState<{ ok: boolean; text: string }>()
  const run = async (action: () => Promise<string>) => {
    setBusy(true); setMessage(undefined)
    try { setMessage({ ok: true, text: await action() }) }
    catch (e) { setMessage({ ok: false, text: (e as Error).message }) }
    finally { setBusy(false) }
  }
  const note = message?.text && <p className={`callout ${message.ok ? 'ok' : 'bad'}`} role={message.ok ? 'status' : 'alert'}>{message.text}</p>
  return { busy, run, note, fail: (text: string) => setMessage({ ok: false, text }) }
}

export default function Profile() {
  useTitle('Hồ sơ')
  const { user, logout } = useSession()
  return (
    <Page>
      <h1>Hồ sơ của bạn</h1>
      <section className="card profile-head">
        <Photo />
        <div className="grow">
          <h2>{user.displayName}</h2>
          <p className="muted small">@{user.username} · {user.isAdmin ? 'Quản trị viên' : 'Người học'} · tham gia {new Date(user.createdAt).toLocaleDateString('vi-VN')}</p>
          {user.bio && <p className="bio">{user.bio}</p>}
        </div>
        <button className="btn ghost" onClick={logout}><Icon name="logout" />Đăng xuất</button>
      </section>
      <About />
      <Email />
      <Security />
      <Danger />
    </Page>
  )
}

function Photo() {
  const { user, setUser } = useSession()
  const [file, setFile] = useState<File>()
  async function remove() {
    if (!confirm('Gỡ ảnh đại diện?')) return
    try { setUser(await authApi.removeAvatar()) } catch (e) { toast('Chưa gỡ được ảnh', (e as Error).message, '⚠️') }
  }
  return (
    <div className="photo">
      <label className="photo-pick" title="Đổi ảnh đại diện">
        <Avatar id={user.id} name={user.displayName} version={user.avatar} size={104} />
        <span className="photo-badge"><Icon name="camera" /></span>
        <span className="sr">Đổi ảnh đại diện</span>
        <input type="file" accept="image/*" onChange={e => { setFile(e.target.files?.[0]); e.target.value = '' }} />
      </label>
      {user.avatar > 0 && <button className="text-btn small" onClick={remove}>Gỡ ảnh</button>}
      {file && <AvatarEditor file={file} onClose={() => setFile(undefined)}
        onSave={async image => { setUser(await authApi.setAvatar(image)); setFile(undefined); toast('Đã đổi ảnh đại diện', undefined, '📸') }} />}
    </div>
  )
}

function About() {
  const { user, setUser } = useSession()
  const [name, setName] = useState(user.displayName)
  const [bio, setBio] = useState(user.bio)
  const { busy, run, note } = useAction()
  const same = name.trim() === user.displayName && bio.trim() === user.bio
  return (
    <section className="card">
      <h3>Thông tin</h3>
      <form className="stack" onSubmit={e => { e.preventDefault(); run(async () => { const u = await authApi.updateProfile(name, bio); setUser(u); setBio(u.bio); return 'Đã lưu.' }) }}>
        <label className="field">Tên hiển thị
          <input className="input" value={name} maxLength={50} onChange={e => setName(e.target.value)} autoComplete="name" />
          <small>Hiện trên bảng xếp hạng và phần thảo luận</small>
        </label>
        <label className="field">Giới thiệu ngắn
          <textarea className="bio-input" value={bio} maxLength={160} onChange={e => setBio(e.target.value)} placeholder="Vd: Đang học SQL, mục tiêu TOEIC 800" />
          <small>{bio.length}/160 ký tự</small>
        </label>
        {note}
        <div><button className="btn" disabled={busy || !name.trim() || same}>Lưu thay đổi</button></div>
      </form>
    </section>
  )
}

function Email() {
  const { user, setUser, canEmail } = useSession()
  const [open, setOpen] = useState(!user.email)
  const [email, setEmail] = useState(user.email ?? '')
  const [password, setPassword] = useState('')
  const { busy, run, note } = useAction()
  const save = (value: string) => run(async () => {
    const u = await authApi.changeEmail(value, password)
    setUser(u); setPassword(''); setOpen(!u.email); setEmail(u.email ?? '')
    return !u.email ? 'Đã gỡ email.' : canEmail && !u.emailVerified ? `Đã gửi link xác minh tới ${u.email}. Không thấy thì xem mục Thư rác.` : 'Đã lưu email.'
  })
  return (
    <section className="card">
      <h3>Email</h3>
      {user.email
        ? <p className="email-line"><b>{user.email}</b>{user.emailVerified ? <span className="pill ok">Đã xác minh ✓</span> : <span className="pill warn">Chưa xác minh</span>}</p>
        : <p className="muted small">Thêm email để đăng nhập bằng email và lấy lại được mật khẩu khi quên. Người khác không thấy email của bạn.</p>}
      {!canEmail && <p className="callout small">Máy chủ chưa bật gửi email nên chưa xác minh được. Bạn vẫn lưu email trước được.</p>}
      {note}
      {!open && <div className="actions">
        {canEmail && !user.emailVerified && <button className="btn" disabled={busy} onClick={() => run(async () => { await authApi.resendVerification(); return 'Đã gửi lại link xác minh.' })}>Gửi lại link xác minh</button>}
        <button className="btn ghost" onClick={() => setOpen(true)}>Đổi email</button>
      </div>}
      {open && (
        <form className="stack" onSubmit={e => { e.preventDefault(); save(email) }}>
          <label className="field">{user.email ? 'Email mới' : 'Email'}<input className="input" type="email" autoComplete="email" value={email} onChange={e => setEmail(e.target.value)} placeholder="ten@gmail.com" /></label>
          <PasswordField label="Mật khẩu hiện tại" value={password} onChange={setPassword} />
          <div className="actions">
            <button className="btn" disabled={busy || !password || !email.trim() || email.trim().toLowerCase() === user.email}>Lưu email</button>
            {user.email && <button type="button" className="btn ghost danger" disabled={busy || !password} onClick={() => save('')}>Gỡ email</button>}
            {user.email && <button type="button" className="btn ghost" onClick={() => { setOpen(false); setEmail(user.email ?? ''); setPassword('') }}>Hủy</button>}
          </div>
        </form>
      )}
    </section>
  )
}

function Security() {
  const { user, setUser } = useSession()
  const [pw, setPw] = useState({ current: '', next: '', confirm: '' })
  const change = useAction(), others = useAction()
  return (
    <section className="card">
      <h3>Mật khẩu và đăng nhập</h3>
      <details className="setting-more">
        <summary>Đổi mật khẩu</summary>
        <form className="stack" onSubmit={e => {
          e.preventDefault()
          if (pw.next !== pw.confirm) { change.fail('Hai lần nhập mật khẩu mới chưa khớp.'); return }
          change.run(async () => { setUser(await authApi.changePassword(pw.current, pw.next)); setPw({ current: '', next: '', confirm: '' }); return 'Đã đổi mật khẩu. Các thiết bị khác đã bị đăng xuất.' })
        }}>
          <input type="text" autoComplete="username" value={user.username} readOnly hidden />
          <PasswordField label="Mật khẩu hiện tại" value={pw.current} onChange={current => setPw({ ...pw, current })} />
          <PasswordField label="Mật khẩu mới" fresh value={pw.next} onChange={next => setPw({ ...pw, next })} />
          <PasswordField label="Nhập lại mật khẩu mới" fresh quiet value={pw.confirm} onChange={confirm => setPw({ ...pw, confirm })} />
          {change.note}
          <div><button className="btn" disabled={change.busy || !pw.current || !pw.next}>Đổi mật khẩu</button></div>
        </form>
      </details>
      <div className="setting wrap">
        <span>Đăng xuất thiết bị khác<small className="desc">Dùng khi quên đăng xuất ở máy lạ. Thiết bị này vẫn đăng nhập.</small></span>
        <button className="btn ghost" disabled={others.busy} onClick={() => others.run(async () => { await authApi.logoutOthers(); return 'Đã đăng xuất mọi thiết bị khác.' })}>Đăng xuất hết</button>
      </div>
      {others.note}
    </section>
  )
}

function Danger() {
  const { user } = useSession()
  const [password, setPassword] = useState('')
  const { busy, run, note } = useAction()
  return (
    <section className="card danger-zone">
      <details className="danger-text">
        <summary>Xóa tài khoản</summary>
        <form className="stack" onSubmit={e => {
          e.preventDefault()
          if (!confirm('Xóa vĩnh viễn tài khoản cùng toàn bộ tiến độ, ghi chú và kết quả test? Không thể hoàn tác.')) return
          run(async () => { await authApi.deleteAccount(password); location.assign('/'); return '' })
        }}>
          <p className="muted small">Toàn bộ dữ liệu học, ảnh và điểm xếp hạng của bạn bị xóa vĩnh viễn. Nên tải bản sao lưu ở trang Cài đặt trước.{user.isAdmin && ' Nếu bạn là quản trị viên duy nhất, người đăng ký sớm nhất còn lại sẽ thành quản trị viên.'}</p>
          <PasswordField label="Nhập mật khẩu để xác nhận" value={password} onChange={setPassword} />
          {note}
          <div><button className="btn ghost danger" disabled={busy || !password}>Xóa tài khoản</button></div>
        </form>
      </details>
    </section>
  )
}
