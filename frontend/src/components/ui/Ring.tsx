import { useEffect, useState } from 'react'

export function Ring({ value }: { value: number }) {
  const [shown, set] = useState(0)
  // Đếm số chạy lên cùng lúc với vòng tròn
  useEffect(() => {
    let frame = 0
    const start = performance.now()
    const tick = (now: number) => {
      const t = Math.min(1, (now - start) / 700)
      set(value * (1 - (1 - t) ** 3))
      if (t < 1) frame = requestAnimationFrame(tick)
    }
    frame = requestAnimationFrame(tick)
    return () => cancelAnimationFrame(frame)
  }, [value])
  return (
    <div className="ring" role="img" aria-label={`Đã xong ${Math.round(value * 100)}%`}>
      <svg viewBox="0 0 100 100"><circle cx="50" cy="50" r="42" /><circle cx="50" cy="50" r="42" pathLength={100} strokeDasharray="100" strokeDashoffset={100 - shown * 100} /></svg>
      <b>{Math.round(shown * 100)}%</b>
    </div>
  )
}
