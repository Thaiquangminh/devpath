const R = 100

/** Biểu đồ mạng nhện: mỗi đỉnh một mảng, càng xa tâm càng nhiều bài đã xong. */
export function Radar({ points }: { points: { id: string; name: string; value: number }[] }) {
  const at = (i: number, r: number) => {
    const angle = (i / points.length) * 2 * Math.PI - Math.PI / 2
    return [Math.cos(angle) * r, Math.sin(angle) * r] as const
  }
  const ring = (radius: (i: number) => number) => points.map((_, i) => at(i, radius(i)).join(',')).join(' ')
  return (
    <svg className="radar" viewBox="-180 -135 360 270" role="img" aria-label={points.map(p => `${p.name} ${Math.round(p.value * 100)}%`).join(', ')}>
      {[0.25, 0.5, 0.75, 1].map(step => <polygon key={step} className="radar-grid" points={ring(() => R * step)} />)}
      {points.map((p, i) => <line key={p.id} className="radar-grid" x2={at(i, R)[0]} y2={at(i, R)[1]} />)}
      <g className="radar-shape">
        {/* Giữ tối thiểu một chút để chưa học vẫn thấy hình */}
        <polygon points={ring(i => R * Math.max(0.04, points[i].value))} />
        {points.map((p, i) => { const [x, y] = at(i, R * Math.max(0.04, p.value)); return <circle key={p.id} cx={x} cy={y} r="4" /> })}
      </g>
      {points.map((p, i) => {
        const [x, y] = at(i, R + 16)
        return <text key={p.id} x={x} y={y} textAnchor={Math.abs(x) < 10 ? 'middle' : x > 0 ? 'start' : 'end'} dominantBaseline="middle">{p.name}</text>
      })}
    </svg>
  )
}
