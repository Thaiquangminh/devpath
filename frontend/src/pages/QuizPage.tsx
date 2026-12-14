import { useEffect, useState } from 'react'
import { motion } from 'framer-motion'
import { Link, useParams } from 'react-router-dom'
import { api, type Quiz, type QuizResult } from '../api'
import { Markdown } from '../markdown'
import { Celebrate, Failed, Loading, Page, Ring, useLoad } from '../ui'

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

  return (
    <Page>
      <Link to={`/t/${topic}`} className="back">← Lộ trình</Link>
      <span className="eyebrow">{quiz.testOut ? 'Thi vượt' : 'Kiểm tra'} · lần {quiz.attemptNo} · đạt từ {quiz.passPercent}%</span>
      <h1>{quiz.title}</h1>

      {result && (
        <motion.div className={`card score ${result.passed ? 'pass' : 'fail'}`} initial={{ scale: .9, opacity: 0 }} animate={{ scale: 1, opacity: 1 }} transition={{ type: 'spring' }}>
          {result.passed && <Celebrate />}
          <Ring value={result.score / result.total} size={96} />
          <div><h2>{result.passed ? 'Đạt rồi!' : 'Chưa đạt'}</h2><p>Đúng {result.score}/{result.total} câu. {result.passed ? 'Chặng tiếp theo đã mở.' : 'Xem giải thích bên dưới rồi làm đề mới.'}</p>
            <div className="actions"><Link className="btn" to={`/t/${topic}`}>Về lộ trình</Link>{!result.passed && <button className="btn ghost" onClick={retry}>Làm lại</button>}</div></div>
        </motion.div>
      )}

      {quiz.questions.map((q, i) => {
        const r = result?.results.find(x => x.id === q.id)
        return (
          <motion.fieldset key={q.id} className="card question" initial={{ opacity: 0, y: 14 }} whileInView={{ opacity: 1, y: 0 }} viewport={{ once: true }}>
            <legend className="sr">Câu {i + 1}</legend>
            <h3><span>{i + 1}.</span> {q.text}</h3>
            {q.options.map((o, k) => {
              const state = r ? (k === r.correct ? 'right' : k === r.chosen ? 'wrong' : '') : answers[q.id] === k ? 'picked' : ''
              return (
                <motion.label key={k} className={`option ${state}`} whileTap={r ? undefined : { scale: .99 }}>
                  <input type="radio" name={q.id} disabled={!!r} checked={answers[q.id] === k} onChange={() => setAnswers({ ...answers, [q.id]: k })} />
                  <span>{o}{state === 'right' && ' ✓'}{state === 'wrong' && ' ✗'}</span>
                </motion.label>
              )
            })}
            {r && <p className="callout">{r.explain}</p>}
          </motion.fieldset>
        )
      })}

      {quiz.exam && (
        <article className="card read">
          <h2>Phần thực hành tổng hợp (tự chấm)</h2>
          <Markdown text={quiz.exam.exercise} />
          <button className="btn ghost" onClick={() => setShowExam(!showExam)}>{showExam ? 'Ẩn' : 'Xem'} đáp án</button>
          {showExam && <div className="answer"><Markdown text={quiz.exam.answer} /></div>}
        </article>
      )}

      {!result && (
        <div className="submit-bar">
          <span>{answered}/{quiz.questions.length} câu</span>
          <div className="meter"><motion.i animate={{ width: `${(answered / quiz.questions.length) * 100}%` }} /></div>
          <button className="btn" disabled={busy || answered < quiz.questions.length} onClick={submit}>{busy ? 'Đang chấm…' : 'Nộp bài'}</button>
        </div>
      )}
      {error && <p role="alert" className="callout">{error}</p>}
    </Page>
  )
}
