import { useEffect, useRef, useState } from 'react'
import { NoAi } from './NoAi'
import { aiApi, type AskExchange, type AskMode } from '@/api/ai'
import { Html, render } from '@/components/markdown'

const presets: [AskMode, string][] = [['simpler', 'Giải thích đơn giản hơn'], ['example', 'Cho ví dụ khác'], ['explain', 'Nghĩa là gì?']]

export function AskBox({ topic, day, quote, enabled }: { topic: string; day: number; quote: string; enabled: boolean }) {
  const [thread, setThread] = useState<AskExchange[]>([])
  /** Câu đang hỏi và phần trả lời đã nhận; còn lại sau khi lỗi để người học đọc được phần dở. */
  const [current, setCurrent] = useState<AskExchange>()
  const [busy, setBusy] = useState(false)
  const [error, setError] = useState('')
  const [question, setQuestion] = useState('')
  const request = useRef<AbortController>(null)
  useEffect(() => () => request.current?.abort(), [])   // đóng khung hỏi thì ngừng luôn, khỏi tốn lượt trả lời
  if (!enabled) return <NoAi />

  async function ask(mode: AskMode, label: string) {
    if (busy || !label.trim()) return
    const stop = request.current = new AbortController()
    setBusy(true); setError(''); setQuestion(''); setCurrent({ question: label, answer: '' })
    try {
      const answer = await aiApi.ask({ topicId: topic, day, selection: quote, mode, question: mode === 'custom' ? label : '', history: thread },
        all => { if (!stop.signal.aborted) setCurrent({ question: label, answer: all }) }, stop.signal)
      if (stop.signal.aborted) return
      setThread(t => [...t, { question: label, answer }])
      setCurrent(undefined)
    } catch (e) {
      if (stop.signal.aborted) return
      setError((e as Error).message)
      if (mode === 'custom') setQuestion(label)
    }
    setBusy(false)
  }
  const shown = current ? [...thread, current] : thread
  return (
    <>
      {!shown.length && <div className="chips">{presets.map(([mode, name]) => <button key={mode} className="chip" onClick={() => ask(mode, name)}>{name}</button>)}</div>}
      <div className="ask-thread" aria-live="polite" aria-busy={busy}>
        {shown.map((x, i) => (
          <div key={i}>
            <p className="ask-q">{x.question}</p>
            {x.answer ? <div className="answer-box"><Html html={render(x.answer).html} /></div> : busy && <p className="muted" role="status">Claude đang trả lời…</p>}
          </div>
        ))}
      </div>
      {error && <p className="callout bad" role="alert">{error}</p>}
      <form className="ask-form" onSubmit={e => { e.preventDefault(); ask('custom', question.trim()) }}>
        <input className="input" value={question} maxLength={500} onChange={e => setQuestion(e.target.value)}
          placeholder={shown.length ? 'Hỏi tiếp…' : 'Hoặc hỏi điều khác về đoạn này…'} aria-label="Câu hỏi của bạn" />
        <button className="btn" disabled={busy || !question.trim()}>Hỏi</button>
      </form>
    </>
  )
}
