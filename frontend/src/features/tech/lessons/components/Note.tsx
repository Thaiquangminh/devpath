import { useEffect, useRef, useState } from 'react'
import { lessonsApi } from '@/api/lessons'
import { saveFile } from '@/utils/file'

// Tự lưu ghi chú: sau 1 giây ngừng gõ, và khi rời trang. Tách riêng để mỗi phím gõ chỉ vẽ lại ô này.
export function Note({ topic, day, title, initial }: { topic: string; day: number; title: string; initial: string }) {
  const [note, setNote] = useState(initial)
  const [message, setMessage] = useState('')
  const latest = useRef(note)
  const saved = useRef(initial)
  latest.current = note
  async function flush() {
    const value = latest.current
    if (value === saved.current) return
    const previous = saved.current
    saved.current = value
    try { await lessonsApi.saveProgress(topic, day, { note: value }); setMessage('Đã lưu') }
    catch (e) { saved.current = previous; setMessage((e as Error).message) }
  }
  useEffect(() => {
    const timer = setTimeout(flush, 1000)
    return () => clearTimeout(timer)
  }, [note]) // eslint-disable-line
  useEffect(() => {
    const leave = () => { flush() }
    window.addEventListener('pagehide', leave)
    return () => { window.removeEventListener('pagehide', leave); leave() }
  }, []) // eslint-disable-line
  return (
    <>
      <label className="note">Ghi chú
        <textarea value={note} maxLength={5000} onChange={e => setNote(e.target.value)} onBlur={flush} placeholder="Điều chưa rõ, lỗi đã gặp..." />
      </label>
      <div className="note-foot">
        <p className="muted small grow" aria-live="polite">{message}</p>
        {note.trim() && <button className="link small-link" onClick={() => saveFile(`ghi-chu-ngay-${day}.md`, `# Ngày ${day}. ${title}\n\n${note}\n`, 'text/markdown')}>Tải .md</button>}
      </div>
    </>
  )
}
