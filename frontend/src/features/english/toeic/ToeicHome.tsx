import { useEffect } from 'react'
import { Link } from 'react-router-dom'
import { allDrafts, modeName, PARTS } from './meta'
import { toeicApi, type ToeicHistory, type ToeicSummary } from '@/api/english/toeic'
import { DataTable, LineChart } from '@/components/charts/charts'
import { Miu } from '@/components/miu'
import { TrackSwitch } from '@/components/TrackSwitch'
import { Empty, Failed, Loading, Page } from '@/components/ui'
import { useLoad } from '@/hooks/useLoad'
import { useTitle } from '@/hooks/useTitle'
import { setPrefs, usePrefs } from '@/lib/prefs'
import { clock } from '@/utils/clock'
import { ago } from '@/utils/date'

const GOALS = [0, 450, 550, 650, 750, 850, 950]

/** Danh sách đề TOEIC: thi đầy đủ, từng phần, luyện từng Part, bài làm dở, lịch sử điểm. */
export default function ToeicHome() {
  useTitle('Luyện thi TOEIC')
  const { data: tests, error } = useLoad(toeicApi.list, [])
  const { data: history } = useLoad(toeicApi.history, [])
  const { toeicGoal } = usePrefs()
  useEffect(() => { setPrefs({ enTrack: 'toeic' }) }, [])   // vào trang nào thì đó là lộ trình đang theo
  if (error) return <Failed error={error} back="/en" />
  if (!tests) return <Loading />
  const drafts = allDrafts().filter(d => tests.some(t => t.id === d.id))
  const full = (history ?? []).filter(h => h.totalScaled !== null).slice().reverse()
  return (
    <Page wide>
      <div className="row"><p className="back grow"><Link to="/en">Tiếng Anh</Link></p><TrackSwitch go /></div>
      <div className="hello">
        <Miu mood="cheer" size={96} gear="headphones" className="miu-enter" />
        <div className="bubble-say">
          <h1>Luyện thi TOEIC</h1>
          <p>Mỗi đề 200 câu như thi thật: 100 câu nghe (Part 1–4, khoảng 45 phút) và 100 câu đọc (Part 5–7, 75 phút). Có bấm giờ, chấm điểm ngay và xem lại lời thoại, giải thích từng câu.</p>
        </div>
      </div>

      <p><Link className="more" to="/en/grammar?nhom=TOEIC">Học kiến thức TOEIC: cách làm từng phần và bẫy hay gặp →</Link></p>

      {drafts.map(d => {
        const t = tests.find(x => x.id === d.id)!
        return (
          <section key={`${d.id}:${d.mode}`} className="review-banner">
            <span className="review-icon" aria-hidden>📝</span>
            <span className="grow"><b>Làm tiếp {t.title}: {modeName(d.mode)}</b><small>Đã làm {Object.keys(d.draft.answers).length} câu, lưu {ago(new Date(d.draft.at).toISOString())}.</small></span>
            <Link className="btn" to={`/en/toeic/${d.id}/${d.mode}`}>Làm tiếp</Link>
          </section>
        )
      })}

      {!tests.length && <Empty title="Chưa có đề nào">Thêm file đề vào thư mục content/english/toeic rồi khởi động lại server.</Empty>}
      <div className="toeic-tests">
        {tests.map(t => <TestCard key={t.id} t={t} />)}
      </div>

      <section className="card">
        <div className="row">
          <h3 className="grow">Điểm các lần thi đầy đủ</h3>
          <label className="inline small">Mục tiêu
            <select value={toeicGoal} onChange={e => setPrefs({ toeicGoal: +e.target.value })}>
              {GOALS.map(g => <option key={g} value={g}>{g ? g : 'Chưa đặt'}</option>)}
            </select>
          </label>
        </div>
        {full.length ? (
          <>
            <LineChart label={`Điểm TOEIC ước tính ${full.length} lần thi đầy đủ, lần cuối ${full[full.length - 1].totalScaled}`} max={990} unit=""
              reference={toeicGoal ? { value: toeicGoal, name: 'mục tiêu' } : undefined}
              points={full.map(h => ({ label: new Date(h.createdAt).toLocaleDateString('vi-VN', { day: 'numeric', month: 'numeric' }), value: h.totalScaled!, detail: [`Nghe ${h.listeningScaled}, đọc ${h.readingScaled}`, h.title] }))} />
            <DataTable head={['Ngày', 'Đề', 'Nghe', 'Đọc', 'Tổng']} rows={full.map(h => [new Date(h.createdAt).toLocaleDateString('vi-VN'), h.title, h.listeningScaled!, h.readingScaled!, h.totalScaled!])} />
          </>
        ) : <p className="muted">Thi đầy đủ một đề để thấy điểm thang 990 và theo dõi tiến bộ ở đây.</p>}
      </section>

      {history && history.length > 0 && (
        <section className="card">
          <h3>Các lần làm gần đây</h3>
          <ul className="plain toeic-history">
            {history.slice(0, 15).map(h => <HistoryRow key={h.id} h={h} />)}
          </ul>
        </section>
      )}
    </Page>
  )
}

function TestCard({ t }: { t: ToeicSummary }) {
  return (
    <article className="card toeic-test">
      <div className="row">
        <div className="grow">
          <h3>{t.title}</h3>
          <p className="muted small">{t.description}</p>
        </div>
        <div className="best" aria-label={t.bestTotal ? `Điểm cao nhất ${t.bestTotal}` : 'Chưa thi đầy đủ'}>
          {t.bestTotal ? <><b>{t.bestTotal}</b><small>/990</small></> : <small className="muted">{t.attempts ? `${t.attempts} lần luyện` : 'Chưa làm'}</small>}
        </div>
      </div>
      <div className="actions">
        <Link className="btn" to={`/en/toeic/${t.id}/full`}>Thi đầy đủ, 2 giờ</Link>
        <Link className="btn ghost" to={`/en/toeic/${t.id}/listening`}>Phần nghe{t.bestListening ? ` (${t.bestListening})` : ''}</Link>
        <Link className="btn ghost" to={`/en/toeic/${t.id}/reading`}>Phần đọc{t.bestReading ? ` (${t.bestReading})` : ''}</Link>
      </div>
      <div className="part-chips" aria-label="Luyện từng Part">
        {[1, 2, 3, 4, 5, 6, 7].map(p => <Link key={p} className="chip" to={`/en/toeic/${t.id}/part${p}`} title={PARTS[p].hint}>Part {p}: {PARTS[p].name}</Link>)}
      </div>
    </article>
  )
}

function HistoryRow({ h }: { h: ToeicHistory }) {
  const main = h.totalScaled ?? h.listeningScaled ?? h.readingScaled
  return (
    <li><Link to={`/en/toeic/attempt/${h.id}`} className="row">
      <b className="score-num">{main ?? `${h.score}/${h.total}`}</b>
      <span className="grow"><b>{h.title}: {modeName(h.mode)}</b><small className="muted">{main !== null ? `Đúng ${h.score}/${h.total} câu, ` : ''}làm {clock(h.seconds)}</small></span>
      <small className="muted">{ago(h.createdAt)}</small>
    </Link></li>
  )
}
