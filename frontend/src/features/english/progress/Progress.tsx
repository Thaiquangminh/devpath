import { Link } from 'react-router-dom'
import { progressApi } from '@/api/english/progress'
import { Heatmap } from '@/components/charts/Heatmap'
import { ColumnChart, DataTable, LineChart } from '@/components/charts/charts'
import { Miu } from '@/components/miu'
import { Bar, Failed, Icon, Loading, Page, Tile } from '@/components/ui'
import { useLoad } from '@/hooks/useLoad'
import { useTitle } from '@/hooks/useTitle'

const kindNames: Record<string, string> = {
  review: 'lượt ôn từ', 'vocab-quiz': 'bài kiểm tra từ', read: 'lần đọc to', passage: 'bài đọc hiểu', talk: 'lượt nói với AI',
  grammar: 'bài ngữ pháp', dictation: 'bộ nghe chép', shadowing: 'bộ nói theo', test: 'lần thi thử', toeic: 'lần luyện TOEIC', ielts: 'lần luyện IELTS', 'ielts-writing': 'bài viết IELTS', 'ielts-speaking': 'câu trả lời IELTS', mistake: 'câu sai đã ôn', writing: 'bài viết',
}

const shortDate = (iso: string) => { const d = new Date(iso); return `${d.getDate()}/${d.getMonth() + 1}` }

export default function Progress() {
  useTitle('Tiến bộ tiếng Anh')
  const { data, error } = useLoad(progressApi.get, [])
  if (error) return <Failed error={error} back="/en" />
  if (!data) return <Loading />
  const practiced = data.skills.filter(s => s.score !== null)
  const weakest = practiced.length >= 2 ? practiced.reduce((a, b) => (a.score! <= b.score! ? a : b)) : undefined
  const weekLabels = data.words.addedByWeek.map((_, i) => i === 7 ? 'Tuần này' : `-${7 - i}`)
  return (
    <Page wide>
      <p className="back"><Link to="/en">Tiếng Anh</Link></p>
      <div className="hello">
        <Miu mood={data.streak >= 3 ? 'cheer' : data.streak ? 'happy' : 'think'} size={96} className="miu-enter" />
        <div className="bubble-say">
          <h1>Tiến bộ của bạn</h1>
          <p>{weakest ? `Kỹ năng nên luyện thêm: ${weakest.name.toLowerCase()} (${weakest.score}%).` : 'Luyện thêm vài kỹ năng để Miu biết bạn mạnh, yếu chỗ nào nhé.'}</p>
        </div>
      </div>

      <div className="tiles">
        <Tile label="Chuỗi ngày học" tone={data.streak ? 'warm' : ''} value={<><Icon name="flame" /> {data.streak} ngày</>} sub={`Kỷ lục ${data.longestStreak} ngày`} />
        <Tile label="Số ngày đã học" value={data.activeDays} sub="Trong khoảng một năm qua" />
        <Tile label="Từ đã thuộc" tone={data.words.known ? 'good' : ''} value={`${data.words.known}/${data.words.total}`} sub="Lần ôn sau cách từ 7 ngày trở lên" />
      </div>

      <div className="two" style={{ marginTop: 16 }}>
        <section className="card">
          <h3>Kỹ năng</h3>
          <p className="muted small">Điểm trung bình 10 lần luyện gần nhất của mỗi kỹ năng.</p>
          <div className="skill-bars" style={{ marginTop: 12 }}>
            {data.skills.map(s => (
              <div key={s.id} className="skill-bar" title={`${s.count} lần luyện`}>
                <span>{s.name}</span><Bar value={(s.score ?? 0) / 100} /><b>{s.score === null ? '–' : `${s.score}%`}</b>
              </div>
            ))}
          </div>
          <DataTable head={['Kỹ năng', 'Điểm', 'Số lần luyện']} rows={data.skills.map(s => [s.name, s.score === null ? 'chưa luyện' : `${s.score}%`, s.count])} />
        </section>

        <section className="card">
          <div className="rail-head"><h3>Điểm thi thử</h3><Link className="more" to="/en/test">Thi thử</Link></div>
          {data.tests.length === 0
            ? <p className="muted">Chưa có bài thi nào. Làm một đề 20 phút để có điểm đầu tiên.</p>
            : <>
              <LineChart label={`Điểm ${data.tests.length} lần thi thử gần nhất, lần cuối ${data.tests[data.tests.length - 1].percent}%`} reference={{ value: 80, name: 'mục tiêu' }}
                points={data.tests.map(t => ({ label: shortDate(t.at), value: t.percent, detail: [`Từ vựng ${t.vocab}%`, `Ngữ pháp ${t.grammar}%`, `Đọc ${t.reading}%`, `Nghe ${t.listening}%`] }))} />
              <DataTable head={['Ngày', 'Tổng', 'Từ vựng', 'Ngữ pháp', 'Đọc', 'Nghe']} rows={data.tests.map(t => [new Date(t.at).toLocaleDateString('vi-VN'), `${t.percent}%`, `${t.vocab}%`, `${t.grammar}%`, `${t.reading}%`, `${t.listening}%`])} />
            </>}
        </section>
      </div>

      <div className="two" style={{ marginTop: 16 }}>
        <section className="card">
          <h3>Từ vựng</h3>
          <p className="muted small">{data.words.new} từ mới, {data.words.learning} từ đang học, {data.words.known} từ đã thuộc.</p>
          <ColumnChart label="Số từ thêm mỗi tuần trong 8 tuần gần đây" unit=" từ" bars={data.words.addedByWeek.map((v, i) => ({ label: weekLabels[i], value: v, detail: i === 7 ? 'Thêm trong tuần này' : `Thêm ${7 - i} tuần trước` }))} />
          <p className="chart-note">Số từ thêm mỗi tuần, 8 tuần gần đây</p>
          <DataTable head={['Tuần', 'Số từ thêm']} rows={data.words.addedByWeek.map((v, i) => [i === 7 ? 'Tuần này' : `${7 - i} tuần trước`, v])} />
        </section>

        <section className="card">
          <h3>Lịch học</h3>
          <Heatmap days={data.days} weeks={20} steps={[5, 15, 30]} unit="lượt" />
          <ul className="plain" style={{ marginTop: 10 }}>
            {Object.entries(data.counts).sort((a, b) => b[1] - a[1]).map(([k, n]) => <li key={k} className="row"><span className="grow">{kindNames[k] ?? k}</span><b>{n}</b></li>)}
          </ul>
        </section>
      </div>
    </Page>
  )
}
