import { useEffect, useState } from 'react'
import { api } from '../lib/api'

/* ===== Pháo giấy ===== */
const colors = ['#6d4aff', '#ffb21e', '#17a865', '#ec3f55', '#1f9ff0', '#ff9f45']

/** Bắn pháo giấy bằng một canvas phủ toàn màn hình, tự gỡ sau ~2,5 giây. Tôn trọng "giảm chuyển động" của hệ điều hành. */
export function confetti(count = 90) {
  if (matchMedia('(prefers-reduced-motion: reduce)').matches) return
  const canvas = document.createElement('canvas')
  canvas.setAttribute('aria-hidden', 'true')
  canvas.style.cssText = 'position:fixed;inset:0;width:100%;height:100%;pointer-events:none;z-index:100'
  const dpr = devicePixelRatio || 1
  canvas.width = innerWidth * dpr; canvas.height = innerHeight * dpr
  document.body.append(canvas)
  const ctx = canvas.getContext('2d')!
  ctx.scale(dpr, dpr)
  const pieces = Array.from({ length: count }, () => ({
    x: innerWidth / 2 + (Math.random() - .5) * 200, y: innerHeight * 0.45,
    vx: (Math.random() - .5) * 16, vy: -Math.random() * 15 - 5,
    size: 6 + Math.random() * 6, rot: Math.random() * 6, vr: (Math.random() - .5) * .4,
    color: colors[Math.floor(Math.random() * colors.length)],
  }))
  const start = performance.now()
  const frame = (now: number) => {
    const t = now - start
    ctx.clearRect(0, 0, innerWidth, innerHeight)
    for (const p of pieces) {
      p.vy += .45; p.vx *= .99; p.x += p.vx; p.y += p.vy; p.rot += p.vr
      ctx.save(); ctx.translate(p.x, p.y); ctx.rotate(p.rot)
      ctx.globalAlpha = Math.max(0, 1 - t / 2500)
      ctx.fillStyle = p.color; ctx.fillRect(-p.size / 2, -p.size / 4, p.size, p.size / 2)
      ctx.restore()
    }
    if (t < 2500) requestAnimationFrame(frame); else canvas.remove()
  }
  requestAnimationFrame(frame)
}

/* ===== Toast ===== */
interface ToastItem { id: number; icon?: string; title: string; text?: string }
let toasts: ToastItem[] = []
let nextId = 1
const listeners = new Set<() => void>()
const emit = () => listeners.forEach(l => l())

/** Hiện thông báo nhỏ ở góc dưới bên phải, tự tắt sau vài giây. */
export function toast(title: string, text?: string, icon?: string) {
  const id = nextId++
  toasts = [...toasts, { id, icon, title, text }]
  emit()
  setTimeout(() => { toasts = toasts.filter(t => t.id !== id); emit() }, 5500)
}

export function Toasts() {
  const [, tick] = useState(0)
  useEffect(() => {
    const l = () => tick(n => n + 1)
    listeners.add(l)
    return () => { listeners.delete(l) }
  }, [])
  return (
    <div className="toasts" role="status" aria-live="polite">
      {toasts.map(t => (
        <div key={t.id} className="toast">
          {t.icon && <span className="toast-icon" aria-hidden>{t.icon}</span>}
          <span><b>{t.title}</b>{t.text && <small>{t.text}</small>}</span>
        </div>
      ))}
    </div>
  )
}

/**
 * Theo dõi huy hiệu: sau mỗi lần ghi dữ liệu học, so với danh sách đã có. Huy hiệu mới thì bắn pháo giấy và báo.
 * Lần đầu mở app chỉ ghi nhận mốc, không báo (kẻo báo lại các huy hiệu cũ).
 */
export function BadgeWatcher({ userId }: { userId: number }) {
  useEffect(() => {
    const key = `devpath:badges:${userId}`
    let known: Set<string> | null = (() => { try { const v = localStorage.getItem(key); return v ? new Set(JSON.parse(v)) : null } catch { return null } })()
    let busy = false
    async function check() {
      if (busy) return
      busy = true
      try {
        const stats = await api.stats()
        const earned = stats.badges.filter(b => b.earned)
        if (known) {
          const fresh = earned.filter(b => !known!.has(b.id))
          fresh.forEach((b, i) => setTimeout(() => toast(`Huy hiệu mới: ${b.title}`, b.description, b.icon), i * 700))
          if (fresh.length) confetti(140)
        }
        known = new Set(earned.map(b => b.id))
        try { localStorage.setItem(key, JSON.stringify([...known])) } catch { /* bỏ qua */ }
      } catch { /* mạng lỗi thì lần sau kiểm tra tiếp */ } finally { busy = false }
    }
    check()
    // Đợi một chút cho dữ liệu vừa ghi lưu xong rồi mới hỏi
    const onChange = () => setTimeout(check, 300)
    addEventListener('devpath:changed', onChange)
    return () => removeEventListener('devpath:changed', onChange)
  }, [userId])
  return null
}
