import { useEffect, useRef, useState } from 'react'
import { Link, useParams } from 'react-router-dom'
import { type Quiz, type QuizResult, quizzesApi } from '@/api/quizzes'
import { confetti } from '@/components/effects'
import { Markdown } from '@/components/markdown'
import { Inline, QuestionText } from '@/components/Question'
import { Bar, Failed, Loading, Page, Result, toneOf } from '@/components/ui'
import { useLoad } from '@/hooks/useLoad'
import { useTitle } from '@/hooks/useTitle'
import { ApiError } from '@/lib/http'
import { readOwn, removeOwn, validAnswers, writeOwn } from '@/lib/own'
import { clock } from '@/utils/clock'

export default function QuizPage() {
  const { topic = '', quiz = '' } = useParams()
  const { data, error, reload } = useLoad(() => quizzesApi.get(topic, quiz), [topic, quiz])
  if (error) return <Failed error={error} back={quiz.startsWith('day-') ? `/t/${topic}/day/${quiz.slice(4)}` : `/t/${topic}`} />
  if (!data) return <Loading />
  return <Test key={`${data.attemptNo}:${data.questions.map(q => q.id).join()}`} topic={topic} id={quiz} quiz={data} retry={reload} />
}

function Test({ topic, id, quiz, retry }: { topic: string; id: string; quiz: Quiz; retry: () => void }) {
  // Giữ bài đang làm dở nếu lỡ tải lại hoặc thoát trang
  const draftKey = `quiz:${topic}:${id}`
  const [answers, setAnswers] = useState<Record<string, number>>(() => {
    const saved = readOwn<{ attemptNo: number; answers: unknown }>(draftKey)
    return saved?.attemptNo === quiz.attemptNo ? validAnswers(saved.answers, quiz.questions) : {}
  })
  const [result, setResult] = useState<QuizResult>()
  const [busy, setBusy] = useState(false)
  const [error, setError] = useState('')
  const [outdated, setOutdated] = useState(false)   // đề đã nộp ở tab hoặc máy khác
  const [showExam, setShowExam] = useState(false)
  const [at, setAt] = useState(() => Math.max(0, quiz.questions.findIndex(q => answers[q.id] === undefined)))
  const advance = useRef(0)
  const answered = Object.keys(answers).length
  useTitle(quiz.title)
  const seconds = useElapsed(!result)
  useEffect(() => {
    if (result || outdated) removeOwn(draftKey)
    else if (Object.keys(answers).length) writeOwn(draftKey, { attemptNo: quiz.attemptNo, answers })
  }, [answers, result, outdated, draftKey, quiz.attemptNo])

  async function submit() {
    if (busy) return
    setBusy(true); setError('')
    try { const r = await quizzesApi.submit(topic, id, quiz.attemptNo, answers); setResult(r); window.scrollTo({ top: 0, behavior: 'smooth' }); if (r.passed) confetti(r.score === r.total ? 160 : 90) }
    catch (e) { setError((e as Error).message); setOutdated(e instanceof ApiError && e.status === 409) }
    finally { setBusy(false) }
  }

  const total = quiz.questions.length
  const day = id.startsWith('day-') ? id.slice(4) : ''   // trắc nghiệm của một ngày: không mở khóa chặng nào
  const home = day ? `/t/${topic}/day/${day}` : `/t/${topic}`
  const go = (i: number) => setAt(Math.max(0, Math.min(total - 1, i)))
  const pick = (i: number, k: number) => {
    const fresh = answers[quiz.questions[i].id] === undefined
    setAnswers(a => ({ ...a, [quiz.questions[i].id]: k }))
    // Chọn lần đầu thì tự sang câu kế tiếp
    clearTimeout(advance.current)
    if (fresh && i < total - 1) advance.current = window.setTimeout(() => setAt(i + 1), 420)
  }
  useEffect(() => () => clearTimeout(advance.current), [])
  useEffect(() => {
    if (result) return
    const onKey = (e: KeyboardEvent) => {
      if (e.ctrlKey || e.metaKey || e.altKey) return
      if (document.querySelector('dialog[open]') || /^(BUTTON|A|SUMMARY)$/.test((e.target as HTMLElement).tagName) && e.key === 'Enter') return
      const k = Number(e.key) - 1
      if (k >= 0 && k < (quiz.questions[at]?.options.length ?? 0)) pick(at, k)
      else if (e.key === 'Enter') { if (answered >= total && !busy) submit(); else if (answers[quiz.questions[at].id] !== undefined) go(at + 1) }
      else if (e.key === 'ArrowRight') go(at + 1)
      else if (e.key === 'ArrowLeft') go(at - 1)
    }
    addEventListener('keydown', onKey)
    return () => removeEventListener('keydown', onKey)
  })

  const question = (i: number) => {
    const q = quiz.questions[i]
    const r = result?.results.find(x => x.id === q.id)
    return (
      <fieldset key={q.id} className="question">
        <legend className="sr">Câu {i + 1}</legend>
        <QuestionText text={q.text} body={q.body} before={result ? `${i + 1}. ` : ''} />
        {q.options.map((o, k) => {
          const state = r ? (k === r.correct ? 'right' : k === r.chosen ? 'wrong' : '') : answers[q.id] === k ? 'picked' : ''
          return (
            <label key={k} className={`option ${state}`}>
              <input type="radio" name={q.id} disabled={!!r} checked={answers[q.id] === k} onChange={() => {}} onClick={() => pick(i, k)} />
              <kbd aria-hidden>{state === 'right' ? '✓' : state === 'wrong' ? '✗' : k + 1}</kbd>
              <span><Inline text={o} /></span>
            </label>
          )
        })}
        {r && <p className="callout"><Inline text={r.explain} /></p>}
      </fieldset>
    )
  }

  return (
    <Page>
      <>
        <p className="back"><Link to={`/t/${topic}`}>Lộ trình</Link> / {day ? <><Link to={home}>Ngày {day}</Link> / trắc nghiệm</> : quiz.testOut ? 'thi vượt' : 'kiểm tra'}, lần {quiz.attemptNo}, đạt từ {quiz.passPercent}%</p>
        <h1>{quiz.title}</h1>

        {result && (
          <Result tone={result.passed ? 'pass' : toneOf(result.score, result.total, 1.01)} celebrate={false}>
            <div><h2>{result.passed ? 'Đạt rồi!' : 'Chưa đạt'}</h2><p>Đúng {result.score}/{result.total} câu. {result.passed ? (day ? 'Bạn nắm chắc bài này rồi.' : 'Chặng tiếp theo đã mở.') : 'Xem giải thích bên dưới rồi làm lại.'}</p>
              <div className="actions"><Link className="btn" to={home}>{day ? 'Về bài học' : 'Về lộ trình'}</Link>{(day || !result.passed) && <button className="btn ghost" onClick={retry}>{day ? 'Làm lại' : 'Làm đề mới'}</button>}
                {result.score < result.total && <Link className="btn ghost" to={`/t/${topic}/review`}>Ôn các câu sai</Link>}</div></div>
          </Result>
        )}

        {result ? quiz.questions.map((_, i) => question(i)) : total > 0 && (
          <>
            {quiz.history.length > 0 && (
              <details className="history">
                <summary>Đã thi {quiz.history.length} lần · cao nhất {Math.max(...quiz.history.map(h => Math.round(h.score * 100 / h.total)))}%</summary>
                <ul>{quiz.history.map((h, i) => <li key={i}><span>Lần {i + 1}</span><span className={h.passed ? 'good-text' : 'bad-text'}>{h.score}/{h.total} {h.passed ? 'đạt' : 'chưa đạt'}</span><small className="muted">{new Date(h.createdAt).toLocaleString('vi-VN')}</small></li>)}</ul>
              </details>
            )}
            <div className="step"><small>Câu {at + 1} / {total}</small><Bar value={total ? answered / total : 0} /><small className="timer" title="Thời gian làm bài">{clock(seconds)}</small></div>
            <nav className="dots" aria-label="Chuyển câu">
              {quiz.questions.map((q, i) => (
                <button key={q.id} className={`${answers[q.id] !== undefined ? 'on' : ''} ${i === at ? 'here' : ''}`} onClick={() => go(i)}
                  aria-label={`Câu ${i + 1}${answers[q.id] !== undefined ? ', đã trả lời' : ''}`} aria-current={i === at}>{i + 1}</button>
              ))}
            </nav>
            <div key={at} className="fade">{question(at)}</div>
            <div className="submit-bar">
              <button className="btn ghost" disabled={at === 0} onClick={() => go(at - 1)}>Câu trước</button>
              <span>{answered}/{total} câu</span>
              {answered >= total
                ? <button className="btn" disabled={busy} onClick={submit}>{busy ? 'Đang chấm…' : 'Nộp bài'}</button>
                : <button className="btn ghost" disabled={at === total - 1} onClick={() => go(at + 1)}>Câu sau</button>}
            </div>
          </>
        )}

        {quiz.exam && (
          <article className="lab">
            <h2>Phần thực hành tổng hợp (tự chấm)</h2>
            <Markdown text={quiz.exam.exercise} />
            <button className="btn ghost" onClick={() => setShowExam(!showExam)}>{showExam ? 'Ẩn' : 'Xem'} đáp án</button>
            {showExam && <div className="answer"><Markdown text={quiz.exam.answer} /></div>}
          </article>
        )}
        {error && <p role="alert" className="callout bad">{error} {outdated && <button className="link small-link" onClick={retry}>Tải đề mới</button>}</p>}
      </>
    </Page>
  )
}

/** Số giây từ lúc mở đề (dừng khi đã nộp). */
function useElapsed(running: boolean) {
  const [start] = useState(() => Date.now())
  const [now, setNow] = useState(start)
  useEffect(() => {
    if (!running) return
    const timer = setInterval(() => setNow(Date.now()), 1000)
    return () => clearInterval(timer)
  }, [running])
  return Math.floor((now - start) / 1000)
}
