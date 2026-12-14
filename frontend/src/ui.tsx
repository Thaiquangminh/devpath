import { memo, useCallback, useEffect, useState } from 'react'
import { Link } from 'react-router-dom'
import { nodePath, peek, type Node } from './api'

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
    reload: useCallback(() => { set({}); setTick(t => t + 1) }, []),
  }
}

export const Page = ({ children, wide }: { children: React.ReactNode; wide?: boolean }) =>
  <main className={wide ? 'page wide' : 'page'}>{children}</main>

export const Loading = () => <Page><div className="skeleton h1" /><div className="skeleton" /><div className="skeleton" /><div className="skeleton short" /></Page>

export const Failed = ({ error, back = '/' }: { error: Error; back?: string }) => (
  <Page><div className="card empty"><h2>Chưa mở được</h2><p>{error.message}</p><Link className="btn" to={back}>Quay lại</Link></div></Page>
)

export const Bar = ({ value }: { value: number }) => <span className="meter"><i style={{ transform: `scaleX(${value})` }} /></span>

export const nodeTitle = (n: Node) => n.day ? `Ngày ${n.day}. ${n.title}` : n.title

/** Một dòng bài trong danh sách. */
export const NodeRow = memo(function NodeRow({ topic, node, best, index }: { topic: string; node: Node; best?: number; index: number }) {
  const inner = <><span className="status" aria-hidden>{node.status === 'done' ? '✓' : ''}</span><span className="grow">{nodeTitle(node)}</span>{best != null && <small>cao nhất {best}%</small>}{node.status === 'open' && <span className="go" aria-hidden>Học</span>}{node.status === 'locked' && <small>Chưa mở</small>}</>
  return (
    <li className={node.status} style={{ '--i': index } as React.CSSProperties}>
      {node.status === 'locked' ? <div aria-label={`${nodeTitle(node)} (chưa mở)`}>{inner}</div> : <Link to={nodePath(topic, node)}>{inner}</Link>}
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
