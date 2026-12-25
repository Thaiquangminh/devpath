import { Miu } from '../../components/Miu'
import { gears } from '../../components/miuGear'
import { useEffect, useState } from 'react'
import { api, urls } from '../../lib/api'
import { Strength, useSession } from '../../app/auth'
import { setPrefs, themeName, usePrefs, type Prefs } from '../../lib/prefs'
import { Page, useLoad, useTitle } from '../../components/ui'

interface InstallEvent extends Event { prompt(): Promise<void>; userChoice: Promise<{ outcome: string }> }

/** Chrome/Edge cho cài app qua sự kiện beforeinstallprompt; trình duyệt khác thì null. */
function useInstall() {
  const [event, setEvent] = useState<InstallEvent | null>(null)
  const [installed, setInstalled] = useState(matchMedia('(display-mode: standalone)').matches)
  useEffect(() => {
    const before = (e: Event) => { e.preventDefault(); setEvent(e as InstallEvent) }
    const done = () => { setInstalled(true); setEvent(null) }
    addEventListener('beforeinstallprompt', before); addEventListener('appinstalled', done)
    return () => { removeEventListener('beforeinstallprompt', before); removeEventListener('appinstalled', done) }
  }, [])
  return { installed, install: event && (async () => { await event.prompt(); await event.userChoice; setEvent(null) }) }
}

export default function Settings() {
  const { installed, install } = useInstall()
  useTitle('Cài đặt')
  const prefs = usePrefs()
  const { data: topics, reload } = useLoad(api.topics, [], urls.topics)
  const [message, setMessage] = useState<{ ok: boolean; text: string }>()
  const [busy, setBusy] = useState(false)
  const [resetId, setResetId] = useState('')
  const ready = topics?.filter(t => t.status === 'ready') ?? []

  async function restore(file?: File) {
    if (!file) return
    setMessage(undefined)
    let data: { app?: string; exportedAt?: string; progress?: unknown[] }
    try { data = JSON.parse(await file.text()) } catch { setMessage({ ok: false, text: 'File không phải JSON.' }); return }
    if (data?.app !== 'devpath') { setMessage({ ok: false, text: 'File không phải bản sao lưu của Miu.' }); return }
    const when = data.exportedAt ? new Date(data.exportedAt).toLocaleString('vi-VN') : 'không rõ ngày'
    if (!confirm(`Khôi phục bản sao lưu lúc ${when}?\nToàn bộ tiến độ, ghi chú, kết quả test và dữ liệu tiếng Anh hiện tại sẽ bị THAY bằng bản này.`)) return
    setBusy(true)
    try { const r = await api.restore(data); setMessage({ ok: true, text: `Đã khôi phục ${r.rows} mục.` }); reload() }
    catch (e) { setMessage({ ok: false, text: (e as Error).message }) }
    finally { setBusy(false) }
  }

  async function reset() {
    const t = ready.find(x => x.id === resetId)
    if (!t || !confirm(`Xóa toàn bộ tiến độ, ghi chú và kết quả test của "${t.title}"?\nBài học vẫn giữ nguyên. Nên tải bản sao lưu trước.`)) return
    setBusy(true)
    try { await api.resetTopic(t.id); setMessage({ ok: true, text: `Đã xóa tiến độ của "${t.title}". Bạn có thể học lại từ đầu.` }); setResetId(''); reload() }
    catch (e) { setMessage({ ok: false, text: (e as Error).message }) }
    finally { setBusy(false) }
  }

  return (
    <Page>
      <h1>Cài đặt</h1>
      {message && <p className={`callout ${message.ok ? 'ok' : 'bad'}`} role={message.ok ? 'status' : 'alert'}>{message.text}</p>}

      <Account />

      <section className="card">
        <h3>Hiển thị</h3>
        <div className="setting">
          <span>Giao diện</span>
          <div className="seg">
            {(Object.keys(themeName) as Prefs['theme'][]).map(t => (
              <button key={t} aria-pressed={prefs.theme === t} onClick={() => setPrefs({ theme: t })}>{themeName[t]}</button>
            ))}
          </div>
        </div>
        <label className="setting">
          <span>Cỡ chữ bài học <small className="muted">{prefs.fontSize}px</small></span>
          <input type="range" min={14} max={21} value={prefs.fontSize} onChange={e => setPrefs({ fontSize: Number(e.target.value) })} />
        </label>
        <p className="prose preview">Xem trước: <code>SELECT</code> lấy dữ liệu từ bảng. Chữ to dễ đọc lâu hơn.</p>
        <label className="setting">
          <span>Chế độ tập trung<small className="desc">Bài học dàn rộng, ẩn mục lục và ghi chú</small></span>
          <input type="checkbox" className="switch" checked={prefs.wide} onChange={e => setPrefs({ wide: e.target.checked })} />
        </label>
      </section>

      <section className="card">
        <h3>Mục tiêu và âm thanh</h3>
        <label className="setting">
          <span>Lập trình: số việc mỗi ngày<small className="desc">Mỗi lần tick xong lý thuyết, thực hành hoặc nộp test là một việc</small></span>
          <input className="input num" type="number" min={1} max={20} value={prefs.dailyGoal}
            onChange={e => setPrefs({ dailyGoal: Math.max(1, Math.min(20, Number(e.target.value) || 1)) })} />
        </label>
        <label className="setting">
          <span>Tiếng Anh: số lượt luyện mỗi ngày<small className="desc">Ôn một từ, đọc một bài, nghe chép một câu, một lượt nói với AI… mỗi việc là một lượt</small></span>
          <input className="input num" type="number" min={5} max={200} step={5} value={prefs.enGoal}
            onChange={e => setPrefs({ enGoal: Math.max(5, Math.min(200, Number(e.target.value) || 20)) })} />
        </label>
        <label className="setting">
          <span>Âm thanh<small className="desc">Tiếng "ting" khi đúng, tiếng trầm khi sai, nhạc ngắn khi hoàn thành</small></span>
          <input className="switch" type="checkbox" checked={prefs.sound} onChange={e => setPrefs({ sound: e.target.checked })} />
        </label>
        <label className="setting">
          <span>Miu cổ vũ<small className="desc">Miu ló ra khen khi bạn trả lời đúng, động viên khi sai, nhảy mừng khi đúng liền nhiều câu</small></span>
          <input className="switch" type="checkbox" checked={prefs.cheer} onChange={e => setPrefs({ cheer: e.target.checked })} />
        </label>
      </section>

      <Wardrobe />

      <section className="card">
        <h3>Cài app</h3>
        {installed
          ? <p className="muted small">Miu đang chạy như một ứng dụng riêng trên máy bạn. ✓</p>
          : <>
            <p className="muted small">Cài Miu thành ứng dụng riêng: mở nhanh từ màn hình chính hoặc Dock, có cửa sổ riêng, không thanh địa chỉ.</p>
            <div className="actions" style={{ marginTop: 12 }}>
              {install ? <button className="btn" onClick={install}>Cài Miu</button>
                : <small className="muted">Trình duyệt này chưa cho cài trực tiếp. Trên Chrome/Edge: biểu tượng cài đặt ở thanh địa chỉ. Trên Safari (iPhone): Chia sẻ → Thêm vào MH chính.</small>}
            </div>
          </>}
      </section>

      <section className="card">
        <h3>Sao lưu dữ liệu học</h3>
        <p className="muted small">Gồm tiến độ, ghi chú, đánh dấu, kết quả test, lịch ôn câu hỏi, thi thử, thẻ ghi nhớ, đoạn tô sáng, lịch học và cả phần tiếng Anh (từ vựng, điểm luyện tập, thi thử, TOEIC). Không gồm nội dung bài học.</p>
        <div className="actions" style={{ marginTop: 12 }}>
          <a className="btn" href={api.backupUrl} download>Tải bản sao lưu (.json)</a>
          <label className="btn ghost file-btn">{busy ? 'Đang xử lý…' : 'Khôi phục từ file…'}
            <input type="file" accept=".json,application/json" disabled={busy} onChange={e => { restore(e.target.files?.[0]); e.target.value = '' }} />
          </label>
        </div>
      </section>

      <section className="card danger-zone">
        <h3>Học lại từ đầu</h3>
        <p className="muted small">Xóa tiến độ, ghi chú và kết quả test của một chủ đề. Không xóa bài học.</p>
        <div className="actions" style={{ marginTop: 12 }}>
          <select value={resetId} onChange={e => setResetId(e.target.value)} style={{ width: 'auto', flex: 1, maxWidth: 420 }} aria-label="Chủ đề">
            <option value="">Chọn chủ đề…</option>
            {ready.map(t => <option key={t.id} value={t.id}>{t.title} ({t.done}/{t.total})</option>)}
          </select>
          <button className="btn ghost danger" disabled={!resetId || busy} onClick={reset}>Xóa tiến độ</button>
        </div>
      </section>

    </Page>
  )
}

function Account() {
  const { user, setUser, logout } = useSession()
  const [name, setName] = useState(user.displayName)
  const [pw, setPw] = useState({ current: '', next: '', confirm: '' })
  const [del, setDel] = useState('')
  const [msg, setMsg] = useState<{ where: string; ok: boolean; text: string }>()
  const [busy, setBusy] = useState('')

  async function run(where: string, action: () => Promise<string>) {
    setBusy(where); setMsg(undefined)
    try { setMsg({ where, ok: true, text: await action() }) }
    catch (e) { setMsg({ where, ok: false, text: (e as Error).message }) }
    finally { setBusy('') }
  }
  const note = (where: string) => msg?.where === where &&
    <p className={`callout ${msg.ok ? 'ok' : 'bad'}`} role={msg.ok ? 'status' : 'alert'}>{msg.text}</p>

  return (
    <section className="card">
      <h3>Tài khoản</h3>
      <div className="account-head">
        <span className="avatar round big" aria-hidden>{user.displayName.split(' ').map(w => w[0]).slice(-2).join('').toUpperCase()}</span>
        <span className="grow"><b>{user.displayName}</b><small className="muted">@{user.username} · {user.isAdmin ? 'Quản trị viên' : 'Người học'} · tham gia {new Date(user.createdAt).toLocaleDateString('vi-VN')}</small></span>
        <button className="btn ghost" onClick={logout}>Đăng xuất</button>
      </div>

      <form className="setting" onSubmit={e => { e.preventDefault(); run('name', async () => { setUser(await api.updateProfile(name)); return 'Đã đổi tên hiển thị.' }) }}>
        <span>Tên hiển thị<small className="desc">Hiện trên bảng xếp hạng</small></span>
        <span className="inline-form">
          <input className="input" value={name} maxLength={50} onChange={e => setName(e.target.value)} aria-label="Tên hiển thị" />
          <button className="btn ghost" disabled={busy === 'name' || !name.trim() || name.trim() === user.displayName}>Lưu</button>
        </span>
      </form>
      {note('name')}

      <details className="setting-more">
        <summary>Đổi mật khẩu</summary>
        <form className="stack" onSubmit={e => {
          e.preventDefault()
          if (pw.next !== pw.confirm) { setMsg({ where: 'pw', ok: false, text: 'Hai lần nhập mật khẩu mới chưa khớp.' }); return }
          run('pw', async () => { setUser(await api.changePassword(pw.current, pw.next)); setPw({ current: '', next: '', confirm: '' }); return 'Đã đổi mật khẩu. Các thiết bị khác đã bị đăng xuất.' })
        }}>
          <input type="text" autoComplete="username" value={user.username} readOnly hidden />
          <label className="field">Mật khẩu hiện tại<input className="input" type="password" autoComplete="current-password" value={pw.current} onChange={e => setPw({ ...pw, current: e.target.value })} /></label>
          <label className="field">Mật khẩu mới<input className="input" type="password" autoComplete="new-password" value={pw.next} onChange={e => setPw({ ...pw, next: e.target.value })} /><Strength password={pw.next} /></label>
          <label className="field">Nhập lại mật khẩu mới<input className="input" type="password" autoComplete="new-password" value={pw.confirm} onChange={e => setPw({ ...pw, confirm: e.target.value })} /></label>
          <div><button className="btn" disabled={busy === 'pw' || !pw.current || !pw.next}>Đổi mật khẩu</button></div>
        </form>
        {note('pw')}
      </details>

      <details className="setting-more danger-text">
        <summary>Xóa tài khoản</summary>
        <form className="stack" onSubmit={e => {
          e.preventDefault()
          if (!confirm('Xóa vĩnh viễn tài khoản cùng toàn bộ tiến độ, ghi chú và kết quả test? Không thể hoàn tác.')) return
          run('del', async () => { await api.deleteAccount(del); location.reload(); return '' })
        }}>
          <p className="muted small">Toàn bộ dữ liệu học của bạn bị xóa vĩnh viễn. Nên tải bản sao lưu bên dưới trước.{user.isAdmin && ' Nếu bạn là quản trị viên duy nhất, người đăng ký sớm nhất còn lại sẽ thành quản trị viên.'}</p>
          <label className="field">Nhập mật khẩu để xác nhận<input className="input" type="password" autoComplete="current-password" value={del} onChange={e => setDel(e.target.value)} /></label>
          <div><button className="btn ghost danger" disabled={busy === 'del' || !del}>Xóa tài khoản</button></div>
        </form>
        {note('del')}
      </details>
    </section>
  )
}

/** Tủ đồ của Miu: phụ kiện mở theo chuỗi ngày học dài nhất; chọn món Miu đeo ở mọi nơi trong app. */
function Wardrobe() {
  const { miuWear, miuBest } = usePrefs()
  return (
    <section className="card">
      <h3>Tủ đồ của Miu</h3>
      <p className="muted small">Học liên tiếp nhiều ngày (môn nào cũng được) để mở đồ mới cho Miu. Chuỗi dài nhất của bạn: {miuBest} ngày.</p>
      <div className="wardrobe">
        <button className={`gear-item ${miuWear === '' ? 'on' : ''}`} onClick={() => setPrefs({ miuWear: '' })} aria-pressed={miuWear === ''}>
          <Miu head size={64} gear="" /><b>Không đeo</b><small>Miu nguyên bản</small>
        </button>
        {gears.map(g => {
          const open = miuBest >= g.days
          return (
            <button key={g.id} className={`gear-item ${miuWear === g.id ? 'on' : ''} ${open ? '' : 'locked'}`} disabled={!open}
              onClick={() => setPrefs({ miuWear: g.id })} aria-pressed={miuWear === g.id}>
              <Miu head={g.id !== 'scarf'} size={64} gear={g.id} mood={open ? 'idle' : 'sleep'} />
              <b>{g.name}</b><small>{open ? (miuWear === g.id ? 'Đang đeo' : 'Bấm để đeo') : `Học liên tiếp ${g.days} ngày`}</small>
            </button>
          )
        })}
      </div>
    </section>
  )
}
