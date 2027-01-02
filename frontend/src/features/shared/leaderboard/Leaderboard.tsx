import { useState } from 'react'
import { Link } from 'react-router-dom'
import { LeaderRow } from './rows'
import { type BoardSubject, type Leader, leaderboardApi, type Period } from '@/api/leaderboard'
import { Avatar, Empty, Page } from '@/components/ui'
import { useLoad } from '@/hooks/useLoad'
import { useTitle } from '@/hooks/useTitle'
import { usePrefs } from '@/lib/prefs'

const periods: [Period, string][] = [['week', 'Tuần này'], ['month', 'Tháng này'], ['all', 'Mọi lúc']]
const filters: [BoardSubject, string][] = [['all', 'Tất cả'], ['tech', 'Lập trình'], ['english', 'Tiếng Anh']]

// Khớp với PointRules.cs ở server
const rules = [
  ['Test cuối khóa, TOEIC đủ 200 câu', 500], ['Test lớn', 300], ['TOEIC phần nghe hoặc phần đọc', 250],
  ['IELTS Listening hoặc Reading đủ 40 câu', 200],
  ['Test tuần, thi thử lập trình, kiểm tra nhanh tiếng Anh', 100], ['Một part TOEIC, một phần IELTS', 50], ['Trắc nghiệm ngày', 20],
] as const

export default function LeaderboardPage() {
  useTitle('Bảng xếp hạng')
  const [period, setPeriod] = useState<Period>('week')
  const [subject, setSubject] = useState<BoardSubject>('all')
  const { mode } = usePrefs()
  const { data, error } = useLoad(() => leaderboardApi.get(period, subject), [period, subject])
  const podium = data && data.entries.length >= 3 ? data.entries.slice(0, 3) : []
  const rest = data?.entries.slice(podium.length) ?? []
  const above = data?.me && data.entries.filter(e => e.points > data.me!.points).at(-1)
  const english = subject === 'english' || (subject === 'all' && mode === 'english')

  return (
    <Page>
      <h1>Bảng xếp hạng</h1>
      <p className="muted">Làm bài test để lấy điểm và đua top với mọi người.{data?.endsAt && <> Kỳ này còn <b>{left(data.endsAt)}</b>.</>}</p>

      <div className="board-filters">
        <Seg label="Kỳ xếp hạng" items={periods} value={period} onChange={setPeriod} />
        <Seg label="Môn" items={filters} value={subject} onChange={setSubject} />
      </div>

      {error && <p className="callout bad" role="alert">{error.message}</p>}
      {!data && !error && <><div className="skeleton" /><div className="skeleton" /><div className="skeleton short" /></>}

      {data && (
        <section className="card my-rank" aria-label="Hạng của bạn">
          {data.me ? (
            <><b className="my-place">#{data.me.rank}</b>
              <span className="grow"><b>{data.me.points.toLocaleString('vi-VN')} điểm</b>
                <small className="muted">{above ? `Còn ${(above.points - data.me.points + 1).toLocaleString('vi-VN')} điểm nữa để vượt ${above.displayName}`
                  : data.me.rank === 1 ? 'Bạn đang dẫn đầu. Giữ vững nhé!' : `Trong ${data.players} người có điểm`}</small></span></>
          ) : <span className="grow"><b>Bạn chưa có điểm kỳ này</b><small className="muted">Làm đúng từ một nửa số câu trở lên là có tên trên bảng.</small></span>}
          <Link className="btn" to={english ? '/en/test' : '/'}>{english ? 'Kiểm tra nhanh' : 'Đi làm test'}</Link>
        </section>
      )}

      {data?.players === 0 && <Empty title="Chưa ai có điểm"><p className="muted">Người đầu tiên nộp bài sẽ đứng hạng nhất.</p></Empty>}
      {!!podium.length && <ol className="podium">{podium.map(e => <Step key={e.userId} entry={e} />)}</ol>}
      {data && !!data.players && (rest.length > 0 || data.me) && (
        <section className="card board-card">
          <ol className="board">
            {rest.map(e => <LeaderRow key={e.userId} entry={e} />)}
            {data.me && !data.entries.some(e => e.isMe) && <LeaderRow entry={data.me} />}
          </ol>
          {!rest.length && podium.length > 0 && <p className="muted small">Mới có ba người lên bảng. Rủ thêm bạn vào đua nhé!</p>}
        </section>
      )}

      {!!data?.previous.length && (
        <section className="card">
          <h3>{period === 'week' ? 'Top 3 tuần trước' : 'Top 3 tháng trước'}</h3>
          <ol className="board">{data.previous.map(e => <LeaderRow key={e.userId} entry={e} />)}</ol>
        </section>
      )}

      <details className="card">
        <summary>Cách tính điểm</summary>
        <ul className="plain point-rules">{rules.map(([name, max]) => <li key={name}><span>{name}</span><b>tối đa {max}</b></li>)}</ul>
        <p className="muted small">Điểm nhận được = điểm tối đa × tỉ lệ câu đúng. Đúng dưới một nửa thì chưa có điểm. Làm lại một bài đã làm được tối đa 70%, và mỗi bài chỉ tính lần cao nhất trong kỳ.
          Thi thử và kiểm tra nhanh tính một bài mỗi ngày; thi thử ít hơn 20 câu thì điểm tối đa giảm theo.</p>
      </details>
    </Page>
  )
}

function Step({ entry: e }: { entry: Leader }) {
  return (
    <li className={`step-${e.rank <= 3 ? e.rank : 3} ${e.isMe ? 'me' : ''}`}>
      <span className="medal" aria-label={`Hạng ${e.rank}`}>{['🥇', '🥈', '🥉'][e.rank - 1]}</span>
      <Avatar id={e.userId} name={e.displayName} version={e.avatar} size={e.rank === 1 ? 72 : 56} />
      <b>{e.displayName}{e.isMe && ' (bạn)'}</b>
      <strong>{e.points.toLocaleString('vi-VN')}</strong>
      <small>{e.tests} bài · đúng {e.accuracy}%</small>
    </li>
  )
}

function Seg<T extends string>({ label, items, value, onChange }: { label: string; items: [T, string][]; value: T; onChange: (v: T) => void }) {
  return <div className="seg" role="group" aria-label={label}>{items.map(([id, name]) => <button key={id} aria-pressed={value === id} onClick={() => onChange(id)}>{name}</button>)}</div>
}

function left(iso: string) {
  const hours = Math.max(0, (new Date(iso).getTime() - Date.now()) / 36e5)
  return hours >= 24 ? `${Math.floor(hours / 24)} ngày` : hours >= 1 ? `${Math.floor(hours)} giờ` : 'chưa tới một giờ'
}
