import { useEffect, useState } from 'react'
import { Link } from 'react-router-dom'
import { backupApi } from '@/api/backup'
import { topicsApi } from '@/api/topics'
import { urls } from '@/api/urls'
import { gears, Miu } from '@/components/miu'
import { Avatar, Page } from '@/components/ui'
import { useLoad } from '@/hooks/useLoad'
import { useTitle } from '@/hooks/useTitle'
import { type Prefs, setPrefs, themeName, usePrefs } from '@/lib/prefs'
import { useSession } from '@/lib/session'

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
  const { data: topics, reload } = useLoad(topicsApi.list, [], urls.topics)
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
    try { const r = await backupApi.restore(data); setMessage({ ok: true, text: `Đã khôi phục ${r.rows} mục.` }); reload() }
    catch (e) { setMessage({ ok: false, text: (e as Error).message }) }
    finally { setBusy(false) }
  }

  async function reset() {
    const t = ready.find(x => x.id === resetId)
    if (!t || !confirm(`Xóa toàn bộ tiến độ, ghi chú và kết quả test của "${t.title}"?\nBài học vẫn giữ nguyên. Nên tải bản sao lưu trước.`)) return
    setBusy(true)
    try { await topicsApi.reset(t.id); setMessage({ ok: true, text: `Đã xóa tiến độ của "${t.title}". Bạn có thể học lại từ đầu.` }); setResetId(''); reload() }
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
          <a className="btn" href={backupApi.url} download>Tải bản sao lưu (.json)</a>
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

/** Lối vào trang hồ sơ: tên, ảnh, email, mật khẩu nằm ở đó. */
function Account() {
  const { user, logout } = useSession()
  return (
    <section className="card account-card">
      <Avatar id={user.id} name={user.displayName} version={user.avatar} size={52} />
      <span className="grow"><b>{user.displayName}</b><small className="muted">Ảnh, email, mật khẩu nằm ở trang hồ sơ</small></span>
      <div className="actions"><Link className="btn" to="/profile">Mở hồ sơ</Link><button className="btn ghost" onClick={logout}>Đăng xuất</button></div>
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
