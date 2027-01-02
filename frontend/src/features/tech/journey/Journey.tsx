import { Link } from 'react-router-dom'
import { type TopicSummary, topicsApi } from '@/api/topics'
import { urls } from '@/api/urls'
import { Miu } from '@/components/miu'
import { Bar, Failed, Loading, Page } from '@/components/ui'
import { useLoad } from '@/hooks/useLoad'
import { useTitle } from '@/hooks/useTitle'
import { nodePath, nodeTitle } from '@/utils/node'
import { levelOf, skillsOf } from '@/utils/skills'
import { Radar } from './Radar'

const percent = (v: number) => `${Math.round(v * 100)}%`

export default function Journey() {
  useTitle('Hành trình lên Senior')
  const { data, error } = useLoad(topicsApi.list, [], urls.topics)
  if (error) return <Failed error={error} />
  if (!data) return <Loading />
  const skills = skillsOf(data)
  const level = levelOf(skills.map(s => s.value))
  // Gợi ý: mảng yếu nhất còn bài để học, ưu tiên khóa đang học dở
  const weakest = [...skills].sort((a, b) => a.value - b.value).find(s => s.topics.some(t => t.next))
  const topic = weakest && (weakest.topics.find(t => t.done > 0 && t.next) ?? weakest.topics.find(t => t.next))

  return (
    <Page>
      <header className="journey-head">
        <Miu mood={level.score >= 0.65 ? 'cheer' : level.score > 0 ? 'happy' : 'wave'} size={110} />
        <div>
          <p className="muted small">Hành trình lên Senior</p>
          <h1>{level.name} · {percent(level.score)}</h1>
          <p className="muted">{level.next ? `Còn ${percent(level.toNext)} nữa tới ${level.next}.` : 'Bạn đã đi hết các khóa. Giờ là lúc áp dụng vào việc thật.'}</p>
        </div>
      </header>

      {skills.length >= 3 && <section className="card journey-chart"><Radar points={skills} /></section>}

      {weakest && topic?.next && (
        <section className="review-banner">
          <span className="grow"><b>Bước tiếp theo: {weakest.name}</b><small>{topic.title} · {nodeTitle(topic.next)}</small></span>
          <Link className="btn" to={nodePath(topic.id, topic.next)}>Học ngay</Link>
        </section>
      )}

      <ul className="journey-areas">
        {skills.map(s => (
          <li key={s.id} className="card">
            <div className="row"><h3 className="grow">{s.name}</h3><b>{percent(s.value)}</b></div>
            <Bar value={s.value} />
            <ul>{s.topics.map((t: TopicSummary) => <li key={t.id}><Link to={`/t/${t.id}`}>{t.title}</Link><small>{t.done}/{t.total}</small></li>)}</ul>
          </li>
        ))}
      </ul>
      <p className="muted small">Cấp độ tính theo bài đã học trong Miu, không phải đánh giá năng lực. Kinh nghiệm làm dự án thật vẫn là phần quan trọng nhất.</p>
    </Page>
  )
}
