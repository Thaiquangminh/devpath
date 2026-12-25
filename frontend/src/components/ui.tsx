import { memo, useCallback, useEffect, useRef, useState } from 'react'
import { confetti } from './effects'
import { sfx } from '../lib/sound'
import { Miu, type Mood } from './Miu'
import { Link } from 'react-router-dom'
import { nodePath, peek, type Node } from '../lib/api'


/** Tải dữ liệu; có sẵn trong bộ nhớ (cacheKey) thì hiện ngay, không nháy khung chờ. */
export function useLoad<T>(fn: () => Promise<T>, deps: unknown[], cacheKey?: string) {
  const id = JSON.stringify(deps)
  const [state, set] = useState<{ id?: string; data?: T; error?: Error }>({})
  const [tick, setTick] = useState(0)
  useEffect(() => {
    let live = true
    fn().then(data => live && set({ id, data }), error => live && set({ id, error }))
    return () => { live = false }
  }, [id, tick]) // eslint-disable-line
  const current = state.id === id ? state : {}
  return {
    data: current.data ?? (cacheKey ? peek<T>(cacheKey) : undefined),
    error: current.error,
    // Giữ dữ liệu cũ trên màn hình tới khi có bản mới, để trang không nháy và danh sách không nhảy về đầu
    reload: useCallback(() => setTick(t => t + 1), []),
  }
}

export const Page = ({ children, wide }: { children: React.ReactNode; wide?: boolean }) =>
  <main className={wide ? 'page wide' : 'page'}>{children}</main>

export const Loading = () => <Page><div className="skeleton h1" /><div className="skeleton" /><div className="skeleton" /><div className="skeleton short" /></Page>

export const Failed = ({ error, back = '/' }: { error: Error; back?: string }) => (
  <Page><Empty mood="sad" title="Chưa mở được"><p>{error.message}</p><Link className="btn" to={back}>Quay lại</Link></Empty></Page>
)

/** Trạng thái trống hoặc lỗi: Miu kèm lời nhắn và việc nên làm tiếp. */
export function Empty({ mood = 'think', title, children }: { mood?: Mood; title?: string; children?: React.ReactNode }) {
  return (
    <div className="card empty empty-miu">
      <Miu mood={mood} size={92} />
      <div>{title && <h3>{title}</h3>}{children}</div>
    </div>
  )
}

/**
 * Màn kết quả có Miu: đạt thì Miu nhảy mừng (và bắn pháo giấy), gần đạt thì vui, thấp thì Miu buồn động viên.
 * `tone` theo tỉ lệ đúng; dùng `toneOf(score, total)` nếu không có luật riêng.
 */
export function Result({ tone, children, celebrate = true }: { tone: Tone; children: React.ReactNode; celebrate?: boolean }) {
  useEffect(() => { if (tone === 'pass' && celebrate) { confetti(70); sfx.done() } }, [tone, celebrate])
  return (
    <div className={`score miu-score ${tone}`} role="status">
      <Miu mood={tone === 'pass' ? 'cheer' : tone === 'mid' ? 'happy' : 'sad'} size={104} className="miu-enter" />
      <div>{children}</div>
    </div>
  )
}
export type Tone = 'pass' | 'mid' | 'fail'
export const toneOf = (score: number, total: number, pass = 0.8): Tone => !total ? 'fail' : score / total >= pass ? 'pass' : score / total >= 0.5 ? 'mid' : 'fail'

export const Bar = ({ value }: { value: number }) => <span className="meter"><i style={{ transform: `scaleX(${value})` }} /></span>

export const nodeTitle = (n: Node) => n.day ? `Ngày ${n.day}. ${n.title}` : n.title

const kindLabel = { week: 'Test tuần', big: 'Test lớn', final: 'Cuối khóa', day: '' } as const

/** Một dòng bài trong danh sách. */
export const NodeRow = memo(function NodeRow({ topic, node, best, index }: { topic: string; node: Node; best?: number; index: number }) {
  const inner = <>
    <span className="status" aria-hidden>{node.status === 'done' ? '✓' : node.status === 'locked' ? <Icon name="lock" /> : ''}</span>
    <span className="grow">{nodeTitle(node)}{node.type !== 'day' && <span className={`kind kind-${node.type}`}>{kindLabel[node.type]}</span>}</span>
    {best != null && <small>cao nhất {best}%</small>}
    {node.status === 'open' && <span className="go" aria-hidden>{node.type === 'day' ? 'Học' : 'Làm test'}</span>}
  </>
  return (
    <li className={node.status} style={{ '--i': index } as React.CSSProperties}>
      {node.status === 'locked'
        ? <div aria-label={`${nodeTitle(node)} (chưa mở)`} title="Hoàn thành các bài phía trên để mở">{inner}</div>
        : <Link to={nodePath(topic, node)}>{inner}</Link>}
    </li>
  )
})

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

/** Tiêu đề tab trình duyệt. */
export function useTitle(title?: string) {
  useEffect(() => { document.title = title ? `${title} · Miu` : 'Miu · Học lập trình và tiếng Anh' }, [title])
}

/** Phím đang gõ vào ô nhập liệu thì không coi là phím tắt. */
export const isTyping = (e: KeyboardEvent) => {
  const t = e.target as HTMLElement
  return t.isContentEditable || /^(INPUT|TEXTAREA|SELECT)$/.test(t.tagName)
}

/** Phím tắt của một trang; tự bỏ qua khi đang gõ chữ, đang giữ Ctrl/Alt hoặc đang mở hộp thoại. */
export function useKeys(handler: (e: KeyboardEvent) => void) {
  const latest = useRef(handler)
  latest.current = handler
  useEffect(() => {
    const onKey = (e: KeyboardEvent) => {
      if (e.ctrlKey || e.metaKey || e.altKey || isTyping(e) || document.querySelector('dialog[open]')) return
      latest.current(e)
    }
    addEventListener('keydown', onKey)
    return () => removeEventListener('keydown', onKey)
  }, [])
}

/** "3 phút trước", "hôm qua", "12/3"... */
export function ago(iso: string) {
  const s = (Date.now() - new Date(iso).getTime()) / 1000
  if (s < 60) return 'vừa xong'
  if (s < 3600) return `${Math.floor(s / 60)} phút trước`
  if (s < 86400) return `${Math.floor(s / 3600)} giờ trước`
  if (s < 2 * 86400) return 'hôm qua'
  if (s < 7 * 86400) return `${Math.floor(s / 86400)} ngày trước`
  return new Date(iso).toLocaleDateString('vi-VN')
}

/** Tải một chuỗi về máy thành file. */
export function saveFile(name: string, text: string, type = 'text/plain') {
  const a = document.createElement('a')
  a.href = URL.createObjectURL(new Blob([text], { type }))
  a.download = name
  a.click()
  setTimeout(() => URL.revokeObjectURL(a.href), 1000)
}

const paths: Record<string, React.ReactNode> = {
  sound: <><path d="M11 5 6 9H3v6h3l5 4Z" /><path d="M15.5 8.5a5 5 0 0 1 0 7M18.5 5.5a9 9 0 0 1 0 13" /></>,
  ear: <><path d="M4 15v-3a8 8 0 0 1 16 0v3" /><rect x="3" y="14" width="5" height="7" rx="2" /><rect x="16" y="14" width="5" height="7" rx="2" /></>,
  pen: <><path d="M12 20h9M16.5 3.5a2.1 2.1 0 0 1 3 3L7 19l-4 1 1-4Z" /></>,
  abc: <><path d="M3 18 8 6l5 12M5 14h6M15 18v-8a3 3 0 0 1 6 0v8M15 14h6" /></>,
  mic: <><rect x="9" y="3" width="6" height="12" rx="3" /><path d="M5 11a7 7 0 0 0 14 0M12 18v3" /></>,
  chat: <><path d="M21 12a8 8 0 0 1-11.6 7.1L4 20l1-4.5A8 8 0 1 1 21 12Z" /></>,
  cards: <><rect x="3" y="6" width="14" height="14" rx="2" /><path d="M7 6V4a1 1 0 0 1 1-1h11a2 2 0 0 1 2 2v11a1 1 0 0 1-1 1h-2" /></>,
  target: <><circle cx="12" cy="12" r="9" /><circle cx="12" cy="12" r="5" /><circle cx="12" cy="12" r="1" /></>,
  more: <><circle cx="5" cy="12" r="1.5" /><circle cx="12" cy="12" r="1.5" /><circle cx="19" cy="12" r="1.5" /></>,
  exam: <><circle cx="12" cy="13" r="8" /><path d="M12 9v4l2.5 2M9 2h6" /></>,
  search: <><circle cx="11" cy="11" r="7" /><path d="m20 20-4-4" /></>,
  sun: <><circle cx="12" cy="12" r="4" /><path d="M12 2v2M12 20v2M4.9 4.9l1.4 1.4M17.7 17.7l1.4 1.4M2 12h2M20 12h2M4.9 19.1l1.4-1.4M17.7 6.3l1.4-1.4" /></>,
  moon: <path d="M20 14.5A8 8 0 0 1 9.5 4 8 8 0 1 0 20 14.5Z" />,
  auto: <><circle cx="12" cy="12" r="8" /><path d="M12 4a8 8 0 0 1 0 16Z" fill="currentColor" /></>,
  star: <path d="m12 3 2.7 5.6 6.1.9-4.4 4.3 1 6.1L12 17l-5.4 2.9 1-6.1-4.4-4.3 6.1-.9Z" />,
  flame: <path d="M12 22c4 0 7-2.7 7-6.6 0-3.3-2-5.6-4-7.4-.4 2-1.4 3.2-2.7 3.7.4-3.3-1-6.4-3.8-8.7.2 3.3-1.5 5.4-3 7.3A8.3 8.3 0 0 0 5 15.4C5 19.3 8 22 12 22Z" />,
  copy: <><rect x="9" y="9" width="12" height="12" rx="2" /><path d="M5 15H4a1 1 0 0 1-1-1V4a1 1 0 0 1 1-1h10a1 1 0 0 1 1 1v1" /></>,
  lock: <><rect x="5" y="11" width="14" height="10" rx="2" /><path d="M8 11V7a4 4 0 0 1 8 0v4" /></>,
  home: <><path d="m3 10 9-7 9 7v10a1 1 0 0 1-1 1h-5v-7H9v7H4a1 1 0 0 1-1-1Z" /></>,
  chart: <><path d="M4 20V10M10 20V4M16 20v-7M22 20H2" /></>,
  note: <><path d="M14 3H6a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V9Z" /><path d="M14 3v6h6M8 13h8M8 17h5" /></>,
  book: <><path d="M4 19.5A2.5 2.5 0 0 1 6.5 17H20V3H6.5A2.5 2.5 0 0 0 4 5.5Z" /><path d="M4 19.5A2.5 2.5 0 0 0 6.5 22H20v-5" /></>,
  logout: <><path d="M9 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h4M16 17l5-5-5-5M21 12H9" /></>,
  trophy: <><path d="M8 21h8M12 17v4M7 4h10v5a5 5 0 0 1-10 0Z" /><path d="M17 5h3v2a3 3 0 0 1-3 3M7 5H4v2a3 3 0 0 0 3 3" /></>,
  gear: <><circle cx="12" cy="12" r="3" /><path d="M19.4 15a1.7 1.7 0 0 0 .3 1.8l.1.1a2 2 0 1 1-2.8 2.8l-.1-.1a1.7 1.7 0 0 0-1.8-.3 1.7 1.7 0 0 0-1 1.5V21a2 2 0 1 1-4 0v-.1a1.7 1.7 0 0 0-1.1-1.5 1.7 1.7 0 0 0-1.8.3l-.1.1a2 2 0 1 1-2.8-2.8l.1-.1a1.7 1.7 0 0 0 .3-1.8 1.7 1.7 0 0 0-1.5-1H3a2 2 0 1 1 0-4h.1a1.7 1.7 0 0 0 1.5-1.1 1.7 1.7 0 0 0-.3-1.8l-.1-.1a2 2 0 1 1 2.8-2.8l.1.1a1.7 1.7 0 0 0 1.8.3H9a1.7 1.7 0 0 0 1-1.5V3a2 2 0 1 1 4 0v.1a1.7 1.7 0 0 0 1 1.5 1.7 1.7 0 0 0 1.8-.3l.1-.1a2 2 0 1 1 2.8 2.8l-.1.1a1.7 1.7 0 0 0-.3 1.8V9a1.7 1.7 0 0 0 1.5 1H21a2 2 0 1 1 0 4h-.1a1.7 1.7 0 0 0-1.5 1Z" /></>,
}
export const Icon = ({ name }: { name: keyof typeof paths }) =>
  <svg className="icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" aria-hidden>{paths[name]}</svg>


/** Ô số liệu nhỏ: chuỗi ngày, mục tiêu hôm nay... */
export const Tile = ({ label, value, sub, children, tone }: { label: string; value: React.ReactNode; sub?: React.ReactNode; children?: React.ReactNode; tone?: string }) => (
  <div className={`tile ${tone ?? ''}`}><small>{label}</small><b>{value}</b>{sub && <span className="muted small">{sub}</span>}{children}</div>
)
