import { useEffect } from 'react'
import { length, remaining, timer, today, useTimer } from './timer'

const clock = (s: number) => `${String(Math.floor(s / 60)).padStart(2, '0')}:${String(s % 60).padStart(2, '0')}`

export function FocusTimer({ className = '' }: { className?: string }) {
  const s = useTimer()
  const left = remaining(s)
  const total = length(s)
  const running = !!s.endsAt
  const count = s.done.day === today() ? s.done.count : 0
  // Hiện đồng hồ trên tab trình duyệt khi đang chạy
  useEffect(() => {
    if (!running) return
    const base = document.title.replace(/^\S+ \d\d:\d\d · /, '')
    document.title = `${s.mode === 'focus' ? '⏱' : '☕'} ${clock(left)} · ${base}`
    return () => { document.title = document.title.replace(/^\S+ \d\d:\d\d · /, '') }
  })

  return (
    <section className={`timer-card ${s.mode} ${running ? 'running' : ''} ${className}`} aria-label="Đồng hồ tập trung">
      <div className="timer-head">
        <div className="seg mini" role="tablist">
          <button role="tab" aria-selected={s.mode === 'focus'} onClick={() => timer.switchMode('focus')}>Tập trung</button>
          <button role="tab" aria-selected={s.mode === 'break'} onClick={() => timer.switchMode('break')}>Nghỉ</button>
        </div>
        <small title="Số phiên tập trung đã xong hôm nay">🍅 {count}</small>
      </div>
      <div className="timer-face">
        <b aria-live="off">{clock(left)}</b>
        <span className="meter"><i style={{ transform: `scaleX(${1 - left / total})` }} /></span>
      </div>
      <div className="timer-actions">
        <button className="btn" onClick={running ? timer.pause : timer.start}>{running ? 'Tạm dừng' : left < total ? 'Tiếp tục' : 'Bắt đầu'}</button>
        <button className="btn ghost" onClick={timer.reset} disabled={!running && left === total} aria-label="Đặt lại">↺</button>
        {s.mode === 'focus' && !running && left === total && (
          <select value={s.focusMinutes} onChange={e => timer.setFocus(Number(e.target.value))} aria-label="Thời lượng tập trung">
            {[15, 25, 45, 60].map(m => <option key={m} value={m}>{m} phút</option>)}
          </select>
        )}
      </div>
    </section>
  )
}
