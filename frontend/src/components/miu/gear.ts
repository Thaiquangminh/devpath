import { useEffect } from 'react'
import { confetti, toast } from '@/components/effects'
import { setPrefs, usePrefs } from '@/lib/prefs'

/** Phụ kiện của Miu, mở khi chuỗi ngày học (của môn bất kỳ) đạt đủ số ngày. */
export const gears = [
  { id: 'scarf', name: 'Khăn quàng đỏ', days: 3 },
  { id: 'glasses', name: 'Kính tròn', days: 7 },
  { id: 'headphones', name: 'Tai nghe', days: 14 },
  { id: 'cap', name: 'Mũ tốt nghiệp', days: 30 },
  { id: 'crown', name: 'Vương miện', days: 60 },
] as const

export type Gear = typeof gears[number]['id']

export const isGear = (id: string): id is Gear => gears.some(g => g.id === id)

/**
 * Gọi ở nơi biết chuỗi ngày học (lời chào trang chủ). Chuỗi dài hơn mức đã ghi thì ghi lại;
 * vừa mở phụ kiện mới thì báo, bắn pháo giấy và cho Miu đeo luôn.
 */
export function useMiuUnlock(...streaks: (number | undefined)[]) {
  const { miuBest } = usePrefs()
  const best = Math.max(0, ...streaks.map(s => s ?? 0))
  useEffect(() => {
    if (best <= miuBest) return
    const fresh = gears.filter(g => g.days > miuBest && g.days <= best)
    setPrefs({ miuBest: best, ...(fresh.length ? { miuWear: fresh[fresh.length - 1].id } : {}) })
    if (fresh.length && miuBest > 0) {
      const g = fresh[fresh.length - 1]
      confetti(120)
      toast(`Miu có đồ mới: ${g.name}!`, `Bạn đã học liên tiếp ${g.days} ngày. Đổi đồ cho Miu trong Cài đặt.`, '🎁')
    }
  }, [best, miuBest])
}
