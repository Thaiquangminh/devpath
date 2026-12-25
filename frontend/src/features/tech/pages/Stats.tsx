import { Link } from 'react-router-dom'
import { api, nodePath, refPath, urls } from '../../../lib/api'
import { Heatmap } from '../../../components/Heatmap'
import { usePrefs } from '../../../lib/prefs'
import { ago, Bar, Failed, Icon, Loading, nodeTitle, Page, Tile, useLoad, useTitle } from '../../../components/ui'
import type { Badge } from '../../../lib/api'

const kindName = { theory: 'Xong lý thuyết', practice: 'Xong thực hành', quiz: 'Nộp test' } as const

export default function StatsPage() {
  useTitle('Thống kê')
  const { data, error } = useLoad(api.stats, [], urls.stats())
  const { dailyGoal } = usePrefs()
  if (error) return <Failed error={error} />
  if (!data) return <Loading />

  return (
    <Page wide>
      <h1>Thống kê học tập</h1>
      <p className="muted">Mỗi lần tick xong lý thuyết, thực hành hoặc nộp một bài test được tính là một việc.</p>

      <div className="tiles six">
        <Tile label="Chuỗi hiện tại" tone={data.streak ? 'warm' : ''} value={<><Icon name="flame" /> {data.streak} ngày</>} />
        <Tile label="Chuỗi dài nhất" value={`${data.longestStreak} ngày`} />
        <Tile label="Hôm nay" tone={data.today >= dailyGoal ? 'good' : ''} value={`${data.today} việc`} sub={`mục tiêu ${dailyGoal}`} />
        <Tile label="Số ngày đã học" value={data.activeDays} />
        <Tile label="Bài đã xong" value={`${data.lessonsDone}/${data.lessons}`} />
        <Tile label="Test đạt" value={`${data.quizzesPassed}/${data.quizzesTaken}`} sub={data.quizzesTaken ? `điểm TB ${data.averageScore}%` : 'chưa thi lần nào'} />
      </div>

      <section className="card">
        <h3>Lịch học 12 tháng qua</h3>
        <Heatmap days={data.days} />
      </section>

      <section className="card" id="huy-hieu">
        <h3>Huy hiệu <small className="muted">{data.badges.filter(b => b.earned).length}/{data.badges.length}</small></h3>
        <div className="badges">{data.badges.map(b => <BadgeCard key={b.id} badge={b} />)}</div>
      </section>

      <div className="two">
        <Leaderboard />
        <section className="card">
          <h3>Theo chủ đề</h3>
          {data.topics.length === 0 && <p className="muted">Chưa có chủ đề nào.</p>}
          {data.topics.map(t => (
            <div key={t.id} className="topic-stat">
              <div className="row"><Link className="grow" to={`/t/${t.id}`}><b>{t.title}</b></Link><small className="muted">{t.lessonsDone}/{t.lessons} bài</small></div>
              <Bar value={t.total ? t.done / t.total : 0} />
              {t.perWeek > 0 && t.finish && (
                <small className="pace">⚡ Tốc độ {t.perWeek} bài/tuần · dự kiến xong <b>{new Date(`${t.finish}T00:00`).toLocaleDateString('vi-VN')}</b> ({weeksLeft(t.finish)})</small>
              )}
              {t.perWeek === 0 && t.lessonsDone < t.lessons && t.lastActive && <small className="pace idle">Chưa học bài nào trong 14 ngày qua</small>}
              <small className="muted">
                {t.averageScore ? `Điểm test TB ${t.averageScore}% · ` : ''}
                {t.lastActive ? `Học lần cuối ${ago(t.lastActive)}` : 'Chưa bắt đầu'}
                {t.next && <> · Tiếp theo: <Link to={nodePath(t.id, t.next)}>{nodeTitle(t.next)}</Link></>}
              </small>
            </div>
          ))}
        </section>
      </div>

      <div>
        <section className="card">
          <h3>Hoạt động gần đây</h3>
          {data.recent.length === 0 && <p className="muted">Chưa có hoạt động. <Link to="/">Bắt đầu học</Link></p>}
          <ul className="timeline">
            {data.recent.map((r, i) => (
              <li key={i} className={r.kind}>
                <span className="grow"><small>{kindName[r.kind]} · {ago(r.at)}</small><Link to={refPath(r.topicId, r.ref)}>{r.title}</Link></span>
              </li>
            ))}
          </ul>
        </section>
      </div>
    </Page>
  )
}

function BadgeCard({ badge: b }: { badge: Badge }) {
  return (
    <div className={`badge ${b.earned ? 'earned' : ''}`} title={b.description}>
      <span className="badge-icon" aria-hidden>{b.icon}</span>
      <b>{b.title}</b>
      <small>{b.description}</small>
      {b.earned ? <small className="good-text">Đã đạt ✓</small> : <><Bar value={b.progress / b.target} /><small>{b.progress}/{b.target}</small></>}
    </div>
  )
}

/** Xếp hạng mọi tài khoản trong app theo số việc 7 ngày qua. */
function Leaderboard() {
  const { data, error } = useLoad(api.leaderboard, [])
  return (
    <section className="card">
      <h3><Icon name="trophy" /> Bảng xếp hạng tuần</h3>
      <p className="muted small">Số việc trong 7 ngày qua của mọi người dùng app.</p>
      {error && <p className="callout bad">{error.message}</p>}
      {!data && !error && <div className="skeleton" />}
      {data && (
        <ol className="board">
          {data.map(e => (
            <li key={e.rank} className={e.isMe ? 'me' : ''}>
              <span className={`rank r${e.rank}`}>{e.rank <= 3 ? ['🥇', '🥈', '🥉'][e.rank - 1] : e.rank}</span>
              <span className="grow"><b>{e.displayName}{e.isMe && ' (bạn)'}</b><small>🔥 {e.streak} ngày · học {e.activeDays}/30 ngày</small></span>
              <b className="score-num">{e.week}<small> việc</small></b>
            </li>
          ))}
        </ol>
      )}
      {data?.length === 1 && <p className="muted small">Mới chỉ có mình bạn. Rủ bạn bè đăng ký cùng học nhé!</p>}
    </section>
  )
}

/** "khoảng 3 tháng nữa", "khoảng 5 tuần nữa"... */
function weeksLeft(iso: string) {
  const days = Math.max(0, Math.round((new Date(`${iso}T00:00`).getTime() - Date.now()) / 86400000))
  if (days < 14) return `còn ${days} ngày`
  if (days < 70) return `còn khoảng ${Math.round(days / 7)} tuần`
  return `còn khoảng ${Math.round(days / 30)} tháng`
}
