import { useEffect, useRef, useState } from 'react'
import { Link, useParams } from 'react-router-dom'
import { Feedback } from './parts'
import { aiApi } from '@/api/ai'
import { ieltsApi, type IeltsFeedback } from '@/api/english/ielts'
import { Speak } from '@/components/Speak'
import { Failed, Icon, Loading, Page } from '@/components/ui'
import { useLoad } from '@/hooks/useLoad'
import { useTitle } from '@/hooks/useTitle'
import { useListener } from '@/lib/voice'
import { clock } from '@/utils/clock'
import { countWords } from '@/utils/englishText'

/** Đề Speaking để tự luyện: nghe câu hỏi rồi trả lời thành tiếng; Part 2 có đồng hồ chuẩn bị và nói. */
export default function IeltsSpeakingPage() {
  const { id = '' } = useParams()
  const { data, error } = useLoad(() => ieltsApi.papers(id), [id])
  const { data: ai } = useLoad(aiApi.status, [])
  useTitle(data ? `${data.title}: Speaking` : 'IELTS Speaking')
  if (error) return <Failed error={error} back="/en/ielts" />
  if (!data || !ai) return <Loading />
  const { part1, part2, part3 } = data.speaking
  const questions = (part: number, list: string[]) => (
    <ul className="plain ielts-speak">{list.map((q, i) => (
      <li key={q}>
        <p lang="en"><Speak text={q} /><span>{q}</span></p>
        <Answer testId={id} part={part} index={i} enabled={ai.enabled} />
      </li>
    ))}</ul>
  )
  return (
    <Page>
      <p className="back"><Link to="/en/ielts">Luyện thi IELTS</Link> / {data.title}</p>
      <h1>Speaking</h1>
      <p className="muted">Bấm micro rồi trả lời thành tiếng; chữ nhận được sửa hoặc gõ thêm được. AI nhận xét độ mạch lạc, từ vựng và ngữ pháp, không chấm phát âm. Muốn có người hỏi đáp thì vào <Link to="/en/talk">Nói chuyện AI</Link> và chọn “IELTS Speaking”.</p>
      <section className="card"><h3>Part 1: hỏi đáp ngắn, 4–5 phút</h3>{questions(1, part1)}</section>
      <section className="card">
        <h3>Part 2: nói một mình, 1–2 phút</h3>
        <p lang="en"><b>{part2.topic}</b></p>
        <ul lang="en">{part2.points.map(p => <li key={p}>{p}</li>)}</ul>
        <CueTimer />
        <Answer testId={id} part={2} index={0} enabled={ai.enabled} />
      </section>
      <section className="card"><h3>Part 3: thảo luận sâu, 4–5 phút</h3>{questions(3, part3)}</section>
    </Page>
  )
}

function CueTimer() {
  const [stage, setStage] = useState<'idle' | 'prep' | 'talk' | 'done'>('idle')
  const [left, setLeft] = useState(0)
  useEffect(() => {
    if (stage !== 'prep' && stage !== 'talk') return
    const t = setInterval(() => setLeft(n => n - 1), 1000)
    return () => clearInterval(t)
  }, [stage])
  useEffect(() => {
    if (left > 0) return
    if (stage === 'prep') { setStage('talk'); setLeft(120) }
    else if (stage === 'talk') setStage('done')
  }, [left, stage])
  const running = stage === 'prep' || stage === 'talk'
  return (
    <div className="actions" aria-live="polite">
      <button className={running ? 'btn ghost' : 'btn'} onClick={() => { if (running) setStage('idle'); else { setLeft(60); setStage('prep') } }}>
        {running ? 'Dừng' : stage === 'done' ? 'Làm lại' : 'Bắt đầu 1 phút chuẩn bị'}
      </button>
      {running && <b role="timer">{stage === 'prep' ? 'Chuẩn bị' : 'Đang nói'}: {clock(left)}</b>}
      {stage === 'done' && <span className="good-text">Hết 2 phút.</span>}
    </div>
  )
}

/** Ô trả lời một câu: nói (nhận giọng nói của trình duyệt) hoặc gõ, rồi xin AI nhận xét. */
function Answer({ testId, part, index, enabled }: { testId: string; part: number; index: number; enabled: boolean }) {
  const [text, setText] = useState('')
  const [busy, setBusy] = useState(false)
  const [error, setError] = useState('')
  const [result, setResult] = useState<IeltsFeedback>()
  const live = useRef(true)
  useEffect(() => { live.current = true; return () => { live.current = false } }, [])
  // Part 2 nói dài nên giữ micro mở; mỗi lần nói được nối vào phần đã có
  const listener = useListener({ continuous: true, onEnd: t => { if (t.trim()) setText(old => `${old} ${t.trim()}`.trim()) } })
  const shown = listener.listening ? `${text} ${listener.final} ${listener.interim}`.trim() : text

  async function check() {
    setBusy(true); setError('')
    try { const r = await ieltsApi.speak(testId, part, index, text); if (live.current) setResult(r) }
    catch (e) { if (live.current) setError((e as Error).message) }
    finally { if (live.current) setBusy(false) }
  }

  return (
    <div className="ielts-answer">
      <textarea rows={part === 2 ? 6 : 2} value={shown} readOnly={listener.listening} maxLength={5000} onChange={e => setText(e.target.value)} lang="en"
        placeholder={listener.supported ? 'Bấm micro để nói, hoặc gõ câu trả lời' : 'Trình duyệt này không nhận giọng nói, hãy gõ câu trả lời'} aria-label="Câu trả lời của bạn" />
      <div className="actions">
        {listener.supported && (
          <button className={`mic ${listener.listening ? 'on' : ''}`} onClick={() => listener.listening ? listener.stop() : listener.start()}
            aria-pressed={listener.listening} aria-label={listener.listening ? 'Dừng nói' : 'Bấm để nói'}><Icon name="mic" /></button>
        )}
        <button className="btn ghost" disabled={!enabled || busy || listener.listening || countWords(text) < 10} onClick={check}>{busy ? 'Đang xem…' : 'AI nhận xét'}</button>
        <small className="muted">{countWords(shown)} từ</small>
      </div>
      {!enabled && <p className="muted small">Trợ lý AI chưa được bật nên chưa nhận xét được.</p>}
      {(listener.error || error) && <p className="callout bad" role="alert">{listener.error || error}</p>}
      {result && <div className="report fade"><Feedback r={result} improvedLabel="Cách trả lời cao hơn một band" /></div>}
    </div>
  )
}
