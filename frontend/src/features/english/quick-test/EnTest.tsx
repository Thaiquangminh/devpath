import { useEffect, useRef, useState } from 'react'
import { Link } from 'react-router-dom'
import { quickTestApi, type TestResult, type TestStart } from '@/api/english/quickTest'
import { Miu } from '@/components/miu'
import { Bar, Failed, Icon, Page, Result, toneOf } from '@/components/ui'
import { useLoad } from '@/hooks/useLoad'
import { useTitle } from '@/hooks/useTitle'
import { ApiError } from '@/lib/http'
import { readOwn, removeOwn, validAnswers, writeOwn } from '@/lib/own'
import { speak, stopSpeaking } from '@/lib/voice'
import { clock } from '@/utils/clock'
import { ago } from '@/utils/date'

/** Bài đang làm, tự lưu trong trình duyệt để lỡ đóng trang vẫn làm tiếp được. Đồng hồ vẫn chạy theo giờ thật. */
interface Draft { test: TestStart; startedAt: number; answers: Record<string, number> }

const DRAFT = 'en-test'

function loadDraft(): Draft | null {
  const d = readOwn<Draft>(DRAFT)
  if (!d || !Array.isArray(d.test?.parts) || typeof d.startedAt !== 'number') return null
  return { ...d, answers: validAnswers(d.answers, d.test.parts.flatMap(p => p.questions)) }
}

type Stage = { kind: 'intro' } | { kind: 'test' } & Draft | { kind: 'result'; test: TestStart; result: TestResult; answers: Record<string, number> }

export default function EnTest() {
  useTitle('Kiểm tra nhanh')
  const [stage, setStage] = useState<Stage>({ kind: 'intro' })
  const [error, setError] = useState('')
  const [busy, setBusy] = useState(false)
  useEffect(() => () => stopSpeaking(), [])
  async function start() {
    setBusy(true); setError('')
    try { setStage({ kind: 'test', test: await quickTestApi.start(), startedAt: Date.now(), answers: {} }); window.scrollTo(0, 0) }
    catch (e) { setError((e as Error).message) }
    finally { setBusy(false) }
  }
  return (
    <Page>
      <p className="back"><Link to="/en">Tiếng Anh</Link></p>
      {stage.kind === 'intro' && <Intro onStart={start} onResume={d => setStage({ kind: 'test', ...d })} busy={busy} error={error} />}
      {stage.kind === 'test' && <Exam draft={stage} onLeave={() => { removeOwn(DRAFT); setStage({ kind: 'intro' }) }} onDone={(result, answers) => { removeOwn(DRAFT); setStage({ kind: 'result', test: stage.test, result, answers }); window.scrollTo(0, 0) }} />}
      {stage.kind === 'result' && <Review test={stage.test} result={stage.result} answers={stage.answers} onAgain={start} />}
    </Page>
  )
}

function Intro({ onStart, onResume, busy, error }: { onStart: () => void; onResume: (d: Draft) => void; busy: boolean; error: string }) {
  const { data: history, error: loadError } = useLoad(quickTestApi.history, [])
  const [draft, setDraft] = useState(loadDraft)
  if (loadError) return <Failed error={loadError} back="/en" />
  return (
    <>
      <div className="hello">
        <Miu mood="think" size={96} className="miu-enter" />
        <div className="bubble-say"><h1>Kiểm tra nhanh 20 phút</h1><p>20 phút, 23 câu, 4 phần: từ vựng, ngữ pháp, đọc hiểu và nghe. Mỗi lần là một đề mới. Bật loa để làm phần nghe.</p></div>
      </div>
      {error && <p className="callout bad" role="alert">{error}</p>}
      {draft && (
        <section className="review-banner">
          <span className="review-icon" aria-hidden>📝</span>
          <span className="grow"><b>Bạn đang làm dở một bài kiểm tra</b><small>Đã làm {Object.keys(draft.answers).length} câu, bắt đầu {ago(new Date(draft.startedAt).toISOString())}. {Date.now() - draft.startedAt < draft.test.minutes * 60000 ? 'Đồng hồ vẫn đang chạy.' : 'Đã hết giờ, mở lại là bài tự nộp.'}</small></span>
          <button className="btn" onClick={() => onResume(draft)}>Làm tiếp</button>
          <button className="btn ghost" onClick={() => { removeOwn(DRAFT); setDraft(null) }}>Bỏ</button>
        </section>
      )}
      <div className="actions"><button className="btn" disabled={busy} onClick={onStart}>Bắt đầu làm bài</button><Link className="btn ghost" to="/en/progress">Xem tiến bộ</Link></div>
      {history && history.length > 0 && (
        <section className="card">
          <h3>Các lần trước</h3>
          <ul className="plain">
            {history.map(h => (
              <li key={h.id} className="row">
                <b className="score-num">{h.percent}%</b>
                <span className="grow small">{h.parts.map(p => `${p.title} ${p.score}/${p.total}`).join(', ')}</span>
                <small className="muted">{clock(h.seconds)}, {ago(h.createdAt)}</small>
              </li>
            ))}
          </ul>
        </section>
      )}
    </>
  )
}

function Exam({ draft: { test, startedAt, answers: saved }, onLeave, onDone }: { draft: Draft; onLeave: () => void; onDone: (r: TestResult, a: Record<string, number>) => void }) {
  const [answers, setAnswers] = useState(saved)
  const [gone, setGone] = useState(false)   // đề đã được nhận ở lần nộp trước (mất mạng lúc chờ trả lời)
  const [now, setNow] = useState(Date.now())
  const [error, setError] = useState('')
  const [busy, setBusy] = useState(false)
  const sent = useRef(false)
  const total = test.parts.reduce((n, p) => n + p.questions.length, 0)
  const left = Math.max(0, test.minutes * 60 - Math.floor((now - startedAt) / 1000))
  const answersRef = useRef(answers); answersRef.current = answers
  useEffect(() => { const t = setInterval(() => setNow(Date.now()), 1000); return () => clearInterval(t) }, [])
  useEffect(() => { if (left === 0) submit() }, [left]) // eslint-disable-line
  useEffect(() => { writeOwn(DRAFT, { test, startedAt, answers } satisfies Draft) }, [test, startedAt, answers])
  // Rời trang khi đang làm bài thì hỏi lại
  useEffect(() => {
    const warn = (e: BeforeUnloadEvent) => { if (!sent.current) e.preventDefault() }
    addEventListener('beforeunload', warn)
    return () => removeEventListener('beforeunload', warn)
  }, [])

  async function submit() {
    if (sent.current) return
    sent.current = true; setBusy(true); setError('')
    try { onDone(await quickTestApi.submit(test.seed, answersRef.current, Math.round((Date.now() - startedAt) / 1000)), answersRef.current) }
    catch (e) { sent.current = false; setError((e as Error).message); setBusy(false); setGone(e instanceof ApiError && e.status === 409) }
  }
  const done = Object.keys(answers).length
  const over = left === 0
  const hand = () => { if (!over && done < total && !confirm(`Còn ${total - done} câu chưa làm. Nộp bài luôn?`)) return; submit() }
  const handLabel = busy ? 'Đang nộp…' : error ? 'Nộp lại' : 'Nộp bài'
  return (
    <>
      <div className={`exam-bar ${left < 120 ? 'urgent' : ''}`}>
        <b className="clock" aria-label={`Còn ${clock(left)}`}>{clock(left)}</b>
        <span className="grow"><small className="muted">Đã làm {done}/{total} câu</small><Bar value={done / total} /></span>
        <button className="btn" disabled={busy || gone} onClick={hand}>{handLabel}</button>
      </div>
      {error && <p className="callout bad" role="alert">{over && !gone && 'Hết giờ nhưng chưa nộp được bài. '}{error} {gone && <button className="link small-link" onClick={onLeave}>Xem các lần trước</button>}</p>}
      {test.parts.map(p => (
        <section key={p.kind}>
          <h2 className="label"><span className="section-tag">{p.title}</span></h2>
          {p.passage && <div className="passage-box">{p.passage.split(/\n\s*\n/).map((t, i) => <p key={i}>{t}</p>)}</div>}
          {p.questions.map(q => (
            <fieldset key={q.id} className="question">
              <legend className="sr">{q.text}</legend>
              <h3>{q.audio && <button type="button" className="icon-btn speak" onClick={() => speak(q.audio!, 0.9)} aria-label="Nghe câu"><Icon name="sound" /></button>} {q.text}</h3>
              {q.options.map((o, i) => (
                <label key={i} className="option"><input type="radio" name={q.id} disabled={over || busy} checked={answers[q.id] === i} onChange={() => setAnswers(a => ({ ...a, [q.id]: i }))} /><span>{o}</span></label>
              ))}
            </fieldset>
          ))}
        </section>
      ))}
      <div className="actions"><span className="grow muted small">Kiểm tra lại rồi nộp nhé</span><button className="btn" disabled={busy || gone} onClick={hand}>{handLabel}</button></div>
    </>
  )
}

function Review({ test, result, answers, onAgain }: { test: TestStart; result: TestResult; answers: Record<string, number>; onAgain: () => void }) {
  const [onlyWrong, setOnlyWrong] = useState(true)
  const byId = new Map(result.results.map(r => [r.id, r]))
  return (
    <>
      <Result tone={toneOf(result.score, result.total)}>
        <h2 className="big">{result.percent}%</h2>
        <p>Đúng {result.score}/{result.total} câu.</p>
        <div className="skill-bars">{result.parts.map(p => (
          <div key={p.kind} className="skill-bar"><span>{p.title.replace(/:.*/, '')}</span><Bar value={p.total ? p.score / p.total : 0} /><b>{p.score}/{p.total}</b></div>
        ))}</div>
        <div className="actions" style={{ marginTop: 14 }}><button className="btn" onClick={onAgain}>Làm đề mới</button><Link className="btn ghost" to="/en/progress">Xem tiến bộ</Link></div>
      </Result>
      <div className="row"><h2 className="grow">Xem lại bài</h2><label className="inline small"><input type="checkbox" checked={onlyWrong} onChange={e => setOnlyWrong(e.target.checked)} /> Chỉ câu sai</label></div>
      {test.parts.map(p => {
        const qs = p.questions.filter(q => !onlyWrong || byId.get(q.id)?.chosen !== byId.get(q.id)?.correct)
        if (!qs.length) return null
        return (
          <section key={p.kind}>
            <h3><span className="section-tag">{p.title}</span></h3>
            {qs.map(q => {
              const r = byId.get(q.id)!
              return (
                <fieldset key={q.id} className="question">
                  <legend className="sr">{q.text}</legend>
                  <h3>{q.audio && <button type="button" className="icon-btn speak" onClick={() => speak(q.audio!, 0.9)} aria-label="Nghe lại"><Icon name="sound" /></button>} {q.text}</h3>
                  {q.options.map((o, i) => <div key={i} className={`option ${i === r.correct ? 'right' : i === answers[q.id] ? 'wrong' : ''}`}><span>{o}</span></div>)}
                  {answers[q.id] === undefined && <p className="muted small">Bạn bỏ trống câu này.</p>}
                  <p className="callout explain">{r.explain}</p>
                </fieldset>
              )
            })}
          </section>
        )
      })}
    </>
  )
}
