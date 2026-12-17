import { useEffect, useSyncExternalStore } from 'react'

/** Đồng hồ Pomodoro: tập trung rồi nghỉ. Trạng thái dùng chung cả app và giữ qua lần tải lại trang. */
interface TimerState {
  mode: 'focus' | 'break'
  focusMinutes: number
  breakMinutes: number
  endsAt: number | null      // đang chạy: thời điểm hết giờ
  left: number               // đang dừng: số giây còn lại
  done: { day: string; count: number }   // số phiên tập trung đã xong hôm nay
}

const key = 'devpath:timer'
const today = () => new Date().toDateString()
const fresh: TimerState = { mode: 'focus', focusMinutes: 25, breakMinutes: 5, endsAt: null, left: 25 * 60, done: { day: today(), count: 0 } }
let state: TimerState = (() => { try { return { ...fresh, ...JSON.parse(localStorage.getItem(key) ?? '{}') } } catch { return fresh } })()
const listeners = new Set<() => void>()

function set(change: Partial<TimerState>) {
  state = { ...state, ...change }
  try { localStorage.setItem(key, JSON.stringify(state)) } catch { /* bỏ qua */ }
  listeners.forEach(l => l())
}

const length = (s: TimerState) => (s.mode === 'focus' ? s.focusMinutes : s.breakMinutes) * 60
export const remaining = (s: TimerState) => s.endsAt ? Math.max(0, Math.ceil((s.endsAt - Date.now()) / 1000)) : s.left

export const timer = {
  start() {
    if ('Notification' in window && Notification.permission === 'default') Notification.requestPermission()
    set({ endsAt: Date.now() + remaining(state) * 1000 })
  },
  pause: () => set({ left: remaining(state), endsAt: null }),
  reset: () => set({ endsAt: null, left: length(state) }),
  switchMode: (mode: TimerState['mode']) => set({ mode, endsAt: null, left: (mode === 'focus' ? state.focusMinutes : state.breakMinutes) * 60 }),
  setFocus: (minutes: number) => set({ focusMinutes: minutes, ...(state.mode === 'focus' && !state.endsAt ? { left: minutes * 60 } : {}) }),
}

function finish() {
  const wasFocus = state.mode === 'focus'
  const count = (state.done.day === today() ? state.done.count : 0) + (wasFocus ? 1 : 0)
  const next = wasFocus ? 'break' : 'focus'
  set({ mode: next, endsAt: null, left: (next === 'focus' ? state.focusMinutes : state.breakMinutes) * 60, done: { day: today(), count } })
  chime()
  const text = wasFocus ? `Xong phiên tập trung thứ ${count} hôm nay. Nghỉ ${state.breakMinutes} phút nhé!` : 'Hết giờ nghỉ. Quay lại học thôi!'
  if ('Notification' in window && Notification.permission === 'granted') new Notification('DevPath', { body: text, tag: 'devpath-timer' })
}

// Một nhịp mỗi giây cho mọi nơi đang hiện đồng hồ
setInterval(() => {
  if (!state.endsAt) return
  if (remaining(state) <= 0) finish()
  else { state = { ...state }; listeners.forEach(l => l()) }   // đối tượng mới để React vẽ lại số giây
}, 1000)

/** Ba tiếng "ting" ngắn, tạo bằng Web Audio (không cần file âm thanh). */
function chime() {
  try {
    const audio = new AudioContext()
    ;[0, 0.25, 0.5].forEach((at, i) => {
      const osc = audio.createOscillator(), gain = audio.createGain()
      osc.frequency.value = [880, 1046, 1318][i]
      gain.gain.setValueAtTime(0.0001, audio.currentTime + at)
      gain.gain.exponentialRampToValueAtTime(0.25, audio.currentTime + at + 0.02)
      gain.gain.exponentialRampToValueAtTime(0.0001, audio.currentTime + at + 0.4)
      osc.connect(gain).connect(audio.destination)
      osc.start(audio.currentTime + at); osc.stop(audio.currentTime + at + 0.45)
    })
  } catch { /* trình duyệt chặn âm thanh thì thôi */ }
}

export const useTimer = () => useSyncExternalStore(l => { listeners.add(l); return () => listeners.delete(l) }, () => state)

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
