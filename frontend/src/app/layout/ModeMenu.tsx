import { useEffect, useRef, useState } from 'react'
import { useNavigate } from 'react-router-dom'
import { Brand } from '../../components/Miu'
import { setPrefs } from '../../lib/prefs'
import { subjects, useSubject } from '../subjects'

const marks: Record<string, string> = { tech: '</>', english: 'Aa' }

/** Tên app kèm môn đang học. Bấm để đổi môn, giống chọn không gian làm việc. */
export function ModeMenu() {
  const current = useSubject()
  const navigate = useNavigate()
  const [open, setOpen] = useState(false)
  const ref = useRef<HTMLDivElement>(null)
  useEffect(() => {
    if (!open) return
    const off = (e: PointerEvent) => { if (!ref.current?.contains(e.target as Node)) setOpen(false) }
    const esc = (e: KeyboardEvent) => { if (e.key === 'Escape') setOpen(false) }
    document.addEventListener('pointerdown', off); document.addEventListener('keydown', esc)
    return () => { document.removeEventListener('pointerdown', off); document.removeEventListener('keydown', esc) }
  }, [open])
  return (
    <div className="mode-menu" ref={ref}>
      <button className="mode-btn" aria-haspopup="menu" aria-expanded={open} onClick={() => setOpen(!open)} aria-label={`Miu, đang học ${current.name}. Đổi môn`}>
        <Brand />
        <span className="mode-name">{current.name}</span>
        <svg className="icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2.6" strokeLinecap="round" strokeLinejoin="round" aria-hidden><path d="m6 9 6 6 6-6" /></svg>
      </button>
      {open && (
        <div className="mode-pop" role="menu" aria-label="Chọn môn học">
          {subjects.map(s => (
            <button key={s.id} role="menuitemradio" aria-checked={current.id === s.id}
              onClick={() => { setOpen(false); setPrefs({ mode: s.id }); navigate(s.home) }}>
              <i className="avatar" aria-hidden>{marks[s.id]}</i>
              <span><b>{s.name}</b><small>{s.description}</small></span>
              {current.id === s.id && <span className="tick" aria-hidden>✓</span>}
            </button>
          ))}
        </div>
      )}
    </div>
  )
}
