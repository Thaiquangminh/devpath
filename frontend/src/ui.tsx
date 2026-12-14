import { useEffect, useState, useCallback } from 'react'
import { motion } from 'framer-motion'
import { Link } from 'react-router-dom'

export function useLoad<T>(fn: () => Promise<T>, deps: unknown[]) {
  const [state, set] = useState<{ data?: T; error?: Error }>({})
  const [tick, setTick] = useState(0)
  useEffect(() => { set({}) }, deps) // eslint-disable-line
  useEffect(() => {
    let live = true
    fn().then(data => live && set({ data }), error => live && set({ error }))
    return () => { live = false }
  }, [...deps, tick]) // eslint-disable-line
  return { ...state, reload: useCallback(() => setTick(t => t + 1), []) }
}

export const Page = ({ children }: { children: React.ReactNode }) => (
  <motion.main className="page" initial={{ opacity: 0, y: 14 }} animate={{ opacity: 1, y: 0 }} transition={{ duration: .35, ease: 'easeOut' }}>{children}</motion.main>
)

export const Loading = () => <Page><div className="skeleton h1" /><div className="skeleton" /><div className="skeleton" /><div className="skeleton short" /></Page>

export const Failed = ({ error, back = '/' }: { error: Error; back?: string }) => (
  <Page><div className="card empty"><h2>Chưa mở được</h2><p>{error.message}</p><Link className="btn" to={back}>Quay lại</Link></div></Page>
)

export function Ring({ value, size = 64 }: { value: number; size?: number }) {
  const r = size / 2 - 5, c = 2 * Math.PI * r
  return (
    <div className="ring" style={{ width: size, height: size }}>
      <svg width={size} height={size}>
        <circle cx={size / 2} cy={size / 2} r={r} className="ring-bg" />
        <motion.circle cx={size / 2} cy={size / 2} r={r} className="ring-fg" strokeDasharray={c}
          initial={{ strokeDashoffset: c }} animate={{ strokeDashoffset: c * (1 - value) }} transition={{ duration: 1, ease: 'easeOut' }} />
      </svg>
      <span>{Math.round(value * 100)}%</span>
    </div>
  )
}

export function Celebrate() {
  return (
    <div className="confetti" aria-hidden>
      {Array.from({ length: 48 }, (_, i) => (
        <motion.i key={i} style={{ left: `${(i * 37) % 100}%`, background: ['#c96442', '#e3a857', '#5f8d6e', '#7d8fb3'][i % 4] }}
          initial={{ y: -20, rotate: 0, opacity: 1 }} animate={{ y: '100vh', rotate: 360 + i * 20, opacity: 0 }}
          transition={{ duration: 1.8 + (i % 7) * .25, delay: (i % 12) * .05, ease: 'easeIn' }} />
      ))}
    </div>
  )
}
