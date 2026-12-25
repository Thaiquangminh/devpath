import { useEffect, useMemo, useRef, useState } from 'react'
import { Link, useParams } from 'react-router-dom'
import { aiApi } from '@/api/ai'
import { type Passage, type PassageResult, readingApi } from '@/api/english/reading'
import { Failed, Loading, Page, Result, toneOf } from '@/components/ui'
import { WordSheet } from '@/features/english/vocabulary'
import { useLoad } from '@/hooks/useLoad'
import { useTitle } from '@/hooks/useTitle'
import { sfx } from '@/lib/sound'
import { accuracy, alignReading, canListen, speak, stopSpeaking, useListener, type WordResult } from '@/lib/voice'

export function ReadingList() {
  useTitle('Đọc to')
  const { data, error } = useLoad(readingApi.list, [])
  if (error) return <Failed error={error} back="/en" />
  if (!data) return <Loading />
  return (
    <Page>
      <p className="back"><Link to="/en">Tiếng Anh</Link></p>
      <h1>Đọc to</h1>
      <p className="muted">Đọc thành tiếng một đoạn văn. Máy nghe và gạch chân từ bạn đọc sai hoặc bỏ sót; chạm vào từ để nghe lại và lưu từ.</p>
      {!canListen && <p className="callout bad">Trình duyệt này chưa hỗ trợ nhận giọng nói. Hãy mở bằng Chrome, Edge hoặc Safari để dùng micro; bạn vẫn đọc và làm câu hỏi được.</p>}
      <ul className="cards compact">
        {data.map(p => (
          <li key={p.id}><Link to={`/en/read/${p.id}`}>
            <span className="grow"><b>{p.title}</b><small>{p.level} · {p.words} từ · {p.questions} câu hỏi</small></span>
            <span className="muted small">{p.bestReading !== null ? `đọc ${p.bestReading}%` : 'chưa đọc'}{p.bestQuiz !== null && ` · hỏi ${p.bestQuiz}%`}</span>
          </Link></li>
        ))}
      </ul>
    </Page>
  )
}

export default function Reading() {
  const { id = '' } = useParams()
  const { data, error } = useLoad(() => readingApi.get(id), [id])
  const { data: ai } = useLoad(aiApi.status, [])
  if (error) return <Failed error={error} back="/en/read" />
  if (!data) return <Loading />
  return <Reader passage={data} aiEnabled={!!ai?.enabled} />
}

/** Tách bài thành các từ, giữ dấu câu dính vào từ để hiển thị nguyên văn; xuống dòng giữa các đoạn. */
function tokenize(text: string) {
  return text.split(/\n\s*\n/).map(par => par.split(/\s+/).filter(Boolean))
}

function Reader({ passage, aiEnabled }: { passage: Passage; aiEnabled: boolean }) {
  useTitle(passage.title)
  const paragraphs = useMemo(() => tokenize(passage.text), [passage.text])
  const words = useMemo(() => paragraphs.flat(), [paragraphs])
  const listener = useListener({ continuous: true })
  const [finished, setFinished] = useState(false)
  const [sheet, setSheet] = useState<{ word: string; heard?: string; index: number }>()
  const started = useRef(0)
  const spoken = `${listener.final} ${listener.interim}`.trim()
  const results = useMemo<WordResult[]>(() => alignReading(words, spoken), [words, spoken])
  const score = accuracy(results)
  const attempted = results.filter(r => r.state !== 'pending').length
  const wrong = results.filter(r => r.state === 'wrong' || r.state === 'missed')

  function begin() { setFinished(false); setSheet(undefined); started.current = Date.now(); listener.start() }
  function finish() {
    listener.stop()
    setFinished(true)
    if (attempted >= 5) readingApi.log(passage.id, score, Math.round((Date.now() - started.current) / 1000)).catch(() => {})
  }
  useEffect(() => () => stopSpeaking(), [])

  let k = 0
  const active = listener.listening || finished || attempted > 0
  const context = (i: number) => words.slice(Math.max(0, i - 8), i + 9).join(' ')

  return (
    <Page>
      <p className="back"><Link to="/en/read">Đọc to</Link> / {passage.title}</p>
      <h1>{passage.title} <small className="muted">{passage.level}</small></h1>
      <div className="read-tools">
        {!listener.listening
          ? <button className="btn" disabled={!listener.supported} onClick={begin}>🎙 {attempted ? 'Đọc lại từ đầu' : 'Bắt đầu đọc'}</button>
          : <button className="btn rec" onClick={finish}>■ Dừng và chấm</button>}
        <button className="btn ghost" onClick={() => speak(passage.text, 0.85)}>Nghe đọc mẫu</button>
        <button className="btn ghost" onClick={() => stopSpeaking()}>Dừng nghe</button>
      </div>
      {!listener.supported && <p className="callout bad">Trình duyệt này chưa hỗ trợ nhận giọng nói. Dùng Chrome, Edge hoặc Safari.</p>}
      {listener.error && <p className="callout bad" role="alert">{listener.error}</p>}
      {listener.listening && <p className="callout rec-note" role="status"><i className="rec-dot" aria-hidden />Đang nghe… đọc to đoạn văn bên dưới. Từ đọc đúng hiện màu xanh.</p>}

      <article className="read-text" aria-label="Đoạn văn">
        {paragraphs.map((par, pi) => (
          <p key={pi}>{par.map(w => {
            const i = k++
            const r = results[i]
            const state = active ? r.state : 'pending'
            return (
              <button key={i} type="button" className={`rw rw-${state}`} onClick={() => setSheet({ word: w, heard: r.state === 'wrong' ? r.heard : undefined, index: i })}
                title={state === 'wrong' ? `Bạn đọc: ${r.heard}` : state === 'missed' ? 'Bỏ sót' : undefined}>{w}</button>
            )
          })}</p>
        ))}
      </article>

      {finished && attempted >= 5 && (
        <section className="card fade read-result">
          <Result tone={toneOf(score, 100)}><h2 className="big">{score}%</h2><p>{attempted - wrong.length}/{attempted} từ đọc đúng{score >= 80 ? '. Phát âm rất tốt!' : '. Luyện lại các từ bên dưới rồi đọc lần nữa nhé.'}</p></Result>
          {wrong.length > 0
            ? <><h3>Từ cần luyện</h3><p className="muted">Chạm để nghe cách đọc đúng và lưu từ.</p>
              <div className="chips">{[...new Map(wrong.map(w => [w.text.toLowerCase().replace(/[^a-z']/g, ''), w])).values()].slice(0, 20).map(w => (
                <button key={w.text} className="chip" onClick={() => setSheet({ word: w.text, heard: w.heard, index: results.indexOf(w) })}>{w.text.replace(/[^A-Za-z'-]/g, '')}{w.state === 'missed' ? ' (bỏ sót)' : ''}</button>))}</div></>
            : <p className="good-text">Không từ nào sai. Tuyệt vời!</p>}
        </section>
      )}
      {finished && attempted < 5 && <p className="callout">Chưa nghe được đủ từ để chấm. Kiểm tra micro rồi đọc lại.</p>}

      <Quiz passage={passage} />
      {sheet && <WordSheet word={sheet.word} heard={sheet.heard} context={context(sheet.index)} aiEnabled={aiEnabled} onClose={() => setSheet(undefined)} />}
    </Page>
  )
}

function Quiz({ passage }: { passage: Passage }) {
  const [answers, setAnswers] = useState<Record<string, number>>({})
  const [result, setResult] = useState<PassageResult>()
  const [error, setError] = useState('')
  async function submit() {
    setError('')
    try { const r = await readingApi.answer(passage.id, answers); setResult(r); (r.score === r.total ? sfx.done : r.score ? sfx.right : sfx.wrong)() } catch (e) { setError((e as Error).message) }
  }
  if (!passage.questions.length) return null
  return (
    <section className="card">
      <h2>Câu hỏi đọc hiểu</h2>
      {passage.questions.map((q, qi) => {
        const r = result?.results.find(x => x.id === q.id)
        return (
          <fieldset key={q.id} className="question">
            <legend className="sr">Câu {qi + 1}</legend>
            <h3>{qi + 1}. {q.text}</h3>
            {q.options.map((o, i) => {
              const state = !r ? '' : i === r.correct ? 'right' : i === r.chosen ? 'wrong' : ''
              return <label key={i} className={`option ${state}`}><input type="radio" name={q.id} disabled={!!result} checked={answers[q.id] === i} onChange={() => setAnswers(a => ({ ...a, [q.id]: i }))} /><span>{o}</span></label>
            })}
            {r && r.explain && <p className="callout explain">{r.explain}</p>}
          </fieldset>
        )
      })}
      {error && <p className="callout bad" role="alert">{error}</p>}
      {result
        ? <p className={result.score === result.total ? 'good-text' : ''}><b>Đúng {result.score}/{result.total} câu.</b></p>
        : <div className="actions"><button className="btn" disabled={Object.keys(answers).length < passage.questions.length} onClick={submit}>Nộp bài</button></div>}
    </section>
  )
}
