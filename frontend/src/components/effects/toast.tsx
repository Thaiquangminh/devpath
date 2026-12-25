import { useEffect, useState } from 'react'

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
