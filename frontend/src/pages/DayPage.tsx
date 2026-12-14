import { useEffect, useMemo, useRef, useState } from 'react'
import { Link, useNavigate, useParams } from 'react-router-dom'
import { api, nodePath, urls, type DayResponse, type Lab } from '../api'
import { Html, Markdown, render, Sql } from '../markdown'
import { Failed, Loading, Page, useLoad } from '../ui'

const tabs = [['theory', 'Lý thuyết'], ['practice', 'Thực hành']] as const

export default function DayPage() {
  const { topic = '', day = '' } = useParams()
  const { data, error } = useLoad(() => api.day(topic, day), [topic, day], urls.day(topic, day))
  if (error) return <Failed error={error} back={`/t/${topic}`} />
  if (!data) return <Loading />
  return <Lesson topic={topic} data={data} />
}

function Lesson({ topic, data }: { topic: string; data: DayResponse }) {
  const { day } = data
  const [tab, setTab] = useState<'theory' | 'practice'>('theory')
  const [done, setDone] = useState({ theory: data.progress.theory, practice: data.progress.practice })
  const [error, setError] = useState('')
  const navigate = useNavigate()
  const active = useActiveHeading(tab)
  const hasPractice = !!day.exercise.trim() || day.labs.length > 0
  const complete = data.node.status === 'done' || (done.theory && (done.practice || !hasPractice))
  const theory = useMemo(() => render(day.theory), [day.theory])
  const goTo = (id: string) => { setTab('theory'); requestAnimationFrame(() => document.getElementById(id)?.scrollIntoView({ behavior: 'smooth' })) }

  async function toggle(key: 'theory' | 'practice') {
    const value = !done[key]
    try { await api.saveProgress(topic, day.number, { [key]: value }); setError('') }
    catch (e) { setError((e as Error).message); return }
    setDone(d => ({ ...d, [key]: value }))
    if (key === 'theory' && value && !done.practice && hasPractice) { setTab('practice'); window.scrollTo({ top: 0, behavior: 'smooth' }) }
  }

  return (
    <Page wide>
      <div className="reading" aria-hidden />
      <div className="lesson">
        <div className="lesson-body">
          <p className="back"><Link to={`/t/${topic}`}>Lộ trình</Link> / Tuần {data.node.week} / Ngày {day.number}</p>
          <h1>{day.title}</h1>
          <p className="muted">{day.goal}</p>

          <div className={hasPractice ? 'tabs' : 'tabs none'} role="tablist" data-tab={tab}>
            {hasPractice && tabs.map(([id, name]) => (
              <button key={id} role="tab" aria-selected={tab === id} onClick={() => setTab(id)}>{name}{done[id] && <b aria-label="đã xong">✓</b>}</button>
            ))}
            <span className="slider" aria-hidden />
          </div>

          <div key={tab} className="fade">
            {tab === 'theory' ? (
              <article><Html html={theory.html} /></article>
            ) : (
              <>
                <article>
                  <Markdown text={day.exercise} />
                  {day.output && <p className="callout"><b>Đầu ra cần có:</b> {day.output}</p>}
                  {day.answer.trim() && <Reveal label="đáp án"><Markdown text={day.answer} /></Reveal>}
                </article>
                {day.labs.map(lab => <LabCard key={lab.id} lab={lab} day={day.number} />)}
              </>
            )}
          </div>

          <div className="finish">
            <label className="check"><input type="checkbox" checked={done[tab]} onChange={() => toggle(tab)} />
              <span>{tab === 'theory' ? 'Mình đã đọc và hiểu lý thuyết' : 'Mình đã làm xong bài thực hành'}</span></label>
            <div className="pager">
              {day.number > 1 ? <Link className="link" to={`/t/${topic}/day/${day.number - 1}`}>Bài trước</Link> : <span />}
              {complete && data.next && <button className="btn fade" onClick={() => navigate(nodePath(topic, data.next!))}>Bài tiếp theo</button>}
            </div>
          </div>
        </div>

        <aside className="side">
          {tab === 'theory' && theory.headings.length > 1 && (
            <nav className="toc" aria-label="Mục lục">
              {theory.headings.map(h => <button key={h.id} className={`l${h.level} ${active === h.id ? 'on' : ''}`} onClick={() => goTo(h.id)}>{h.text}</button>)}
            </nav>
          )}
          <Note topic={topic} day={day.number} initial={data.progress.note} />
          {error && <p className="callout bad" role="alert">{error}</p>}
        </aside>
      </div>
    </Page>
  )
}

// Tự lưu ghi chú: sau 1 giây ngừng gõ, và khi rời trang. Tách riêng để mỗi phím gõ chỉ vẽ lại ô này.
function Note({ topic, day, initial }: { topic: string; day: number; initial: string }) {
  const [note, setNote] = useState(initial)
  const [message, setMessage] = useState('')
  const latest = useRef(note)
  const saved = useRef(initial)
  latest.current = note
  async function flush() {
    const value = latest.current
    if (value === saved.current) return
    const previous = saved.current
    saved.current = value
    try { await api.saveProgress(topic, day, { note: value }); setMessage('Đã lưu') }
    catch (e) { saved.current = previous; setMessage((e as Error).message) }
  }
  useEffect(() => {
    const timer = setTimeout(flush, 1000)
    return () => clearTimeout(timer)
  }, [note]) // eslint-disable-line
  useEffect(() => {
    const leave = () => { flush() }
    window.addEventListener('pagehide', leave)
    return () => { window.removeEventListener('pagehide', leave); leave() }
  }, []) // eslint-disable-line
  return (
    <>
      <label className="note">Ghi chú
        <textarea value={note} maxLength={5000} onChange={e => setNote(e.target.value)} onBlur={flush} placeholder="Điều chưa rõ, lỗi đã gặp..." />
      </label>
      <p className="muted small" aria-live="polite">{message}</p>
    </>
  )
}

// Mục đang đọc trong mục lục
function useActiveHeading(deps: unknown) {
  const [active, setActive] = useState('')
  useEffect(() => {
    const seen = new IntersectionObserver(entries => {
      const hit = entries.find(e => e.isIntersecting)
      if (hit) setActive(hit.target.id)
    }, { rootMargin: '-80px 0px -65% 0px' })
    document.querySelectorAll('.prose [id^=muc-]').forEach(h => seen.observe(h))
    return () => seen.disconnect()
  }, [deps])
  return active
}

function Reveal({ label, children }: { label: string; children: React.ReactNode }) {
  const [open, setOpen] = useState(false)
  return (
    <div>
      <button className="btn ghost" onClick={() => setOpen(!open)} aria-expanded={open}>{open ? 'Ẩn' : 'Xem'} {label}</button>
      {open && <div className="answer fade">{children}</div>}
    </div>
  )
}

function LabCard({ lab, day }: { lab: Lab; day: number }) {
  const [view, setView] = useState<'' | 'task' | 'answer'>('')
  const [copied, setCopied] = useState(false)
  const code = view === 'answer' ? lab.answer : lab.task
  function download() {
    const a = document.createElement('a')
    a.href = URL.createObjectURL(new Blob([code], { type: 'text/plain' }))
    a.download = `ngay-${day}-${lab.id}-${view === 'answer' ? 'dap-an' : 'de'}.sql`
    a.click(); URL.revokeObjectURL(a.href)
  }
  return (
    <article className="lab">
      <h2>{lab.title}</h2>
      <div className="actions">
        <button className="btn ghost" aria-pressed={view === 'task'} onClick={() => { setView(view === 'task' ? '' : 'task'); setCopied(false) }}>Đề bài</button>
        <button className="btn ghost" aria-pressed={view === 'answer'} onClick={() => { setView(view === 'answer' ? '' : 'answer'); setCopied(false) }}>Đáp án</button>
        {view && <><button className="btn ghost" onClick={() => navigator.clipboard.writeText(code).then(() => setCopied(true))}>{copied ? 'Đã chép ✓' : 'Chép'}</button><button className="btn ghost" onClick={download}>Tải .sql</button></>}
      </div>
      {view && <Sql code={code} />}
    </article>
  )
}
