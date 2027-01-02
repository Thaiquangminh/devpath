import { useState } from 'react'
import { NoAi } from './NoAi'
import { aiApi, type AiGrade } from '@/api/ai'
import { readOwn, removeOwn, writeOwn } from '@/lib/own'

/* ===== Chấm bài tự luận ===== */

export function Grader({ topic, day, enabled }: { topic: string; day: number; enabled: boolean }) {
  const key = `essay:${topic}/${day}`
  const [answer, setAnswer] = useState(() => readOwn<string>(key) ?? '')
  const [busy, setBusy] = useState(false)
  const [error, setError] = useState('')
  const [result, setResult] = useState<AiGrade>()

  const change = (v: string) => { setAnswer(v); if (v) writeOwn(key, v); else removeOwn(key) }
  async function grade() {
    setBusy(true); setError(''); setResult(undefined)
    try { setResult(await aiApi.grade(topic, day, answer)) }
    catch (e) { setError((e as Error).message) }
    finally { setBusy(false) }
  }
  return (
    <section className="card grader">
      <h2>Chấm bài làm bằng Claude</h2>
      {!enabled ? <NoAi /> : <>
        <p className="muted">Dán bài làm của bạn. Claude so với đáp án mẫu và nói bạn còn thiếu gì, không chép lại đáp án. Bài có code thì được review như một pull request.</p>
        <textarea className="input" rows={8} maxLength={6000} value={answer} onChange={e => change(e.target.value)} placeholder="Dán hoặc gõ bài làm ở đây…" aria-label="Bài làm của bạn" />
        <div className="actions">
          <button className="btn" disabled={busy || !answer.trim()} onClick={grade}>{busy ? 'Đang chấm…' : 'Chấm bài'}</button>
          <small className="muted">{answer.length}/6000</small>
        </div>
        {error && <p className="callout bad" role="alert">{error}</p>}
        {result && <GradeView r={result} />}
      </>}
    </section>
  )
}

const severityName: Record<string, string> = { critical: 'Nghiêm trọng', major: 'Quan trọng', minor: 'Nhỏ' }

function GradeView({ r }: { r: AiGrade }) {
  const tone = r.score === null ? '' : r.score >= 80 ? 'pass' : r.score >= 50 ? 'mid' : 'fail'
  return (
    <div className={`grade fade ${tone}`}>
      {r.score !== null && <div className="grade-head"><b>{r.score}</b><span>/100</span>{r.verdict && <em>{r.verdict}</em>}</div>}
      {r.good.length > 0 && <><h3>Làm tốt</h3><ul>{r.good.map((g, i) => <li key={i}>{g}</li>)}</ul></>}
      {r.missing.length > 0 && <><h3>Còn thiếu hoặc sai</h3><ul className="missing">{r.missing.map((g, i) => <li key={i}>{g}</li>)}</ul></>}
      {!!r.review?.length && <>
        <h3>Review code</h3>
        <ul className="review-issues">
          {r.review.map((x, i) => (
            <li key={i} className={x.severity}>
              <b>{severityName[x.severity] ?? 'Góp ý'}</b>
              {x.where && <code>{x.where}</code>}
              <p>{x.problem}</p>
              {x.fix && <p className="muted">Sửa: {x.fix}</p>}
            </li>
          ))}
        </ul>
      </>}
      {r.advice && <p className="callout">{r.advice}</p>}
    </div>
  )
}
