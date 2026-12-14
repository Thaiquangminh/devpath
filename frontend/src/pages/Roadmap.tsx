import { memo, useCallback, useState } from 'react'
import { Link, useParams } from 'react-router-dom'
import { api, nodePath, urls, type TopicDetail, type Week } from '../api'
import { Bar, Failed, Loading, NodeRow, Page, useLoad } from '../ui'

export default function Roadmap() {
  const { topic = '' } = useParams()
  const { data, error } = useLoad(() => api.topic(topic), [topic], urls.topic(topic))
  if (error) return <Failed error={error} />
  if (!data) return <Loading />
  return <Plan topic={topic} data={data} />
}

function Plan({ topic, data }: { topic: string; data: TopicDetail }) {
  const [open, setOpen] = useState<Record<number, boolean>>({})
  const all = data.weeks.flatMap(w => w.nodes)
  const next = all.find(n => n.status !== 'done')
  const done = all.filter(n => n.status === 'done').length
  // Thi vượt: chỉ cho test tuần của tuần đang học
  const toggle = useCallback((week: number, value: boolean) => setOpen(o => ({ ...o, [week]: value })), [])
  const testOut = next && next.type === 'day' ? data.weeks.find(w => w.number === next.week)?.nodes.find(n => n.type === 'week') : undefined

  return (
    <Page>
      <Link to="/" className="back">Chủ đề</Link>
      <h1>{data.title}</h1>
      <p className="muted">{data.description}</p>
      <div className="summary">
        <span className="progress wide"><Bar value={all.length ? done / all.length : 0} /><small>{done}/{all.length} đã xong</small></span>
        {testOut && <Link className="link" to={nodePath(topic, testOut)} title="Đạt từ 80% thì cả tuần được tính là xong">Thi vượt tuần {next!.week}</Link>}
        {next && <Link className="btn" to={nodePath(topic, next)}>Học tiếp</Link>}
      </div>

      <div className="weeks">
        {data.weeks.map(w => <WeekCard key={w.number} topic={topic} week={w} best={data.best} open={open[w.number] ?? w.number === (next?.week ?? 1)} onToggle={toggle} />)}
      </div>
    </Page>
  )
}

// memo: mở một tuần thì 25 tuần còn lại không vẽ lại
const WeekCard = memo(function WeekCard({ topic, week, best, open, onToggle }: {
  topic: string; week: Week; best: Record<string, number>; open: boolean; onToggle: (week: number, value: boolean) => void
}) {
  const [mounted, setMounted] = useState(open) // chỉ dựng danh sách bài khi đã từng mở
  if (open && !mounted) setMounted(true)
  const count = week.nodes.filter(n => n.status === 'done').length
  return (
    <section className={`week ${week.nodes.every(n => n.status === 'locked') ? 'locked' : ''} ${open ? 'open' : ''}`} style={{ '--i': Math.min(week.number, 8) } as React.CSSProperties}>
      <button className="week-head" onClick={() => onToggle(week.number, !open)} aria-expanded={open}>
        <span className="num">Tuần {week.number}</span>
        <i aria-hidden />
        <span className="grow">{week.title}</span>
        <small>{count === week.nodes.length ? 'Đã xong' : `${count}/${week.nodes.length}`}</small>
      </button>
      <div className="fold" inert={!open}>
        <div>{mounted && <ul className="list rows">{week.nodes.map((n, i) => <NodeRow key={n.id} index={i} topic={topic} node={n} best={best[n.id]} />)}</ul>}</div>
      </div>
    </section>
  )
})
