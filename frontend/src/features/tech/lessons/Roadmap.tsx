import { memo, useCallback, useState } from 'react'
import { Link, useParams } from 'react-router-dom'
import { type TopicDetail, topicsApi, type Week } from '@/api/topics'
import { urls } from '@/api/urls'
import { Bar, Failed, Icon, Loading, Page } from '@/components/ui'
import { NodeRow } from '@/features/tech/lessons/components/NodeRow'
import { useLoad } from '@/hooks/useLoad'
import { useTitle } from '@/hooks/useTitle'
import { nodePath } from '@/utils/node'

export default function Roadmap() {
  const { topic = '' } = useParams()
  const { data, error } = useLoad(() => topicsApi.get(topic), [topic], urls.topic(topic))
  useTitle(data?.title)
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
  const isOpen = (w: Week) => open[w.number] ?? w.number === (next?.week ?? 1)
  const allOpen = data.weeks.every(isOpen)
  const testOut = next && next.type === 'day' ? data.weeks.find(w => w.number === next.week)?.nodes.find(n => n.type === 'week') : undefined

  return (
    <Page>
      <Link to="/" className="back">Chủ đề</Link>
      <h1>{data.title}</h1>
      <p className="muted">{data.description}</p>
      <div className="summary">
        <span className="progress wide"><Bar value={all.length ? done / all.length : 0} /><small>{done}/{all.length} đã xong</small></span>
        {testOut?.status === 'locked' && <Link className="link" to={nodePath(topic, testOut)} title="Đạt từ 80% thì cả tuần được tính là xong">Thi vượt tuần {next!.week}</Link>}
        <Link className="link" to={`/t/${topic}/review`} title="Luyện lại câu hỏi test, không tính điểm">Ôn tập</Link>
        <Link className="link" to={`/t/${topic}/mock`} title="Đề ngẫu nhiên từ các tuần đã học, có đồng hồ, không ảnh hưởng lộ trình">Thi thử</Link>
        {next && <Link className="btn" to={nodePath(topic, next)}>Học tiếp</Link>}
      </div>

      <div className="weeks-head">
        <small className="muted">{data.weeks.length} tuần · {all.filter(n => n.type === 'day').length} bài · {all.filter(n => n.type !== 'day').length} bài test</small>
        <button className="link small-link" onClick={() => setOpen(Object.fromEntries(data.weeks.map(w => [w.number, !allOpen])))}>{allOpen ? 'Thu gọn tất cả' : 'Mở tất cả'}</button>
      </div>

      <div className="weeks">
        {data.weeks.map(w => <WeekCard key={w.number} topic={topic} week={w} best={data.best} current={w.number === next?.week} open={isOpen(w)} onToggle={toggle} />)}
      </div>
    </Page>
  )
}

// memo: mở một tuần thì 25 tuần còn lại không vẽ lại
const WeekCard = memo(function WeekCard({ topic, week, best, current, open, onToggle }: {
  topic: string; week: Week; best: Record<string, number>; current: boolean; open: boolean; onToggle: (week: number, value: boolean) => void
}) {
  const [mounted, setMounted] = useState(open) // chỉ dựng danh sách bài khi đã từng mở
  if (open && !mounted) setMounted(true)
  const count = week.nodes.filter(n => n.status === 'done').length
  // Đã xong, đang học, chưa mở nhìn khác hẳn nhau; 'free' là tuần quản trị viên xem trước được dù chưa học tới
  const state = count === week.nodes.length ? 'done' : week.nodes.every(n => n.status === 'locked') ? 'locked' : current ? 'current' : 'free'
  return (
    <section className={`week ${state} ${open ? 'open' : ''}`} style={{ '--i': Math.min(week.number, 8) } as React.CSSProperties}>
      <button className="week-head" onClick={() => onToggle(week.number, !open)} aria-expanded={open}
        title={state === 'locked' ? 'Hoàn thành các tuần trước để mở. Bấm để xem trước danh sách bài.' : undefined}>
        <span className="num">{state === 'done' ? '✓ ' : state === 'locked' ? <Icon name="lock" /> : null}Tuần {week.number}</span>
        <i aria-hidden />
        <span className="grow">{week.title}{state === 'current' && <span className="now">Đang học</span>}</span>
        {state === 'current' && <span className="week-meter" aria-hidden><Bar value={count / week.nodes.length} /></span>}
        <small>{state === 'done' ? 'Đã xong' : state === 'locked' ? 'Chưa mở' : `${count}/${week.nodes.length}`}</small>
      </button>
      <div className="fold" inert={!open}>
        <div>{mounted && week.focus && <p className="focus-line"><b>Trọng tâm:</b> {week.focus}</p>}{mounted && <ul className="list rows">{week.nodes.map((n, i) => <NodeRow key={n.id} index={i} topic={topic} node={n} best={best[n.id]} />)}</ul>}</div>
      </div>
    </section>
  )
})
