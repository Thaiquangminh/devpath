import { useEffect, useState } from 'react'
import { Link, useLocation } from 'react-router-dom'
import { notesApi } from '@/api/notes'
import { type Stats, statsApi } from '@/api/stats'
import { topicsApi } from '@/api/topics'
import { urls } from '@/api/urls'
import { Heatmap } from '@/components/charts/Heatmap'
import { Hello } from '@/components/miu'
import { Bar, Empty, Failed, Icon, Loading, Page, Ring, Tile } from '@/components/ui'
import { TodayCard } from '@/features/shared/daily-review'
import { FocusTimer } from '@/features/shared/focus-timer'
import { useLoad } from '@/hooks/useLoad'
import { useTitle } from '@/hooks/useTitle'
import { usePrefs } from '@/lib/prefs'
import { useSession } from '@/lib/session'
import { ago } from '@/utils/date'
import { nodePath, nodeTitle, refPath } from '@/utils/node'
import { fold } from '@/utils/text'

export default function Home() {
  useTitle()
  const { user } = useSession()
  const { data, error } = useLoad(topicsApi.list, [], urls.topics)
  const { data: stats } = useLoad(statsApi.get, [], urls.stats())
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

          <TodayCard />

          <Today stats={stats} />
          <FocusTimer className="mobile-only" />

          <TopicList topics={data} />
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

type Topic = Awaited<ReturnType<typeof topicsApi.list>>[number]

/** Chủ đề chia theo "đang học" và phần còn lại; nhiều chủ đề thì có ô lọc. */
function TopicList({ topics }: { topics: Topic[] }) {
  const [query, setQuery] = useState('')
  const { hash } = useLocation()
  useEffect(() => {
    if (hash === '#chu-de') document.getElementById('chu-de')?.scrollIntoView()
  }, [hash])
  const q = fold(query.trim())
  const found = q ? topics.filter(t => fold(`${t.title} ${t.description}`).includes(q)) : topics
  const started = found.filter(t => t.status === 'ready' && t.done > 0)
  // Chủ đề sắp mở xuống cuối
  const rest = [...found.filter(t => t.status === 'ready' && t.done === 0), ...found.filter(t => t.status !== 'ready')]

  const cards = (list: Topic[]) => (
    <ul className="cards">
      {list.map((t, i) => {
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
  )

  return (
    <div id="chu-de">
      {topics.length > 8 && <input type="search" className="topic-search" value={query} onChange={e => setQuery(e.target.value)} placeholder="Lọc chủ đề, ví dụ: aws, bảo mật…" aria-label="Lọc chủ đề" />}
      {started.length > 0 && <><h2 className="label">Đang học</h2>{cards(started)}</>}
      {rest.length > 0 && <><h2 className="label">{started.length ? 'Chủ đề khác' : 'Tất cả chủ đề'} ({rest.length})</h2>{cards(rest)}</>}
      {q && found.length === 0 && <p className="muted">Không có chủ đề nào khớp “{query.trim()}”.</p>}
    </div>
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
  const { data: notes } = useLoad(notesApi.list, [], urls.notes)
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
