import { useEffect } from 'react'
import { statsApi } from '@/api/stats'
import { confetti, toast } from '@/components/effects'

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
        const stats = await statsApi.get()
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
