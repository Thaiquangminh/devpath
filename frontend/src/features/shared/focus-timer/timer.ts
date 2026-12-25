import { useSyncExternalStore } from 'react'

/** Đồng hồ Pomodoro: tập trung rồi nghỉ. Trạng thái dùng chung cả app và giữ qua lần tải lại trang. */
interface TimerState {
  mode: 'focus' | 'break'
  focusMinutes: number
  breakMinutes: number
  endsAt: number | null      // đang chạy: thời điểm hết giờ
  left: number               // đang dừng: số giây còn lại
  done: { day: string; count: number }   // số phiên tập trung đã xong hôm nay
}

export const key = 'devpath:timer'

export const today = () => new Date().toDateString()

const fresh: TimerState = { mode: 'focus', focusMinutes: 25, breakMinutes: 5, endsAt: null, left: 25 * 60, done: { day: today(), count: 0 } }

let state: TimerState = (() => { try { return { ...fresh, ...JSON.parse(localStorage.getItem(key) ?? '{}') } } catch { return fresh } })()

const listeners = new Set<() => void>()

function set(change: Partial<TimerState>) {
  state = { ...state, ...change }
  try { localStorage.setItem(key, JSON.stringify(state)) } catch { /* bỏ qua */ }
  listeners.forEach(l => l())
}

export const length = (s: TimerState) => (s.mode === 'focus' ? s.focusMinutes : s.breakMinutes) * 60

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
  if ('Notification' in window && Notification.permission === 'granted') new Notification('Miu', { body: text, tag: 'devpath-timer' })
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
