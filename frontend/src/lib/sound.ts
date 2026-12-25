import { usePrefs } from './prefs'

/**
 * Âm thanh phản hồi, tạo bằng Web Audio (không cần file âm thanh). Tắt được trong Cài đặt.
 * Trình duyệt chỉ cho phát sau khi người dùng đã bấm gì đó trên trang, nên luôn gọi từ một thao tác.
 */
let ctx: AudioContext | undefined

let enabled = true

function audio() {
  if (!enabled || typeof AudioContext === 'undefined') return undefined
  ctx ??= new AudioContext()
  if (ctx.state === 'suspended') ctx.resume().catch(() => {})
  return ctx
}

/** Phát chuỗi nốt: [tần số Hz, bắt đầu (giây), độ dài (giây)]. */
function play(notes: [number, number, number][], type: OscillatorType = 'sine', volume = 0.12) {
  const a = audio()
  if (!a) return
  const now = a.currentTime
  for (const [freq, start, dur] of notes) {
    const osc = a.createOscillator()
    const gain = a.createGain()
    osc.type = type
    osc.frequency.value = freq
    gain.gain.setValueAtTime(0, now + start)
    gain.gain.linearRampToValueAtTime(volume, now + start + 0.015)
    gain.gain.exponentialRampToValueAtTime(0.0001, now + start + dur)
    osc.connect(gain).connect(a.destination)
    osc.start(now + start)
    osc.stop(now + start + dur + 0.05)
  }
}

export const sfx = {
  /** Trả lời đúng: hai nốt đi lên. */
  right: () => play([[784, 0, 0.12], [1175, 0.09, 0.22]], 'sine', 0.13),
  /** Trả lời sai: hai nốt trầm đi xuống, kèm rung nhẹ trên điện thoại. */
  wrong: () => { play([[233, 0, 0.16], [175, 0.12, 0.26]], 'triangle', 0.16); if (enabled) navigator.vibrate?.(60) },
  /** Hoàn thành bài: hợp âm rải. */
  done: () => play([[523, 0, 0.18], [659, 0.1, 0.18], [784, 0.2, 0.18], [1047, 0.3, 0.4]], 'sine', 0.12),
  /** Đúng liền nhiều câu: chuỗi nốt đi lên nhanh. */
  combo: () => play([[659, 0, 0.1], [784, 0.07, 0.1], [988, 0.14, 0.1], [1319, 0.21, 0.3]], 'triangle', 0.1),
  /** Bấm nút nhẹ. */
  tap: () => play([[660, 0, 0.05]], 'sine', 0.05),
}

/** Gắn vào gốc app để tôn trọng tùy chọn "Âm thanh" trong Cài đặt. */
export function useSoundPref() {
  enabled = usePrefs().sound
}
