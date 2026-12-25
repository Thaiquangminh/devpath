import { useState } from 'react'
import { en, type Define } from './api'
import { toast } from '../../components/effects'
import { canSpeak, speak } from '../../lib/voice'

/** Nút nghe phát âm một từ hoặc một câu. */
export function Speak({ text, slow, label }: { text: string; slow?: boolean; label?: string }) {
  if (!canSpeak) return null
  return (
    <button type="button" className="icon-btn speak" onClick={() => speak(text, slow ? 0.6 : 0.95)} title={slow ? 'Nghe chậm' : 'Nghe phát âm'} aria-label={label ?? (slow ? `Nghe chậm: ${text}` : `Nghe: ${text}`)}>
      <svg className="icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" aria-hidden>
        {slow ? <><path d="M11 5 6 9H3v6h3l5 4Z" /><path d="M15.5 9v6" /></> : <><path d="M11 5 6 9H3v6h3l5 4Z" /><path d="M15.5 8.5a5 5 0 0 1 0 7M18.5 5.5a9 9 0 0 1 0 13" /></>}
      </svg>
    </button>
  )
}

/** Khung tra và lưu một từ: nghe phát âm, tra nghĩa bằng Claude theo ngữ cảnh, thêm vào danh sách học. */
export function WordSheet({ word: initial, context = '', heard, aiEnabled, onClose }: { word: string; context?: string; heard?: string; aiEnabled: boolean; onClose: () => void }) {
  const clean = initial.replace(/^[^A-Za-z0-9]+|[^A-Za-z0-9]+$/g, '')
  const [word, setWord] = useState(clean)
  const [pos, setPos] = useState('')
  const [meaning, setMeaning] = useState('')
  const [example, setExample] = useState('')
  const [busy, setBusy] = useState(false)
  const [error, setError] = useState('')

  async function lookup() {
    setBusy(true); setError('')
    try {
      const d: Define = await en.define(word, context)
      setWord(d.word); setPos(d.pos); setMeaning(d.meaning); setExample(d.example)
    } catch (e) { setError((e as Error).message) }
    finally { setBusy(false) }
  }
  async function save(e: React.FormEvent) {
    e.preventDefault()
    setBusy(true); setError('')
    try {
      const added = await en.addWord({ word, pos, meaning, example: example || context, source: context ? 'reading' : 'manual' })
      toast(added ? 'Đã thêm từ' : 'Từ này đã có', added ? `${word} có trong Từ vựng của tôi.` : undefined, '📚')
      onClose()
    } catch (err) { setError((err as Error).message); setBusy(false) }
  }
  return (
    <div className="word-wrap" onClick={e => { if (e.target === e.currentTarget) onClose() }}>
    <div className="word-sheet" role="dialog" aria-label={`Từ ${clean}`}>
      <div className="sheet-head"><b className="word-title">{word || clean}</b><Speak text={word || clean} /><Speak text={word || clean} slow /><span className="grow" />
        <button className="icon-btn" onClick={onClose} aria-label="Đóng">✕</button></div>
      {heard && <p className="callout">Máy nghe được: <b>“{heard}”</b>. Nghe lại cách đọc đúng bằng nút loa rồi đọc theo.</p>}
      <form className="card-form" onSubmit={save}>
        {aiEnabled
          ? <button type="button" className="chip" disabled={busy || !word} onClick={lookup}>✨ Tra nghĩa bằng Claude{context ? ' (theo câu này)' : ''}</button>
          : <p className="muted small">Chưa bật trợ lý Claude nên bạn tự nhập nghĩa.</p>}
        <label>Từ<input className="input" value={word} maxLength={60} onChange={e => setWord(e.target.value)} required /></label>
        <label>Nghĩa tiếng Việt<input className="input" value={meaning} maxLength={300} onChange={e => setMeaning(e.target.value)} required /></label>
        <label>Ví dụ<input className="input" value={example} maxLength={300} onChange={e => setExample(e.target.value)} placeholder={context || ''} /></label>
        {error && <p className="callout bad" role="alert">{error}</p>}
        <div className="actions"><button className="btn" disabled={busy || !word.trim() || !meaning.trim()}>Thêm vào từ của tôi</button></div>
      </form>
    </div>
    </div>
  )
}
