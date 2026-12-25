import { canSpeak, speak } from '@/lib/voice'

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
