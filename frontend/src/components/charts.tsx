import { useEffect, useRef, useState } from 'react'

/* Biểu đồ SVG nhỏ, một chuỗi số liệu, một màu (màu nhấn). Có lớp hover/focus và bảng số liệu đi kèm. */

function useWidth<T extends HTMLElement>() {
  const ref = useRef<T>(null)
  const [width, setWidth] = useState(0)
  useEffect(() => {
    const el = ref.current
    if (!el) return
    const ro = new ResizeObserver(([e]) => setWidth(Math.round(e.contentRect.width)))
    ro.observe(el)
    return () => ro.disconnect()
  }, [])
  return [ref, width] as const
}

export interface LinePoint { label: string; value: number; detail?: string[] }

/**
 * Đường theo thời gian, thang 0–max (mặc định 0–100%). Đường kẻ mốc (ví dụ mục tiêu 80%) nét đứt màu chữ phụ.
 * Rê chuột hoặc dùng phím mũi tên để xem từng điểm.
 */
export function LineChart({ points, label, reference, height = 220, max = 100, unit = '%' }: { points: LinePoint[]; label: string; reference?: { value: number; name: string }; height?: number; max?: number; unit?: string }) {
  const [ref, width] = useWidth<HTMLDivElement>()
  const [active, setActive] = useState<number>()
  const m = { l: 36, r: 46, t: 14, b: 28 }
  const w = Math.max(0, width - m.l - m.r), h = height - m.t - m.b
  const x = (i: number) => m.l + (points.length < 2 ? w / 2 : (i * w) / (points.length - 1))
  const y = (v: number) => m.t + h - (Math.max(0, Math.min(max, v)) / max) * h
  const line = points.map((p, i) => `${i ? 'L' : 'M'}${x(i)},${y(p.value)}`).join('')
  const area = points.length > 1 ? `${line}L${x(points.length - 1)},${y(0)}L${x(0)},${y(0)}Z` : ''
  const last = points.length - 1
  // Nhãn trục x: điểm đầu, cuối và vài điểm giữa nếu đủ chỗ (mỗi nhãn ~56px)
  const every = Math.max(1, Math.ceil(points.length / Math.max(1, Math.floor(w / 56))))
  function pick(clientX: number, el: SVGSVGElement) {
    const px = clientX - el.getBoundingClientRect().left
    const i = points.length < 2 ? 0 : Math.round(((px - m.l) / w) * (points.length - 1))
    setActive(Math.max(0, Math.min(last, i)))
  }
  const a = active === undefined ? undefined : points[active]
  return (
    <div className="chart-wrap" ref={ref}>
      {width > 0 && (
        <svg className="chart" width={width} height={height} role="img" aria-label={label} tabIndex={0}
          onPointerMove={e => pick(e.clientX, e.currentTarget)} onPointerLeave={() => setActive(undefined)}
          onFocus={() => setActive(last)} onBlur={() => setActive(undefined)}
          onKeyDown={e => { if (e.key === 'ArrowLeft') setActive(i => Math.max(0, (i ?? last) - 1)); if (e.key === 'ArrowRight') setActive(i => Math.min(last, (i ?? last) + 1)) }}>
          <g className="grid">{[0, max / 2, max].map(v => <line key={v} x1={m.l} x2={m.l + w} y1={y(v)} y2={y(v)} />)}</g>
          <g className="axis">
            {[0, max / 2, max].map(v => <text key={v} x={m.l - 8} y={y(v) + 4} textAnchor="end">{v}{unit}</text>)}
            {points.map((p, i) => (i === 0 || i === last || i % every === 0) && (last - i >= every / 2 || i === last) &&
              <text key={i} x={x(i)} y={height - 8} textAnchor={i === 0 && points.length > 1 ? 'start' : i === last && points.length > 1 ? 'end' : 'middle'}>{p.label}</text>)}
          </g>
          {reference && <g className="ref">
            <line x1={m.l} x2={m.l + w} y1={y(reference.value)} y2={y(reference.value)} />
            <text x={m.l + w + 4} y={y(reference.value) + 4}>{reference.value}{unit}</text>
          </g>}
          {area && <path className="area" d={area} />}
          {points.length > 1 && <path className="line" d={line} />}
          {a && <line className="crosshair" x1={x(active!)} x2={x(active!)} y1={m.t} y2={m.t + h} />}
          {points.map((p, i) => <circle key={i} className={`pt ${i === active ? 'hot' : ''}`} cx={x(i)} cy={y(p.value)} r={i === active ? 6 : 4.5} />)}
          {points.length > 0 && active === undefined && <text className="end-label" x={x(last) + 10} y={y(points[last].value) + 4}>{points[last].value}{unit}</text>}
        </svg>
      )}
      {a && (
        <div className="chart-tip" style={{ left: Math.min(Math.max(x(active!), 80), width - 80), top: y(a.value) - 12 }} role="status">
          <b>{a.value}{unit}</b><small>{a.label}</small>{a.detail?.map(d => <small key={d}>{d}</small>)}
        </div>
      )}
      {reference && <p className="chart-note">Nét đứt: {reference.name} {reference.value}{unit}</p>}
    </div>
  )
}

export interface Column { label: string; value: number; detail?: string }

/** Cột theo thứ tự (ví dụ 8 tuần gần đây). Chỉ ghi số trên cột cao nhất và cột cuối; các cột khác xem khi rê chuột. */
export function ColumnChart({ bars, label, unit = '', height = 170 }: { bars: Column[]; label: string; unit?: string; height?: number }) {
  const [ref, width] = useWidth<HTMLDivElement>()
  const [active, setActive] = useState<number>()
  const m = { l: 8, r: 8, t: 22, b: 26 }
  const w = Math.max(0, width - m.l - m.r), h = height - m.t - m.b
  const max = Math.max(1, ...bars.map(b => b.value))
  const slot = bars.length ? w / bars.length : 0
  const bw = Math.min(24, slot * 0.6)
  const peak = bars.reduce((best, b, i) => b.value > bars[best].value ? i : best, 0)
  const last = bars.length - 1
  const path = (i: number, v: number) => {
    const bh = (v / max) * h
    if (bh <= 0) return ''
    const x0 = m.l + slot * i + (slot - bw) / 2, y0 = m.t + h, top = y0 - bh, r = Math.min(4, bh, bw / 2)
    return `M${x0},${y0}V${top + r}Q${x0},${top} ${x0 + r},${top}H${x0 + bw - r}Q${x0 + bw},${top} ${x0 + bw},${top + r}V${y0}Z`
  }
  const a = active === undefined ? undefined : bars[active]
  return (
    <div className="chart-wrap" ref={ref}>
      {width > 0 && (
        <svg className="chart" width={width} height={height} role="img" aria-label={label}>
          <line className="baseline" x1={m.l} x2={m.l + w} y1={m.t + h} y2={m.t + h} />
          {bars.map((b, i) => (
            <g key={i} className={i === active ? 'col hot' : 'col'}>
              <path className="col-bar" d={path(i, b.value)} />
              {(i === peak || i === last) && b.value > 0 && active === undefined &&
                <text className="cap" x={m.l + slot * i + slot / 2} y={m.t + h - (b.value / max) * h - 6} textAnchor="middle">{b.value}</text>}
              <text className="axis-x" x={m.l + slot * i + slot / 2} y={height - 8} textAnchor="middle">{b.label}</text>
              <rect className="hit" x={m.l + slot * i} y={m.t} width={slot} height={h} tabIndex={0} aria-label={`${b.label}: ${b.value}${unit}`}
                onPointerEnter={() => setActive(i)} onPointerLeave={() => setActive(undefined)} onFocus={() => setActive(i)} onBlur={() => setActive(undefined)} />
            </g>
          ))}
        </svg>
      )}
      {a && (
        <div className="chart-tip" style={{ left: Math.min(Math.max(m.l + slot * active! + slot / 2, 70), width - 70), top: m.t + h - (a.value / max) * h - 10 }} role="status">
          <b>{a.value}{unit}</b><small>{a.detail ?? a.label}</small>
        </div>
      )}
    </div>
  )
}

/** Bảng số liệu của biểu đồ (ai không xem được biểu đồ vẫn đọc được số). */
export function DataTable({ head, rows }: { head: string[]; rows: (string | number)[][] }) {
  return (
    <details className="data-table">
      <summary>Xem dạng bảng</summary>
      <div className="table"><table><thead><tr>{head.map(h => <th key={h}>{h}</th>)}</tr></thead>
        <tbody>{rows.map((r, i) => <tr key={i}>{r.map((c, j) => <td key={j}>{c}</td>)}</tr>)}</tbody></table></div>
    </details>
  )
}
