import { useEffect, useRef } from 'react'
import type { Stats } from '@/api/stats'

const iso = (d: Date) => `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}-${String(d.getDate()).padStart(2, '0')}`

/** Lưới N tuần × 7 ngày (thứ Hai ở trên), giống lịch đóng góp của GitHub. */
export function Heatmap({ days, weeks = 53, steps = [1, 3, 5], unit = 'việc' }: { days: Stats['days']; weeks?: number; steps?: [number, number, number]; unit?: string }) {
  // Mức màu: 0, ≤ steps[0], ≤ steps[1], ≤ steps[2], nhiều hơn
  const level = (n: number) => n === 0 ? 0 : n <= steps[0] ? 1 : n <= steps[1] ? 2 : n <= steps[2] ? 3 : 4
  const today = new Date()
  const start = new Date(today.getFullYear(), today.getMonth(), today.getDate() - (weeks - 1) * 7)
  start.setDate(start.getDate() - ((start.getDay() + 6) % 7))   // lùi về thứ Hai
  const cells: { key: string; n: number; date: Date }[] = []
  for (const d = new Date(start); d <= today; d.setDate(d.getDate() + 1))
    cells.push({ key: iso(d), n: days[iso(d)] ?? 0, date: new Date(d) })
  const months = cells.filter((c, i) => c.date.getDate() <= 7 && c.date.getDay() === 1 && i > 0)
  // Màn hẹp: cuộn sẵn tới cuối để thấy những ngày gần nhất
  const wrap = useRef<HTMLDivElement>(null)
  useEffect(() => {
    if (wrap.current) wrap.current.scrollLeft = wrap.current.scrollWidth
  }, [weeks])
  return (
    <div ref={wrap} className="heat-wrap" style={{ '--weeks': weeks } as React.CSSProperties}>
      <div className="heat-months" aria-hidden>
        {months.map(c => <span key={c.key} style={{ gridColumn: Math.floor(cells.indexOf(c) / 7) + 1 }}>Th{c.date.getMonth() + 1}</span>)}
      </div>
      <div className="heat" role="img" aria-label={`Đã học ${Object.keys(days).length} ngày`}>
        {cells.map(c => <i key={c.key} className={`lv${level(c.n)}`} title={`${c.date.toLocaleDateString('vi-VN')}: ${c.n ? `${c.n} ${unit}` : 'không học'}`} />)}
      </div>
      <p className="heat-legend" aria-hidden>Ít <i /><i className="lv1" /><i className="lv2" /><i className="lv3" /><i className="lv4" /> Nhiều</p>
    </div>
  )
}
