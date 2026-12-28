import { useCallback, useEffect, useMemo, useRef, useState } from 'react'
import { Link, useParams } from 'react-router-dom'
import { mockApi, type MockOptions, type MockResult, type MockStart } from '@/api/mock'
import { topicsApi } from '@/api/topics'
import { Markdown } from '@/components/markdown'
import { Inline, QuestionText } from '@/components/Question'
import { Bar, Failed, Loading, Page, Result, toneOf } from '@/components/ui'
import { useKeys } from '@/hooks/useKeys'
import { useLoad } from '@/hooks/useLoad'
import { useTitle } from '@/hooks/useTitle'
import { ApiError } from '@/lib/http'
import { readOwn, removeOwn, validAnswers, writeOwn } from '@/lib/own'
import { clock } from '@/utils/clock'
import { ago } from '@/utils/date'
import { shuffle } from '@/utils/random'

/** Bài thi đang làm, tự lưu trong trình duyệt để lỡ đóng trang vẫn làm tiếp được. Đồng hồ vẫn chạy theo giờ thật. */
interface Draft { exam: MockStart; weeks: number[]; count: number; startedAt: number; answers: Record<string, number> }

const draftName = (topic: string) => `mock:${topic}`

function loadDraft(topic: string): Draft | null {
  const d = readOwn<Draft>(draftName(topic))
  if (!d || !Array.isArray(d.exam?.questions) || !d.exam.questions.length || !Array.isArray(d.weeks) || typeof d.startedAt !== 'number') return null
  return { ...d, answers: validAnswers(d.answers, d.exam.questions) }
}

type Stage =
  | { kind: 'setup' }
  | { kind: 'exam' } & Draft
  | { kind: 'result'; result: MockResult; questions: MockStart['questions']; seconds: number }

export default function Mock() {
  const { topic = '' } = useParams()
  const { data, error, reload } = useLoad(() => mockApi.options(topic), [topic])
  const { data: detail } = useLoad(() => topicsApi.get(topic), [topic])
  useTitle(`Thi thử${detail ? ` · ${detail.title}` : ''}`)
  const [stage, setStage] = useState<Stage>({ kind: 'setup' })
  if (error) return <Failed error={error} back={`/t/${topic}`} />
  if (!data) return <Loading />
  return (
    <Page>
      <p className="back"><Link to={`/t/${topic}`}>Lộ trình</Link>{detail && ` / ${detail.title}`}</p>
      {stage.kind === 'setup' && <Setup topic={topic} options={data} onStart={d => setStage({ kind: 'exam', ...d })} />}
      {stage.kind === 'exam' && <Exam topic={topic} stage={stage} onDone={(result, seconds) => { removeOwn(draftName(topic)); setStage({ kind: 'result', result, questions: stage.exam.questions, seconds }); reload() }} onCancel={() => { removeOwn(draftName(topic)); setStage({ kind: 'setup' }); reload() }} />}
      {stage.kind === 'result' && <ResultView topic={topic} stage={stage} onAgain={() => setStage({ kind: 'setup' })} />}
    </Page>
  )
}

function Setup({ topic, options, onStart }: { topic: string; options: MockOptions; onStart: (d: Draft) => void }) {
  const [weeks, setWeeks] = useState<number[]>(options.weeks.map(w => w.number))
  const [count, setCount] = useState(20)
  const [busy, setBusy] = useState(false)
  const [error, setError] = useState('')
  const [draft, setDraft] = useState(() => loadDraft(topic))
  const available = options.weeks.filter(w => weeks.includes(w.number)).reduce((n, w) => n + w.questions, 0)
  const size = Math.min(count, available)

  async function start() {
    setBusy(true); setError('')
    try { onStart({ exam: await mockApi.start(topic, weeks, count), weeks, count, startedAt: Date.now(), answers: {} }) }
    catch (e) { setError((e as Error).message); setBusy(false) }
  }
  if (!options.weeks.length) return (
    <div className="card empty">
      <h1>Thi thử</h1>
      <p className="muted">Hoàn thành tất cả bài của một tuần để thi thử phần đó. Thi thử chỉ lấy câu hỏi của các tuần đã học xong.</p>
      <Link className="btn" to={`/t/${topic}`}>Về lộ trình</Link>
    </div>
  )
  return (
    <>
      <h1>Thi thử</h1>
      <p className="muted">Đề ngẫu nhiên từ các tuần đã học, có đồng hồ đếm ngược. Cuối bài bạn thấy điểm theo từng tuần để biết chỗ còn yếu. Không ảnh hưởng lộ trình; câu sai tự vào lịch ôn tập.</p>
      {draft && (
        <section className="review-banner">
          <span className="review-icon" aria-hidden>📝</span>
          <span className="grow"><b>Bạn đang làm dở một bài thi thử</b><small>Đã làm {Object.keys(draft.answers).length}/{draft.exam.questions.length} câu, bắt đầu {ago(new Date(draft.startedAt).toISOString())}. {Date.now() - draft.startedAt < draft.exam.minutes * 60000 ? 'Đồng hồ vẫn đang chạy.' : 'Đã hết giờ, mở lại là bài tự nộp.'}</small></span>
          <button className="btn" onClick={() => onStart(draft)}>Làm tiếp</button>
          <button className="btn ghost" onClick={() => { removeOwn(draftName(topic)); setDraft(null) }}>Bỏ</button>
        </section>
      )}
      <section className="card">
        <h3>Chọn các tuần</h3>
        <div className="choices">
          {options.weeks.map(w => (
            <label key={w.number} className={`choice ${weeks.includes(w.number) ? 'on' : ''}`}>
              <input type="checkbox" checked={weeks.includes(w.number)} onChange={e => setWeeks(e.target.checked ? [...weeks, w.number] : weeks.filter(x => x !== w.number))} />
              <b>Tuần {w.number}</b><small>{w.title} · {w.questions} câu</small>
            </label>
          ))}
        </div>
        <div className="actions">
          <label className="inline">Số câu
            <select value={count} onChange={e => setCount(Number(e.target.value))} style={{ width: 'auto' }}>{[10, 20, 30, 40, 60].map(n => <option key={n} value={n}>{n}</option>)}</select>
          </label>
          <button className="btn" disabled={busy || !weeks.length} onClick={start}>Bắt đầu ({size} câu, {Math.max(5, Math.ceil(size * 1.5))} phút)</button>
        </div>
        {error && <p className="callout bad" role="alert">{error}</p>}
      </section>
      {options.history.length > 0 && (
        <section className="card">
          <h3>Các lần thi thử gần đây</h3>
          <ul className="plain">
            {options.history.map(h => (
              <li key={h.id} className="row"><b>{Math.round(h.score * 100 / h.total)}%</b><span className="grow">{h.score}/{h.total} câu · {clock(h.seconds)}</span><small className="muted">{ago(h.createdAt)}</small></li>
            ))}
          </ul>
        </section>
      )}
    </>
  )
}

function Exam({ topic, stage, onDone, onCancel }: { topic: string; stage: Extract<Stage, { kind: 'exam' }>; onDone: (r: MockResult, seconds: number) => void; onCancel: () => void }) {
  const { exam, weeks, count, startedAt } = stage
  const total = exam.minutes * 60
  const [left, setLeft] = useState(() => total - Math.floor((Date.now() - startedAt) / 1000))
  const [answers, setAnswers] = useState(stage.answers)   // id câu → vị trí đáp án gốc
  const [at, setAt] = useState(0)
  const [busy, setBusy] = useState(false)
  const [error, setError] = useState('')
  const orders = useMemo(() => exam.questions.map(q => shuffle(q.options.map((_, i) => i))), [exam])
  const [gone, setGone] = useState(false)   // đề đã được nhận ở lần nộp trước (mất mạng lúc chờ trả lời)
  const sent = useRef(false)
  const over = left <= 0
  const q = exam.questions[at]
  const answered = Object.keys(answers).length

  const submit = useCallback(async () => {
    if (sent.current) return
    sent.current = true; setBusy(true); setError('')
    try { onDone(await mockApi.submit(topic, { seed: exam.seed, weeks, count, answers, seconds: Math.round((Date.now() - startedAt) / 1000) }), Math.round((Date.now() - startedAt) / 1000)) }
    catch (e) { sent.current = false; setBusy(false); setError((e as Error).message); setGone(e instanceof ApiError && e.status === 409) }
  }, [topic, exam.seed, weeks, count, answers, startedAt, onDone])

  // Đồng hồ tính theo giờ thật nên vẫn đúng khi tab bị treo; hết giờ tự nộp
  useEffect(() => {
    const tick = () => setLeft(total - Math.floor((Date.now() - startedAt) / 1000))
    const id = setInterval(tick, 500)
    return () => clearInterval(id)
  }, [total, startedAt])
  // Hết giờ thì tự nộp đúng một lần; nộp lỗi thì người học bấm "Nộp lại", không gọi server liên tục
  const autoSent = useRef(false)
  useEffect(() => { if (over && !autoSent.current) { autoSent.current = true; submit() } }, [over, submit])
  useEffect(() => { writeOwn(draftName(topic), { exam, weeks, count, startedAt, answers } satisfies Draft) }, [topic, exam, weeks, count, startedAt, answers])
  useEffect(() => {
    const warn = (e: BeforeUnloadEvent) => { e.preventDefault() }
    addEventListener('beforeunload', warn)
    return () => removeEventListener('beforeunload', warn)
  }, [])

  const pick = (o: number) => { if (!over && !busy) setAnswers(a => ({ ...a, [q.id]: o })) }
  useKeys(e => {
    const k = Number(e.key) - 1
    if (k >= 0 && k < orders[at].length) pick(orders[at][k])
    else if (e.key === 'ArrowRight' && at < exam.questions.length - 1) setAt(at + 1)
    else if (e.key === 'ArrowLeft' && at > 0) setAt(at - 1)
  })

  return (
    <>
      <div className={`exam-bar ${left <= 60 ? 'urgent' : ''}`}>
        <b className="clock" role="timer" aria-label={`Còn ${clock(left)}`}>{clock(left)}</b>
        <span className="grow"><small>Câu {at + 1} / {exam.questions.length} · đã trả lời {answered}</small><Bar value={answered / exam.questions.length} /></span>
      </div>
      <div className="qnav" role="navigation" aria-label="Danh sách câu">
        {exam.questions.map((x, i) => <button key={x.id} className={`${i === at ? 'cur' : ''} ${answers[x.id] !== undefined ? 'done' : ''}`} onClick={() => setAt(i)} aria-label={`Câu ${i + 1}${answers[x.id] !== undefined ? ', đã trả lời' : ''}`}>{i + 1}</button>)}
      </div>
      <fieldset key={q.id} className="question fade">
        <legend className="sr">Câu {at + 1}</legend>
        <QuestionText text={q.text} body={q.body} />
        {orders[at].map((o, k) => (
          <label key={o} className="option">
            <input type="radio" name="mock" disabled={over} checked={answers[q.id] === o} onChange={() => pick(o)} />
            <kbd aria-hidden>{k + 1}</kbd><span><Inline text={q.options[o]} /></span>
          </label>
        ))}
      </fieldset>
      {error && <p className="callout bad" role="alert">{over && !gone && 'Hết giờ nhưng chưa nộp được bài. '}{error} {gone && <button className="link small-link" onClick={onCancel}>Xem các lần thi</button>}</p>}
      <div className="submit-bar">
        <button className="btn ghost" disabled={at === 0} onClick={() => setAt(at - 1)}>Câu trước</button>
        {at < exam.questions.length - 1
          ? <button className="btn ghost" onClick={() => setAt(at + 1)}>Câu sau</button>
          : <span />}
        <button className="btn" disabled={busy || gone} onClick={() => {
          if (!over && answered < exam.questions.length && !confirm(`Còn ${exam.questions.length - answered} câu chưa trả lời. Nộp bài luôn?`)) return
          submit()
        }}>{busy ? 'Đang nộp…' : error ? 'Nộp lại' : 'Nộp bài'}</button>
      </div>
      <p><button className="link small-link" onClick={() => { if (confirm('Bỏ bài thi này? Kết quả sẽ không được lưu.')) onCancel() }}>Bỏ bài thi</button></p>
    </>
  )
}

function ResultView({ topic, stage, onAgain }: { topic: string; stage: Extract<Stage, { kind: 'result' }>; onAgain: () => void }) {
  const { result: r, seconds } = stage
  const weak = [...r.byWeek].sort((a, b) => a.correct / a.total - b.correct / b.total)
  const wrong = r.results.filter(x => x.chosen !== x.correct)
  return (
    <>
      <Result tone={toneOf(r.score, r.total)}>
        <h2 className="big">{r.percent}%</h2>
        <p>Đúng {r.score}/{r.total} câu · {clock(seconds)}{r.timedOut && ' · hết giờ'}</p>
      </Result>
      <section className="card">
        <h3>Điểm theo tuần</h3>
        <ul className="plain">
          {weak.map(w => {
            const p = w.correct / w.total
            return (
              <li key={w.week} className="row weekscore">
                <span className="grow"><b>Tuần {w.week}</b> {w.title}<Bar value={p} /></span>
                <span className={p < 0.6 ? 'bad-text' : p >= 0.8 ? 'good-text' : ''}>{w.correct}/{w.total}</span>
              </li>
            )
          })}
        </ul>
        {weak[0] && weak[0].correct < weak[0].total && <p className="callout">Yếu nhất: <b>tuần {weak[0].week}</b>. Câu sai đã vào lịch ôn tập hôm nay.</p>}
      </section>
      {wrong.length > 0 && (
        <section className="card">
          <h3>Câu làm sai ({wrong.length})</h3>
          <p className="muted">Xem lại cả câu hỏi ở mục <Link to="/mistakes">Câu sai của tôi</Link>.</p>
          {wrong.map(x => {
            const q = stage.questions.find(q => q.id === x.id)
            return (
              <div key={x.id} className="explain callout">
                <b><Inline text={q?.text ?? ''} /></b>
                {q?.body && <Markdown text={q.body} />}
                {x.chosen >= 0 && <p className="bad-text">✗ Bạn chọn: <Inline text={q?.options[x.chosen] ?? ''} /></p>}
                <p className="good-text">✓ Đáp án: <Inline text={q?.options[x.correct] ?? ''} /></p>
                {x.explain && <Markdown text={x.explain} />}
              </div>
            )
          })}
        </section>
      )}
      <div className="actions">
        <button className="btn" onClick={onAgain}>Thi thử lần khác</button>
        <Link className="btn ghost" to="/mistakes">Luyện câu sai</Link>
        <Link className="btn ghost" to={`/t/${topic}`}>Về lộ trình</Link>
      </div>
    </>
  )
}
