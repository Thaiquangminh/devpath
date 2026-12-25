import { Fragment } from 'react'
import { Link } from 'react-router-dom'
import { cardsApi } from '@/api/cards'
import { progressApi } from '@/api/english/progress'
import { quizzesApi } from '@/api/quizzes'
import { useLoad } from '@/hooks/useLoad'

/** Thẻ ở hai trang chủ: tổng số mục đến hạn của cả hai môn và lối vào buổi "Học hôm nay". Không có gì để ôn thì ẩn. */
export function TodayCard() {
  const { data: tech } = useLoad(quizzesApi.reviewSummary, [])
  const { data: cards } = useLoad(cardsApi.summary, [])
  const { data: english } = useLoad(progressApi.summary, [])
  const due = tech?.reduce((n, t) => n + t.due, 0) ?? 0
  const fresh = tech?.reduce((n, t) => n + t.fresh, 0) ?? 0
  const first = tech?.find(t => t.due || t.fresh)
  const parts: [number, string, string][] = [
    [due, 'câu hỏi', first ? `/t/${first.topicId}/review` : '/'],
    [due ? 0 : fresh, 'câu mới', first ? `/t/${first.topicId}/review` : '/'],
    [cards?.due ?? 0, 'thẻ', '/cards'],
    [english?.due ?? 0, 'từ vựng', '/en/vocab'],
    [english?.mistakesDue ?? 0, 'câu tiếng Anh sai', '/en/mistakes'],
  ]
  const shown = parts.filter(p => p[0] > 0)
  if (!shown.length) return null
  return (
    <section className="review-banner" aria-label="Học hôm nay">
      <span className="review-icon" aria-hidden>🧠</span>
      <span className="grow"><b>Học hôm nay</b>
        <small>{shown.map(([n, name, to], i) => <Fragment key={name}>{i > 0 && ', '}<Link to={to}>{n} {name}</Link></Fragment>)}</small></span>
      <Link className="btn" to="/today">Bắt đầu</Link>
    </section>
  )
}
