import { Link } from 'react-router-dom'
import { LeaderRow } from './rows'
import { leaderboardApi } from '@/api/leaderboard'
import { Icon } from '@/components/ui'
import { useLoad } from '@/hooks/useLoad'

/** Bản thu gọn của bảng xếp hạng tuần: năm người đứng đầu và hạng của tôi. */
export function LeaderboardCard() {
  const { data, error } = useLoad(() => leaderboardApi.get('week', 'all'), [])
  const top = data?.entries.slice(0, 5) ?? []
  return (
    <section className="card">
      <div className="rail-head"><h3><Icon name="podium" /> Đua top tuần này</h3><Link className="more" to="/leaderboard">Xem tất cả</Link></div>
      {error && <p className="callout bad">{error.message}</p>}
      {!data && !error && <div className="skeleton" />}
      {data && !top.length && <p className="muted small">Tuần này chưa ai có điểm. Làm một bài test để mở hàng!</p>}
      {data && !!top.length && (
        <ol className="board">
          {top.map(e => <LeaderRow key={e.userId} entry={e} />)}
          {data.me && !top.some(e => e.isMe) && <LeaderRow entry={data.me} />}
        </ol>
      )}
    </section>
  )
}
