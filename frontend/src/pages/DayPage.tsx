import { useEffect, useRef, useState } from 'react'
import { AnimatePresence, motion } from 'framer-motion'
import { Link, useNavigate, useParams } from 'react-router-dom'
import { api, nodePath, type DayResponse, type Lab } from '../api'
import { Markdown, Sql } from '../markdown'
import { Failed, Loading, Page, useLoad } from '../ui'

const tabs = [['theory', 'Lý thuyết'], ['practice', 'Thực hành']] as const

export default function DayPage() {
  const { topic = '', day = '' } = useParams()
  const { data, error } = useLoad(() => api.day(topic, day), [topic, day])
  if (error) return <Failed error={error} back={`/t/${topic}`} />
  if (!data) return <Loading />
  return <Lesson topic={topic} data={data} />
}

function Lesson({ topic, data }: { topic: string; data: DayResponse }) {
  const { day } = data
  const [tab, setTab] = useState<'theory' | 'practice'>('theory')
  const [done, setDone] = useState({ theory: data.progress.theory, practice: data.progress.practice })
  const [note, setNote] = useState(data.progress.note)
  const [message, setMessage] = useState('')
  const navigate = useNavigate()
  const complete = data.node.status === 'done' || (done.theory && done.practice)

  async function save(body: { theory?: boolean; practice?: boolean; note?: string }) {
    try { await api.saveProgress(topic, day.number, body); setMessage('Đã lưu'); return true }
    catch (e) { setMessage((e as Error).message); return false }
  }
  // Tự lưu ghi chú: sau 1 giây ngừng gõ, và khi rời trang
  const latest = useRef(note)
  const saved = useRef(data.progress.note)
  latest.current = note
  async function flushNote() {
    const value = latest.current
    if (value === saved.current) return
    const previous = saved.current
    saved.current = value
    if (!(await save({ note: value }))) saved.current = previous
  }
  useEffect(() => {
    const timer = setTimeout(flushNote, 1000)
    return () => clearTimeout(timer)
  }, [note]) // eslint-disable-line
  useEffect(() => {
    const flush = () => { flushNote() }
    window.addEventListener('pagehide', flush)
    return () => { window.removeEventListener('pagehide', flush); flush() }
  }, []) // eslint-disable-line

  async function toggle(key: 'theory' | 'practice') {
    const value = !done[key]
    if (!(await save({ [key]: value }))) return
    setDone(d => ({ ...d, [key]: value }))
    if (key === 'theory' && value && !done.practice) { setTab('practice'); window.scrollTo({ top: 0, behavior: 'smooth' }) }
  }

  return (
    <Page>
      <Link to={`/t/${topic}`} className="back">← Lộ trình</Link>
      <span className="eyebrow">Tuần {data.node.week} · Ngày {day.number}</span>
      <h1>{day.title}</h1>
      <p className="muted">{day.goal}</p>

      <div className="tabs" role="tablist">
        {tabs.map(([id, label]) => (
          <button key={id} role="tab" aria-selected={tab === id} onClick={() => setTab(id)}>
            {tab === id && <motion.span layoutId="tab" className="tab-bg" />}
            <span>{label} {done[id] && '✓'}</span>
          </button>
        ))}
      </div>

      <motion.div key={tab} initial={{ opacity: 0, y: 10 }} animate={{ opacity: 1, y: 0 }}>
        {tab === 'theory' ? (
          <article className="card read"><Markdown text={day.theory} /></article>
        ) : (
          <>
            <article className="card read">
              <h2>Bài tập</h2>
              <Markdown text={day.exercise} />
              <p className="callout"><b>Đầu ra cần có:</b> {day.output}</p>
              <Reveal label="đáp án"><Markdown text={day.answer} /></Reveal>
            </article>
            {day.labs.map(lab => <LabCard key={lab.id} lab={lab} day={day.number} />)}
          </>
        )}
      </motion.div>

      <label className="check"><input type="checkbox" checked={done[tab]} onChange={() => toggle(tab)} />
        <span>{tab === 'theory' ? 'Mình đã đọc và hiểu lý thuyết' : 'Mình đã làm xong bài thực hành'}</span></label>

      <label className="note">Ghi chú của bạn
        <textarea value={note} maxLength={5000} onChange={e => setNote(e.target.value)} onBlur={flushNote} placeholder="Điều chưa rõ, lỗi đã gặp..." />
      </label>
      <p className="muted small" aria-live="polite">{message}</p>

      <AnimatePresence>
        {complete && data.next && (
          <motion.div className="card next unlocked" initial={{ opacity: 0, y: 20, scale: .96 }} animate={{ opacity: 1, y: 0, scale: 1 }} exit={{ opacity: 0 }} transition={{ type: 'spring' }}>
            <div><span className="eyebrow">Đã mở khóa 🎉</span><h3>{data.next.title}</h3></div>
            <button className="btn" onClick={() => navigate(nodePath(topic, data.next!))}>Đi tiếp →</button>
          </motion.div>
        )}
      </AnimatePresence>
    </Page>
  )
}

function Reveal({ label, children }: { label: string; children: React.ReactNode }) {
  const [open, setOpen] = useState(false)
  return (
    <div>
      <button className="btn ghost" onClick={() => setOpen(!open)} aria-expanded={open}>{open ? 'Ẩn' : 'Xem'} {label}</button>
      <AnimatePresence>{open && <motion.div className="answer" initial={{ opacity: 0, height: 0 }} animate={{ opacity: 1, height: 'auto' }} exit={{ opacity: 0, height: 0 }}>{children}</motion.div>}</AnimatePresence>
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
    <article className="card read">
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
