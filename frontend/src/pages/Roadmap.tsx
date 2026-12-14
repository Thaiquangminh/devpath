import { useState } from 'react'
import { AnimatePresence, motion } from 'framer-motion'
import { Link, useParams } from 'react-router-dom'
import { api, nodePath, type Node } from '../api'
import { Failed, Loading, Page, Ring, useLoad } from '../ui'

const icon = (n: Node) => n.status === 'done' ? '✓' : n.status === 'locked' ? '🔒' : n.type === 'day' ? '▶' : '★'

export default function Roadmap() {
  const { topic = '' } = useParams()
  const { data, error } = useLoad(() => api.topic(topic), [topic])
  const [open, setOpen] = useState<Record<number, boolean>>({})
  if (error) return <Failed error={error} />
  if (!data) return <Loading />

  const all = data.weeks.flatMap(w => w.nodes)
  const next = all.find(n => n.status !== 'done')
  const done = all.filter(n => n.status === 'done').length
  // Thi vượt: chỉ cho test tuần của tuần đang học
  const testOut = next && next.type === 'day' ? data.weeks.find(w => w.number === next.week)?.nodes.find(n => n.type === 'week') : undefined

  return (
    <Page>
      <Link to="/" className="back">← Chủ đề</Link>
      <div className="title-row"><div><h1>{data.title}</h1><p className="muted">{done}/{all.length} chặng đã xong</p></div><Ring value={done / all.length} size={84} /></div>
      {next && (
        <motion.div className="card next" initial={{ scale: .97, opacity: 0 }} animate={{ scale: 1, opacity: 1 }} transition={{ delay: .15 }}>
          <div><span className="eyebrow">Tiếp theo · Tuần {next.week}</span><h3>{next.day ? `Ngày ${next.day}: ` : ''}{next.title}</h3></div>
          <div className="actions">
            {testOut && <Link className="btn ghost" to={nodePath(topic, testOut)} title="Đạt từ 80% thì cả tuần được tính là xong">Thi vượt tuần {next.week}</Link>}
            <Link className="btn" to={nodePath(topic, next)}>Vào học →</Link>
          </div>
        </motion.div>
      )}
      <ol className="weeks">
        {data.weeks.map(w => {
          const count = w.nodes.filter(n => n.status === 'done').length
          const isOpen = open[w.number] ?? w.number === (next?.week ?? 1)
          const state = count === w.nodes.length ? 'done' : w.nodes.every(n => n.status === 'locked') ? 'locked' : 'open'
          return (
            <motion.li key={w.number} className={`week ${state}`} initial={{ opacity: 0, x: -12 }} whileInView={{ opacity: 1, x: 0 }} viewport={{ once: true }}>
              <span className="dot">{state === 'done' ? '✓' : w.number}</span>
              <div className="card">
                <button className="week-head" onClick={() => setOpen({ ...open, [w.number]: !isOpen })} aria-expanded={isOpen}>
                  <span><b>Tuần {w.number} · {w.title}</b><small>{w.focus}</small></span>
                  <span className="pill">{count}/{w.nodes.length}</span>
                </button>
                <AnimatePresence initial={false}>
                  {isOpen && (
                    <motion.ul initial={{ height: 0 }} animate={{ height: 'auto' }} exit={{ height: 0 }} className="nodes">
                      {w.nodes.map(n => {
                        const inner = <><span className="ico">{icon(n)}</span><span className="grow">{n.day ? <><em>Ngày {n.day}</em> {n.title}</> : <strong>{n.title}</strong>}</span>{data.best[n.id] != null && <small>cao nhất {data.best[n.id]}%</small>}</>
                        return <li key={n.id} className={`node ${n.status} ${n.type}`}>{n.status === 'locked' ? <div title="Hoàn thành các chặng trước để mở">{inner}</div> : <Link to={nodePath(topic, n)}>{inner}</Link>}</li>
                      })}
                    </motion.ul>
                  )}
                </AnimatePresence>
              </div>
            </motion.li>
          )
        })}
      </ol>
    </Page>
  )
}
