import { lazy, Suspense, useEffect, useMemo, useRef, useState } from 'react'
import { Link, useNavigate, useParams } from 'react-router-dom'
import { aiApi } from '@/api/ai'
import { type HighlightMark, highlightsApi } from '@/api/highlights'
import { type DayResponse, type Lab, lessonsApi } from '@/api/lessons'
import { urls } from '@/api/urls'
import { confetti, toast } from '@/components/effects'
import { Html, Markdown, render, Sql } from '@/components/markdown'
import { Failed, Icon, Loading, Page } from '@/components/ui'
import { Comments } from '@/features/tech/lessons/components/Comments'
import { Grader } from '@/features/tech/lessons/components/Grader'
import { SelectionTools } from '@/features/tech/lessons/components/SelectionTools'
import { useKeys } from '@/hooks/useKeys'
import { useLoad } from '@/hooks/useLoad'
import { useTitle } from '@/hooks/useTitle'
import { readOwn, removeOwn, writeOwn } from '@/lib/own'
import { setPrefs, usePrefs } from '@/lib/prefs'
import { readableText, speechSupported, useSpeech } from '@/lib/speech'
import { saveFile } from '@/utils/file'
import { nodePath } from '@/utils/node'

/** Tải khi cần: phần lớn bài không dùng SQL. */
const SqlBox = lazy(() => import('@/features/tech/sql-lab/SqlBox'))

const tabs = [['theory', 'Lý thuyết'], ['practice', 'Thực hành']] as const

export default function DayPage() {
  const { topic = '', day = '' } = useParams()
  const { data, error } = useLoad(() => lessonsApi.get(topic, day), [topic, day], urls.day(topic, day))
  if (error) return <Failed error={error} back={`/t/${topic}`} />
  if (!data) return <Loading />
  return <Lesson topic={topic} data={data} />
}

function Lesson({ topic, data }: { topic: string; data: DayResponse }) {
  const { day } = data
  const [tab, setTab] = useState<'theory' | 'practice'>('theory')
  const [done, setDone] = useState({ theory: data.progress.theory, practice: data.progress.practice })
  const [error, setError] = useState('')
  const [starred, setStarred] = useState(data.progress.bookmarked)
  const { wide } = usePrefs()
  const { data: ai } = useLoad(aiApi.status, [])
  const [marks, setMarks] = useState<HighlightMark[]>([])
  const articleRef = useRef<HTMLElement>(null)
  useEffect(() => { highlightsApi.list(topic, day.number).then(setMarks, () => {}) }, [topic, day.number])
  const navigate = useNavigate()
  useTitle(`Ngày ${day.number}. ${day.title}`)
  const active = useActiveHeading(tab)
  const hasPractice = !!day.exercise.trim() || day.labs.length > 0
  const complete = data.node.status === 'done' || (done.theory && (done.practice || !hasPractice))
  const theory = useMemo(() => render(day.theory), [day.theory])
  const hasSql = day.labs.length > 0 || /```sql/i.test(day.theory + day.exercise)
  const [trySql, setTrySql] = useState(false)
  // Khoảng 200 từ mỗi phút, tính cả đề bài
  const minutes = useMemo(() => Math.max(1, Math.round(`${day.theory} ${day.exercise}`.split(/\s+/).length / 200)), [day.theory, day.exercise])
  const goTo = (id: string) => { setTab('theory'); requestAnimationFrame(() => document.getElementById(id)?.scrollIntoView({ behavior: 'smooth' })) }

  async function toggle(key: 'theory' | 'practice') {
    const value = !done[key]
    try { await lessonsApi.saveProgress(topic, day.number, { [key]: value }); setError('') }
    catch (e) { setError((e as Error).message); return }
    setDone(d => ({ ...d, [key]: value }))
    const nowDone = { ...done, [key]: value }
    if (value && !complete && nowDone.theory && (nowDone.practice || !hasPractice)) { confetti(); toast('Xong bài hôm nay!', day.title, '🎉') }
    if (key === 'theory' && value && !done.practice && hasPractice) { setTab('practice'); window.scrollTo({ top: 0, behavior: 'smooth' }) }
  }

  async function star() {
    const value = !starred
    setStarred(value)
    try { await lessonsApi.saveProgress(topic, day.number, { bookmarked: value }); setError('') }
    catch (e) { setStarred(!value); setError((e as Error).message) }
  }

  const speech = useSpeech()
  useResume(`${topic}/${day.number}`, [tab])
  const spoken = () => readableText(tab === 'theory' ? theory.html : render(`${day.exercise}\n\n${day.output ? `Đầu ra cần có: ${day.output}` : ''}`).html)
  const listen = () => {
    if (speech.state === 'playing') speech.pause()
    else if (speech.state === 'paused') speech.resume()
    else {
      if (!speech.hasVietnamese()) toast('Máy chưa có giọng tiếng Việt', 'Sẽ đọc bằng giọng mặc định, có thể nghe sai dấu. Cài giọng tiếng Việt trong cài đặt hệ điều hành.', '🔈')
      speech.play(spoken())
    }
  }
  const faster = () => { const r = speech.rate >= 1.6 ? 0.8 : Math.round((speech.rate + 0.2) * 10) / 10; speech.setRate(r); speech.play(spoken(), r) }

  const prev = day.number > 1 ? `/t/${topic}/day/${day.number - 1}` : ''
  useKeys(e => {
    if (e.key === 'ArrowLeft' && prev) navigate(prev)
    else if (e.key === 'ArrowRight' && complete && data.next) navigate(nodePath(topic, data.next))
    else if (e.key === 't' && hasPractice) setTab(t => t === 'theory' ? 'practice' : 'theory')
    else if (e.key === 'x') toggle(tab)
    else if (e.key === 'b') star()
    else if (e.key === 'f') setPrefs({ wide: !wide })
  })

  return (
    <Page wide>
      <div className="reading" aria-hidden />
      <div className={wide ? 'lesson focus' : 'lesson'}>
        <div className="lesson-body">
          <div className="lesson-top">
            <p className="back grow"><Link to={`/t/${topic}`}>Lộ trình</Link> / Tuần {data.node.week} / Ngày {day.number} · <span title="Thời gian đọc ước tính">~{minutes} phút đọc</span></p>
            {speechSupported && (
              <span className="listen">
                <button className="icon-btn" onClick={listen} aria-pressed={speech.state === 'playing'}
                  title={speech.state === 'playing' ? 'Tạm dừng đọc' : speech.state === 'paused' ? 'Đọc tiếp' : 'Nghe bài học'} aria-label="Nghe bài học">
                  <svg className="icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" aria-hidden>
                    {speech.state === 'playing' ? <path d="M8 5v14M16 5v14" /> : <><path d="M11 5 6 9H3v6h3l5 4Z" /><path d="M15.5 8.5a5 5 0 0 1 0 7M18.5 5.5a9 9 0 0 1 0 13" /></>}
                  </svg>
                </button>
                {speech.state !== 'idle' && <>
                  <button className="icon-btn" onClick={speech.stop} title="Dừng" aria-label="Dừng đọc">■</button>
                  <button className="link small-link" onClick={faster} title="Đổi tốc độ đọc">{speech.rate.toFixed(1)}×</button>
                </>}
              </span>
            )}
            <button className="icon-btn" onClick={() => setPrefs({ wide: !wide })} aria-pressed={wide} title="Chế độ tập trung (phím f)" aria-label="Chế độ tập trung">
              <svg className="icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" aria-hidden>{wide ? <path d="M9 4v5H4M15 4v5h5M9 20v-5H4M15 20v-5h5" /> : <path d="M4 9V4h5M20 9V4h-5M4 15v5h5M20 15v5h-5" />}</svg>
            </button>
            <button className={`star ${starred ? 'on' : ''}`} onClick={star} aria-pressed={starred} title={starred ? 'Bỏ đánh dấu (phím b)' : 'Đánh dấu để xem lại (phím b)'} aria-label="Đánh dấu bài này">
              <Icon name="star" />
            </button>
          </div>
          <h1>{day.title}</h1>
          <p className="muted">{day.goal}</p>
          {tab === 'theory' && theory.headings.length > 1 && (
            <details className="toc-mobile">
              <summary>Mục lục ({theory.headings.length})</summary>
              {theory.headings.map(h => <button key={h.id} className={`l${h.level}`} onClick={e => { (e.currentTarget.parentElement as HTMLDetailsElement).open = false; goTo(h.id) }}>{h.text}</button>)}
            </details>
          )}

          <div className={hasPractice ? 'tabs' : 'tabs none'} role="tablist" data-tab={tab}>
            {hasPractice && tabs.map(([id, name]) => (
              <button key={id} role="tab" aria-selected={tab === id} onClick={() => setTab(id)}>{name}{done[id] && <b aria-label="đã xong">✓</b>}</button>
            ))}
            <span className="slider" aria-hidden />
          </div>

          <div key={tab} className="fade">
            {tab === 'theory' ? (
              <article ref={articleRef}><Html html={theory.html} /></article>
            ) : (
              <>
                <article>
                  <Markdown text={day.exercise} />
                  {day.output && <p className="callout"><b>Đầu ra cần có:</b> {day.output}</p>}
                  {day.answer.trim() && <Reveal label="đáp án"><Markdown text={day.answer} /></Reveal>}
                </article>
                {day.exercise.trim() && <Grader topic={topic} day={day.number} enabled={!!ai?.enabled} />}
                {day.labs.map(lab => <LabCard key={lab.id} lab={lab} topic={topic} day={day.number} />)}
              </>
            )}
          </div>
          {hasSql && <section className="lab sql-try" hidden={tab === 'practice' && day.labs.length > 0} aria-label="Chạy thử SQL">
            <h2>Chạy thử SQL</h2>
            {trySql ? <Suspense fallback={<p className="muted">Đang mở…</p>}><SqlBox storage={`sql:${topic}:${day.number}`} start={'SELECT * FROM customer LIMIT 10;\n'} /></Suspense>
              : <><p className="muted">Mở PostgreSQL ngay trong trình duyệt để thử câu lệnh trong bài.</p><button className="btn ghost" onClick={() => setTrySql(true)}>Mở khung SQL</button></>}
          </section>}

          <div className="finish">
            <label className="check"><input type="checkbox" checked={done[tab]} onChange={() => toggle(tab)} />
              <span>{tab === 'theory' ? 'Mình đã đọc và hiểu lý thuyết' : 'Mình đã làm xong bài thực hành'}</span></label>
            <div className="pager">
              {prev ? <Link className="link" to={prev} title="Phím ←">Bài trước</Link> : <span />}
              {complete && data.next && <button className="btn fade" onClick={() => navigate(nodePath(topic, data.next!))} title="Phím →">Bài tiếp theo</button>}
            </div>
          </div>
          {data.quiz && <section className="lab day-quiz" aria-label="Trắc nghiệm của ngày">
            <div className="grow">
              <h2>Trắc nghiệm ngày {day.number}</h2>
              <p className="muted">{data.quiz.count} câu, đạt từ 70%. {data.quiz.best === null ? 'Làm để biết mình nắm bài tới đâu.' : <>Điểm cao nhất: <b className={data.quiz.passed ? 'good-text' : 'bad-text'}>{data.quiz.best}%</b></>}</p>
            </div>
            <Link className={data.quiz.passed ? 'btn ghost' : 'btn'} to={`/t/${topic}/quiz/day-${day.number}`}>{data.quiz.best === null ? 'Làm trắc nghiệm' : 'Làm lại'}</Link>
          </section>}
          <Comments topic={topic} day={day.number} />
          {tab === 'theory' && <SelectionTools topic={topic} day={day.number} contentKey={`${tab}`} rootRef={articleRef} aiEnabled={!!ai?.enabled} marks={marks} onMarks={setMarks} />}
        </div>

        <aside className="side" hidden={wide}>
          {tab === 'theory' && theory.headings.length > 1 && (
            <nav className="toc" aria-label="Mục lục">
              {theory.headings.map(h => <button key={h.id} className={`l${h.level} ${active === h.id ? 'on' : ''}`} onClick={() => goTo(h.id)}>{h.text}</button>)}
            </nav>
          )}
          <Note topic={topic} day={day.number} title={day.title} initial={data.progress.note} />
          {error && <p className="callout bad" role="alert">{error}</p>}
        </aside>
      </div>
    </Page>
  )
}

// Tự lưu ghi chú: sau 1 giây ngừng gõ, và khi rời trang. Tách riêng để mỗi phím gõ chỉ vẽ lại ô này.
function Note({ topic, day, title, initial }: { topic: string; day: number; title: string; initial: string }) {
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
    try { await lessonsApi.saveProgress(topic, day, { note: value }); setMessage('Đã lưu') }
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
      <div className="note-foot">
        <p className="muted small grow" aria-live="polite">{message}</p>
        {note.trim() && <button className="link small-link" onClick={() => saveFile(`ghi-chu-ngay-${day}.md`, `# Ngày ${day}. ${title}\n\n${note}\n`, 'text/markdown')}>Tải .md</button>}
      </div>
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

function LabCard({ lab, topic, day }: { lab: Lab; topic: string; day: number }) {
  const [run, setRun] = useState(false)
  const [view, setView] = useState<'' | 'task' | 'answer'>('')
  const [copied, setCopied] = useState(false)
  const code = view === 'answer' ? lab.answer : lab.task
  const download = () => saveFile(`ngay-${day}-${lab.id}-${view === 'answer' ? 'dap-an' : 'de'}.sql`, code)
  return (
    <article className="lab">
      <h2>{lab.title}</h2>
      <div className="actions">
        <button className="btn ghost" aria-pressed={view === 'task'} onClick={() => { setView(view === 'task' ? '' : 'task'); setCopied(false) }}>Đề bài</button>
        <button className="btn ghost" aria-pressed={view === 'answer'} onClick={() => { setView(view === 'answer' ? '' : 'answer'); setCopied(false) }}>Đáp án</button>
        <button className="btn ghost" aria-pressed={run} onClick={() => setRun(!run)}>{run ? 'Đóng khung SQL' : 'Làm tại đây'}</button>
        {view && <><button className="btn ghost" onClick={() => navigator.clipboard.writeText(code).then(() => setCopied(true))}>{copied ? 'Đã chép ✓' : 'Chép'}</button><button className="btn ghost" onClick={download}>Tải .sql</button></>}
      </div>
      {run && <Suspense fallback={<p className="muted">Đang mở…</p>}><SqlBox storage={`sql:${topic}:${day}:${lab.id}`} start={lab.task} /></Suspense>}
      {view && <Sql code={code} />}
    </article>
  )
}

/** Nhớ chỗ đang đọc: lần sau mở lại bài thì cuộn về đó (chỉ khi đã đọc xuống đủ xa). */
function useResume(key: string, deps: unknown[]) {
  const storage = `scroll:${key}`
  const first = useRef(true)
  useEffect(() => {
    if (!first.current) { window.scrollTo(0, 0); return }   // đổi tab Lý thuyết/Thực hành thì về đầu
    first.current = false
    const saved = readOwn<number>(storage) ?? 0
    if (saved > 600) {
      requestAnimationFrame(() => {
        window.scrollTo({ top: saved })
        toast('Đã về chỗ bạn đang đọc', undefined, '📖')
      })
    }
  }, deps) // eslint-disable-line
  useEffect(() => {
    let timer = 0
    const onScroll = () => {
      clearTimeout(timer)
      timer = window.setTimeout(() => {
        // Gần cuối trang thì coi như đã đọc xong, lần sau bắt đầu từ đầu
        const atEnd = scrollY + innerHeight > document.documentElement.scrollHeight - 300
        if (atEnd || scrollY < 600) removeOwn(storage)
        else writeOwn(storage, Math.round(scrollY))
      }, 400)
    }
    addEventListener('scroll', onScroll, { passive: true })
    return () => { clearTimeout(timer); removeEventListener('scroll', onScroll) }
  }, [storage])
}
