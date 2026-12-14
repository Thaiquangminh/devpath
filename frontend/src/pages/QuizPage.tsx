import { useEffect, useRef, useState } from 'react'
import { Link, useParams } from 'react-router-dom'
import { api, type Quiz, type QuizResult } from '../api'
import { Markdown } from '../markdown'
import { Bar, Failed, Loading, Page, useLoad } from '../ui'

export default function QuizPage() {
  const { topic = '', quiz = '' } = useParams()
  const { data, error, reload } = useLoad(() => api.quiz(topic, quiz), [topic, quiz])
  if (error) return <Failed error={error} back={`/t/${topic}`} />
  if (!data) return <Loading />
  return <Test key={data.attemptNo} topic={topic} id={quiz} quiz={data} retry={reload} />
}

function Test({ topic, id, quiz, retry }: { topic: string; id: string; quiz: Quiz; retry: () => void }) {
  // Giữ bài đang làm dở nếu lỡ tải lại hoặc thoát trang
  const draftKey = `quiz:${topic}:${id}:${quiz.attemptNo}`
  const [answers, setAnswers] = useState<Record<string, number>>(() => {
    try { return JSON.parse(localStorage.getItem(draftKey) ?? '{}') } catch { return {} }
  })
  const [result, setResult] = useState<QuizResult>()
  const [busy, setBusy] = useState(false)
  const [error, setError] = useState('')
  const [showExam, setShowExam] = useState(false)
  const [at, setAt] = useState(() => Math.max(0, quiz.questions.findIndex(q => answers[q.id] === undefined)))
  const advance = useRef(0)
  const answered = Object.keys(answers).length
  useEffect(() => {
    try {
      if (result) localStorage.removeItem(draftKey)
      else localStorage.setItem(draftKey, JSON.stringify(answers))
    } catch { /* trình duyệt chặn lưu trữ thì bỏ qua */ }
  }, [answers, result, draftKey])

  async function submit() {
    setBusy(true); setError('')
    try { setResult(await api.submit(topic, id, quiz.attemptNo, answers)); window.scrollTo({ top: 0, behavior: 'smooth' }) }
    catch (e) { setError((e as Error).message) }
    finally { setBusy(false) }
  }

  const total = quiz.questions.length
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
      const k = Number(e.key) - 1
      if (k >= 0 && k < (quiz.questions[at]?.options.length ?? 0)) pick(at, k)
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
        <h3>{result ? `${i + 1}. ` : ''}{q.text}</h3>
        {q.options.map((o, k) => {
          const state = r ? (k === r.correct ? 'right' : k === r.chosen ? 'wrong' : '') : answers[q.id] === k ? 'picked' : ''
          return (
            <label key={k} className={`option ${state}`}>
              <input type="radio" name={q.id} disabled={!!r} checked={answers[q.id] === k} onChange={() => {}} onClick={() => pick(i, k)} />
              <kbd aria-hidden>{state === 'right' ? '✓' : state === 'wrong' ? '✗' : k + 1}</kbd>
              <span>{o}</span>
            </label>
          )
        })}
        {r && <p className="callout">{r.explain}</p>}
      </fieldset>
    )
  }

  return (
    <Page>
      <>
        <p className="back"><Link to={`/t/${topic}`}>Lộ trình</Link> / {quiz.testOut ? 'thi vượt' : 'kiểm tra'}, lần {quiz.attemptNo}, đạt từ {quiz.passPercent}%</p>
        <h1>{quiz.title}</h1>

        {result && (
          <div className={`score ${result.passed ? 'pass' : 'fail'}`}>
            <div><h2>{result.passed ? 'Đạt rồi!' : 'Chưa đạt'}</h2><p>Đúng {result.score}/{result.total} câu. {result.passed ? 'Chặng tiếp theo đã mở.' : 'Xem giải thích bên dưới rồi làm đề mới.'}</p>
              <div className="actions"><Link className="btn" to={`/t/${topic}`}>Về lộ trình</Link>{!result.passed && <button className="btn ghost" onClick={retry}>Làm lại</button>}</div></div>
          </div>
        )}

        {result ? quiz.questions.map((_, i) => question(i)) : total > 0 && (
          <>
            <div className="step"><small>Câu {at + 1} / {total}</small><Bar value={total ? answered / total : 0} /></div>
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
        {error && <p role="alert" className="callout bad">{error}</p>}
      </>
    </Page>
  )
}
