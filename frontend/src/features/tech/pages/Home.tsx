import { Link } from 'react-router-dom'
import { api, nodePath, refPath, urls, type Stats } from '../../../lib/api'
import { useSession } from '../../../app/auth'
import { Heatmap } from '../../../components/Heatmap'
import { Hello } from '../../../components/Hello'
import { usePrefs } from '../../../lib/prefs'
import { FocusTimer } from '../timer'
import { ago, Bar, Empty, Failed, Icon, Loading, nodeTitle, Page, Ring, Tile, useLoad, useTitle } from '../../../components/ui'

export default function Home() {
  useTitle()
  const { user } = useSession()
  const { data, error } = useLoad(api.topics, [], urls.topics)
  const { data: stats } = useLoad(api.stats, [], urls.stats())
  const { data: due } = useLoad(api.reviewSummary, [])
  const { data: cards } = useLoad(api.cardSummary, [])
  const { dailyGoal } = usePrefs()
  if (error) return <Failed error={error} />
  if (!data) return <Loading />
  // Đang học dở chủ đề nào thì đưa lên đầu; chưa học gì thì gợi ý chủ đề đầu tiên
  const current = data.find(t => t.done > 0 && t.next) ?? data.find(t => t.next)

  return (
    <Page wide>
      <div className="home">
        <div className="home-main">
          <Hello name={user.displayName} done={stats?.today} goal={dailyGoal} streak={stats?.streak} best={stats?.longestStreak} hint={current?.next ? nodeTitle(current.next) : undefined} />

          {current?.next && (
            <section className="next">
              <Ring value={current.total ? current.done / current.total : 0} />
              <div className="grow">
                <p className="kicker">{current.done ? 'Học tiếp' : 'Bắt đầu'}</p>
                <h2>{nodeTitle(current.next)}</h2>
                <p>{current.title}</p>
              </div>
              <Link className="btn" to={nodePath(current.id, current.next)}>Vào học</Link>
            </section>
          )}

          {due && due.length > 0 && (
            <section className="review-banner" aria-label="Cần ôn hôm nay">
              <span className="review-icon" aria-hidden>🧠</span>
              <span className="grow"><b>Ôn tập hôm nay</b>
                <small>{due.map(d => `${d.due ? `${d.due} câu đến hạn` : ''}${d.due && d.fresh ? ', ' : ''}${d.fresh ? `${d.fresh} câu mới` : ''}`).join(' · ')}</small></span>
              <Link className="btn ghost" to={`/t/${due[0].topicId}/review`}>Ôn ngay</Link>
            </section>
          )}

          {cards && cards.due > 0 && (
            <section className="review-banner" aria-label="Thẻ ghi nhớ đến hạn">
              <span className="review-icon" aria-hidden>🗂️</span>
              <span className="grow"><b>Thẻ ghi nhớ</b><small>{cards.due} thẻ đến hạn ôn hôm nay</small></span>
              <Link className="btn ghost" to="/cards">Ôn thẻ</Link>
            </section>
          )}

          <Today stats={stats} />
          <FocusTimer className="mobile-only" />

          <h2 className="label">Tất cả chủ đề</h2>
          <ul className="cards">
            {data.map((t, i) => {
              const inner = (
                <>
                  <i className="avatar" aria-hidden>{t.title[0]}</i>
                  <span className="grow"><b>{t.title}</b><small>{t.description}</small></span>
                  {t.status === 'ready' ? <span className="progress"><Bar value={t.total ? t.done / t.total : 0} /><small>{t.done}/{t.total}</small></span> : <small>Sắp mở</small>}
                </>
              )
              return <li key={t.id} className={t.status === 'ready' ? '' : 'locked'} style={{ '--i': i } as React.CSSProperties}>{t.status === 'ready' ? <Link to={`/t/${t.id}`}>{inner}</Link> : <div>{inner}</div>}</li>
            })}
          </ul>
          {data.length === 0 && (
            <Empty title="Chưa có chủ đề nào">
              <p className="muted">{user.isAdmin ? 'Thêm bài học đầu tiên bằng một file .md.' : 'Quản trị viên chưa thêm bài học nào.'}</p>
              {user.isAdmin && <Link className="btn" to="/library">Thêm bài học</Link>}
            </Empty>
          )}
        </div>

        <Rail stats={stats} />
      </div>
    </Page>
  )
}

/** Chuỗi ngày học và mục tiêu hôm nay. */
function Today({ stats }: { stats?: Stats }) {
  const { dailyGoal } = usePrefs()
  if (!stats) return <div className="tiles"><div className="tile skeleton-tile" /><div className="tile skeleton-tile" /><div className="tile skeleton-tile" /></div>
  const reached = stats.today >= dailyGoal
  return (
    <div className="tiles">
      <Tile label="Chuỗi ngày học" tone={stats.streak ? 'warm' : ''}
        value={<><Icon name="flame" /> {stats.streak} ngày</>}
        sub={stats.today ? 'Hôm nay đã học, giữ vững nhé!' : stats.streak ? 'Học một bài hôm nay để giữ chuỗi' : `Kỷ lục: ${stats.longestStreak} ngày`} />
      <Tile label="Mục tiêu hôm nay" tone={reached ? 'good' : ''} value={`${Math.min(stats.today, dailyGoal)}/${dailyGoal}`}
        sub={reached ? 'Đã đạt mục tiêu ✓' : <Link to="/settings">Đổi mục tiêu</Link>}>
        <Bar value={Math.min(1, stats.today / dailyGoal)} />
      </Tile>
      <Tile label="Bài đã xong" value={`${stats.lessonsDone}/${stats.lessons}`} sub={<Link to="/stats">Xem thống kê</Link>} />
    </div>
  )
}

/** Cột phải: lịch học, huy hiệu sắp đạt, bài đã đánh dấu, hoạt động gần đây. */
function Rail({ stats }: { stats?: Stats }) {
  const { data: notes } = useLoad(api.notes, [], urls.notes)
  const starred = notes?.filter(n => n.bookmarked).slice(0, 5) ?? []
  const earned = stats?.badges.filter(b => b.earned) ?? []
  // Huy hiệu gần đạt nhất trước
  const upcoming = stats?.badges.filter(b => !b.earned).sort((a, b) => b.progress / b.target - a.progress / a.target).slice(0, 3) ?? []

  return (
    <aside className="rail" aria-label="Tổng quan">
      <section className="card rail-card">
        <div className="rail-head"><h3>Lịch học</h3><Link to="/stats" className="more">Chi tiết</Link></div>
        {stats ? <Heatmap days={stats.days} weeks={15} /> : <div className="skeleton" style={{ height: 110 }} />}
        {stats && <p className="muted small">{stats.activeDays} ngày đã học · kỷ lục {stats.longestStreak} ngày liên tiếp</p>}
      </section>

      <section className="card rail-card">
        <div className="rail-head"><h3>Huy hiệu</h3><Link to="/stats#huy-hieu" className="more">{earned.length}/{stats?.badges.length ?? 0}</Link></div>
        {earned.length > 0 && <p className="badge-row" aria-label="Huy hiệu đã có">{earned.map(b => <span key={b.id} title={`${b.title}: ${b.description}`}>{b.icon}</span>)}</p>}
        {upcoming.map(b => (
          <div key={b.id} className="next-badge">
            <span className="badge-icon dim" aria-hidden>{b.icon}</span>
            <span className="grow"><b>{b.title}</b><small>{b.description} · {b.progress}/{b.target}</small><Bar value={b.progress / b.target} /></span>
          </div>
        ))}
      </section>

      <section className="card rail-card">
        <div className="rail-head"><h3>Đã đánh dấu</h3><Link to="/notes" className="more">Tất cả</Link></div>
        {starred.length === 0 && <p className="muted small">Bấm ☆ trong bài học để lưu bài cần xem lại.</p>}
        <ul className="rail-list">
          {starred.map(n => <li key={`${n.topicId}/${n.day}`}><Link to={`/t/${n.topicId}/day/${n.day}`}><span className="star-dot">★</span>Ngày {n.day}. {n.title}</Link></li>)}
        </ul>
      </section>

      <section className="card rail-card">
        <div className="rail-head"><h3>Gần đây</h3></div>
        {stats?.recent.length === 0 && <p className="muted small">Chưa có hoạt động.</p>}
        <ul className="timeline compact">
          {stats?.recent.slice(0, 5).map((r, i) => (
            <li key={i} className={r.kind}><span className="grow"><small>{ago(r.at)}</small><Link to={refPath(r.topicId, r.ref)}>{r.title}</Link></span></li>
          ))}
        </ul>
      </section>
    </aside>
  )
}
