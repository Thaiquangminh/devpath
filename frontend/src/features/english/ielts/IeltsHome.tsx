import { useEffect } from 'react'
import { Link } from 'react-router-dom'
import { allDrafts, bandText, modeName } from './meta'
import { KINDS, type Kind } from './analyse'
import { PlanCard } from './PlanCard'
import { ieltsApi, type IeltsHistory, type IeltsSummary } from '@/api/english/ielts'
import { DataTable, LineChart } from '@/components/charts/charts'
import { Miu } from '@/components/miu'
import { TrackSwitch } from '@/components/TrackSwitch'
import { Empty, Failed, Loading, Page } from '@/components/ui'
import { useLoad } from '@/hooks/useLoad'
import { useTitle } from '@/hooks/useTitle'
import { setPrefs, usePrefs } from '@/lib/prefs'
import { nextUp } from './plan'
import { clock } from '@/utils/clock'
import { ago } from '@/utils/date'

const GUIDE: [string, string[]][] = [
  ['Listening', ['Đọc câu hỏi trước khi nghe, gạch từ khóa và đoán loại từ cần điền (số, tên, danh từ).', 'Đáp án thường được nói bằng từ đồng nghĩa; người nói hay đổi ý, hãy đợi câu chốt.', 'Đếm đúng giới hạn số từ và kiểm tra số ít, số nhiều, chính tả.']],
  ['Reading', ['Đọc tiêu đề và câu đầu mỗi đoạn để biết đoạn nào nói gì, rồi mới tìm đáp án.', 'FALSE là bài nói ngược lại; NOT GIVEN là bài không nói tới.', 'Mỗi passage khoảng 20 phút; câu khó thì đánh dấu, làm sau.']],
  ['Writing', ['Task 2 tính điểm gấp đôi Task 1: dành khoảng 40 phút cho Task 2.', 'Task 1 cần một câu tổng quan nêu xu hướng chính, không kể hết từng số.', 'Task 2 mỗi đoạn thân bài một ý chính, có giải thích và ví dụ.']],
  ['Speaking', ['Part 1 trả lời 2–3 câu, đừng chỉ nói một từ.', 'Part 2 dùng phút chuẩn bị ghi từ khóa cho từng gợi ý, rồi kể như một câu chuyện.', 'Part 3 nêu ý kiến, lý do, ví dụ, rồi nhìn thêm một góc khác.']],
]


/** Danh sách đề IELTS: bốn kỹ năng của từng đề, bài làm dở, lịch sử band. */
export default function IeltsHome() {
  useTitle('Luyện thi IELTS')
  const { data: tests, error } = useLoad(ieltsApi.list, [])
  const { data: history } = useLoad(ieltsApi.history, [])
  const { ieltsGoal } = usePrefs()
  useEffect(() => { setPrefs({ enTrack: 'ielts' }) }, [])   // vào trang nào thì đó là lộ trình đang theo
  if (error) return <Failed error={error} back="/en" />
  if (!tests) return <Loading />
  const drafts = allDrafts().filter(d => tests.some(t => t.id === d.id))
  return (
    <Page wide>
      <div className="row"><p className="back grow"><Link to="/en">Tiếng Anh</Link></p><TrackSwitch go /></div>
      <div className="hello">
        <Miu mood="cheer" size={96} gear="headphones" className="miu-enter" />
        <div className="bubble-say">
          <h1>Luyện thi IELTS</h1>
          <p>Đề theo dạng IELTS Academic: Listening 40 câu, Reading 40 câu, hai bài Writing và ba phần Speaking. Đề tự soạn, band là ước tính.</p>
        </div>
      </div>

      <PlanCard tests={tests} history={history ?? []} />

      <p><Link className="more" to="/en/grammar?nhom=IELTS">Học kiến thức IELTS: cách làm từng phần và bẫy hay gặp →</Link></p>

      {drafts.map(d => (
        <section key={`${d.id}:${d.mode}`} className="review-banner">
          <span className="review-icon" aria-hidden>📝</span>
          <span className="grow"><b>Làm tiếp {tests.find(t => t.id === d.id)!.title}: {modeName(d.mode)}</b><small>Đã trả lời {Object.values(d.draft.answers).filter(Boolean).length} câu, lưu {ago(new Date(d.draft.at).toISOString())}.</small></span>
          <Link className="btn" to={`/en/ielts/${d.id}/${d.mode}`}>Làm tiếp</Link>
        </section>
      ))}

      {!tests.length && <Empty title="Chưa có đề nào">Thêm file đề vào thư mục content/english/ielts rồi khởi động lại server.</Empty>}
      <div className="toeic-tests">
        {tests.map(t => <TestCard key={t.id} t={t} goal={ieltsGoal} />)}
      </div>

      {(['listening', 'reading'] as const).map(mode => {
        const done = (history ?? []).filter(h => h.mode === mode && h.band !== null).reverse()
        if (done.length < 2) return null
        const day = (h: (typeof done)[number]) => new Date(h.createdAt).toLocaleDateString('vi-VN', { day: 'numeric', month: 'numeric' })
        return (
          <section key={mode} className="card">
            <h3>Band {modeName(mode)} qua các lần làm</h3>
            <LineChart label={`Band ${modeName(mode)} ${done.length} lần, lần cuối ${done[done.length - 1].band}`} max={9} unit=""
              reference={ieltsGoal ? { value: ieltsGoal, name: 'mục tiêu' } : undefined}
              points={done.map(h => ({ label: day(h), value: h.band!, detail: [`Đúng ${h.score}/${h.total}`, h.title] }))} />
            <DataTable head={['Ngày', 'Đề', 'Đúng', 'Band']} rows={done.map(h => [day(h), h.title, `${h.score}/${h.total}`, bandText(h.band!)])} />
          </section>
        )
      })}

      <Drills tests={tests} history={history ?? []} />

      <section className="card ielts-guide">
        <h3>Cách làm từng kỹ năng</h3>
        {GUIDE.map(([name, tips]) => (
          <details key={name} className="better-answer"><summary>{name}</summary><ul>{tips.map(t => <li key={t}>{t}</li>)}</ul></details>
        ))}
      </section>

      {history && history.length > 0 && (
        <section className="card">
          <h3>Các lần làm gần đây</h3>
          <ul className="plain toeic-history">
            {history.slice(0, 15).map(h => (
              <li key={h.id}><Link to={`/en/ielts/attempt/${h.id}`} className="row">
                <b className="score-num">{h.band === null ? `${h.score}/${h.total}` : bandText(h.band)}</b>
                <span className="grow"><b>{h.title}: {modeName(h.mode)}</b><small className="muted">Đúng {h.score}/{h.total} câu, làm {clock(h.seconds)}</small></span>
                <small className="muted">{ago(h.createdAt)}</small>
              </Link></li>
            ))}
          </ul>
        </section>
      )}
    </Page>
  )
}

function TestCard({ t, goal }: { t: IeltsSummary; goal: number }) {
  const best = (label: string, band: number | null) => band === null ? label : `${label} (${bandText(band)}${goal && band >= goal ? ' ✓' : ''})`
  return (
    <article className="card toeic-test">
      <h3>{t.title}</h3>
      <p className="muted small">{t.description}{t.attempts ? ` Đã làm ${t.attempts} lần.` : ''}</p>
      <div className="actions">
        <Link className="btn" to={`/en/ielts/${t.id}/listening`}>{best('Listening', t.bestListening)}</Link>
        <Link className="btn" to={`/en/ielts/${t.id}/reading`}>{best('Reading', t.bestReading)}</Link>
        <Link className="btn ghost" to={`/en/ielts/${t.id}/writing`}>Writing</Link>
        <Link className="btn ghost" to={`/en/ielts/${t.id}/speaking`}>Speaking</Link>
      </div>
      <div className="part-chips" aria-label="Luyện từng phần, không tính giờ">
        {['l1', 'l2', 'l3', 'l4', 'r1', 'r2', 'r3'].map(m => <Link key={m} className="chip" to={`/en/ielts/${t.id}/${m}`}>{modeName(m)}</Link>)}
      </div>
    </article>
  )
}

/** Luyện riêng một dạng câu: mỗi lần mở lượt chưa làm tiếp theo, gom từ mọi đề. */
function Drills({ tests, history }: { tests: IeltsSummary[]; history: IeltsHistory[] }) {
  const all = tests.flatMap(t => t.drills.map(d => ({ ...d, testId: t.id })))
  if (!all.length) return null
  return (
    <section className="card" aria-label="Luyện theo dạng câu">
      <h3>Luyện theo dạng câu</h3>
      <ul className="plain ielts-tasks">
        {(Object.keys(KINDS) as Kind[]).map(kind => {
          const options = all.filter(d => d.kind === kind)
          const next = nextUp(options, history) as (typeof options)[number] | undefined
          if (!next) return null
          const done = history.filter(h => h.mode.endsWith(`-${kind}`))
          const total = done.reduce((n, h) => n + h.total, 0)
          return (
            <li key={kind}><Link to={`/en/ielts/${next.testId}/${next.mode}`} className="row">
              <span className="grow"><b>{KINDS[kind].name}</b><small className="muted">{options.reduce((n, d) => n + d.questions, 0)} câu từ {tests.length} đề{total ? `, bạn đúng ${Math.round(done.reduce((n, h) => n + h.score, 0) * 100 / total)}%` : ''}</small></span>
              <span className="chip">Luyện tiếp</span>
            </Link></li>
          )
        })}
      </ul>
    </section>
  )
}
