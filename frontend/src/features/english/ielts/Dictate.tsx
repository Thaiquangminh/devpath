import { useEffect, useState } from 'react'
import { usePrefs } from '@/lib/prefs'
import { alignReading, canSpeak, speakLines, stopSpeaking, unlockSpeech } from '@/lib/voice'

/** Nghe chép lại đúng câu chứa đáp án bị sai: nghe, gõ lại, xem từ nào hụt. */
export function Dictate({ line }: { line: { s: string; t: string } }) {
  const { ieltsRate } = usePrefs()
  const [typed, setTyped] = useState('')
  const [checked, setChecked] = useState(false)
  useEffect(() => () => stopSpeaking(), [])
  if (!canSpeak) return null
  const words = line.t.split(/\s+/)
  const result = checked ? alignReading(words, typed, { strict: true, complete: true }) : []
  return (
    <div className="ielts-dictate">
      <button className="btn ghost" onClick={() => { unlockSpeech(); void speakLines([line], ieltsRate * 0.95) }}>▶ Nghe câu chứa đáp án</button>
      <textarea rows={2} value={typed} lang="en" spellCheck={false} aria-label="Chép lại câu vừa nghe" placeholder="Chép lại câu vừa nghe"
        onChange={e => { setTyped(e.target.value); setChecked(false) }} />
      <button className="btn ghost" disabled={!typed.trim()} onClick={() => setChecked(true)}>So với câu gốc</button>
      {checked && <p lang="en">{result.map((w, i) => <span key={i} className={w.state === 'ok' ? 'good-text' : 'bad-text'}>{w.text} </span>)}</p>}
    </div>
  )
}
