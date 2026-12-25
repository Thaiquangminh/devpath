import { useState } from 'react'
import { Link } from 'react-router-dom'
import { Drill, type DrillItem } from './Drill'
import { fromCard, fromReview, fromWord, useFromMistake } from './items'
import { planToday, type Queue } from './plan'
import { cardsApi } from '@/api/cards'
import { englishMistakesApi } from '@/api/english/mistakes'
import { progressApi } from '@/api/english/progress'
import { vocabularyApi } from '@/api/english/vocabulary'
import { quizzesApi, type ReviewSummary } from '@/api/quizzes'
import { statsApi } from '@/api/stats'
import { topicsApi } from '@/api/topics'
import { urls } from '@/api/urls'
import { Bar, Empty, Failed, Loading, Page } from '@/components/ui'
import { useLoad } from '@/hooks/useLoad'
import { useTitle } from '@/hooks/useTitle'
import { localDate } from '@/lib/http'
import { readOwn, writeOwn } from '@/lib/own'
import { usePrefs } from '@/lib/prefs'
import { nodePath, nodeTitle } from '@/utils/node'

const sizes = [10, 20, 40]

/** Mỗi buổi chỉ lấy câu của vài chủ đề có nhiều câu đến hạn nhất, đủ lấp một buổi dài. */
const MAX_TOPICS = 4

/** Phút ước tính cho một mục: thẻ lật nhanh hơn câu phải đọc đề. */
const minutes = (items: DrillItem[]) => Math.max(1, Math.round(items.reduce((n, i) => n + (i.kind === 'flash' ? 0.25 : 0.75), 0)))

interface Source { id: string; name: string; queue: Queue<DrillItem> }

interface Loaded { sources: Source[]; failed: string[] }

const byDue = (a: { due: string | null }, b: { due: string | null }) => (a.due ?? '').localeCompare(b.due ?? '')

async function techQuestions(summary: ReviewSummary[], today: string): Promise<Queue<DrillItem>> {
  const topics = [...summary].sort((a, b) => b.due - a.due || b.fresh - a.fresh).slice(0, MAX_TOPICS)
  const lists = await Promise.all(topics.map(t => quizzesApi.review(t.topicId).then(qs => qs.map(q => ({ t, q, due: q.due })))))
  const all = lists.flat()
  return {
    due: all.filter(x => x.due !== null && x.due <= today).sort(byDue).map(x => fromReview(x.t, x.q)),
    fresh: all.filter(x => x.due === null).map(x => fromReview(x.t, x.q)),
  }
}

export default function Today() {
  useTitle('Học hôm nay')
  const mistakeItem = useFromMistake()
  const [round, setRound] = useState(0)
  const [items, setItems] = useState<DrillItem[]>()
  const { data, error } = useLoad<Loaded>(async () => {
    const today = localDate()
    const jobs: [string, string, Promise<Queue<DrillItem>>][] = [
      ['tech', 'Câu hỏi lập trình', quizzesApi.reviewSummary().then(s => techQuestions(s, today))],
      ['cards', 'Thẻ ghi nhớ', cardsApi.list().then(r => ({ due: r.cards.filter(c => c.due <= today).sort(byDue).map(fromCard) }))],
      ['vocab', 'Từ vựng tiếng Anh', vocabularyApi.list().then(r => ({ due: r.words.filter(w => w.due <= today).sort(byDue).map(fromWord) }))],
      ['mistakes', 'Câu tiếng Anh từng sai', englishMistakesApi.list().then(r => ({ due: r.items.filter(m => m.due <= today).map(mistakeItem) }))],
    ]
    // Một nguồn lỗi thì vẫn học được các nguồn còn lại
    const results = await Promise.allSettled(jobs.map(j => j[2]))
    if (results.every(r => r.status === 'rejected')) throw (results[0] as PromiseRejectedResult).reason
    return {
      sources: jobs.flatMap(([id, name], i) => { const r = results[i]; return r.status === 'fulfilled' ? [{ id, name, queue: r.value }] : [] }),
      failed: jobs.filter((_, i) => results[i].status === 'rejected').map(j => j[1].toLowerCase()),
    }
  }, [round])
  if (error) return <Failed error={error} />
  if (items) return <Page><Drill items={items} onExit={() => { setItems(undefined); setRound(r => r + 1) }} exitLabel="Về Học hôm nay" finish={<Finish />} /></Page>
  if (!data) return <Loading />
  return <Page><Setup {...data} onStart={setItems} /></Page>
}

interface Choice { size: number; off: string[] }

function Setup({ sources, failed, onStart }: Loaded & { onStart: (items: DrillItem[]) => void }) {
  const [choice, setChoice] = useState<Choice>(() => {
    const c = readOwn<Partial<Choice>>('today')
    return { size: sizes.includes(c?.size ?? 0) ? c!.size! : 20, off: Array.isArray(c?.off) ? c.off : [] }
  })
  const save = (c: Choice) => { setChoice(c); writeOwn('today', c) }
  const count = (s: Source) => s.queue.due.length + (s.queue.fresh?.length ?? 0)
  const usable = sources.filter(count)
  const plan = planToday(usable.filter(s => !choice.off.includes(s.id)).map(s => s.queue), choice.size)
  const due = sources.reduce((n, s) => n + s.queue.due.length, 0)
  return (
    <>
      <h1>Học hôm nay</h1>
      <p className="muted">Gom mọi thứ đến hạn ôn của cả hai môn vào một buổi ngắn. Trả lời xong câu nào, lịch ôn của câu đó được cập nhật ngay.</p>
      {failed.length > 0 && <p className="callout bad" role="alert">Chưa tải được: {failed.join(', ')}. Bạn vẫn học được phần còn lại.</p>}
      {!usable.length ? (
        <>
          <Empty mood="happy" title="Không có gì cần ôn"><p className="muted">Học một bài mới hoặc thêm một bộ từ, ngày mai sẽ có thứ để ôn.</p></Empty>
          <NextSteps />
        </>
      ) : (
        <section className="card">
          <h3>{due ? `${due} mục đến hạn` : 'Hôm nay không có mục đến hạn, ôn trước câu mới'}</h3>
          <div className="choices">
            {usable.map(s => {
              const on = !choice.off.includes(s.id)
              return (
                <label key={s.id} className={`choice ${on ? 'on' : ''}`}>
                  <input type="checkbox" checked={on} onChange={() => save({ ...choice, off: on ? [...choice.off, s.id] : choice.off.filter(x => x !== s.id) })} />
                  <b>{s.name}</b><small>{[s.queue.due.length && `${s.queue.due.length} đến hạn`, s.queue.fresh?.length && `${s.queue.fresh.length} câu mới`].filter(Boolean).join(', ')}</small>
                </label>
              )
            })}
          </div>
          <div className="actions">
            <label className="inline">Số mục
              <select value={choice.size} onChange={e => save({ ...choice, size: Number(e.target.value) })} style={{ width: 'auto' }}>{sizes.map(n => <option key={n}>{n}</option>)}</select>
            </label>
            <button className="btn" disabled={!plan.length} onClick={() => onStart(plan)}>Bắt đầu ({plan.length} mục, khoảng {minutes(plan)} phút)</button>
          </div>
        </section>
      )}
    </>
  )
}

/** Sau buổi ôn: hai mục tiêu ngày và việc nên làm tiếp. */
function Finish() {
  const { dailyGoal, enGoal } = usePrefs()
  const { data: stats } = useLoad(() => statsApi.get(), [], urls.stats())
  const { data: english } = useLoad(progressApi.summary, [])
  const Goal = ({ name, done, goal, note }: { name: string; done: number; goal: number; note: string }) => (
    <div className="tile"><small>{name}</small><b>{Math.min(done, goal)}/{goal}</b><span className="muted small">{note}</span><Bar value={Math.min(1, done / goal)} /></div>
  )
  return (
    <>
      <div className="tiles two-tiles">
        {stats && <Goal name="Mục tiêu lập trình" done={stats.today} goal={dailyGoal} note="Tính bài học và bài test, không tính ôn tập" />}
        {english && <Goal name="Mục tiêu tiếng Anh" done={english.todayActions} goal={enGoal} note="Mỗi từ, mỗi câu vừa ôn tính một lượt" />}
      </div>
      <NextSteps />
    </>
  )
}

function NextSteps() {
  const { data: topics } = useLoad(topicsApi.list, [], urls.topics)
  const current = topics?.find(t => t.done > 0 && t.next) ?? topics?.find(t => t.next)
  return (
    <ul className="cards compact">
      {current?.next && <li><Link to={nodePath(current.id, current.next)}><i className="avatar" aria-hidden>▶</i><span className="grow"><b>{nodeTitle(current.next)}</b><small>Học tiếp: {current.title}</small></span></Link></li>}
      <li><Link to="/en"><i className="avatar" aria-hidden>Aa</i><span className="grow"><b>Luyện tiếng Anh</b><small>Từ vựng, TOEIC, nghe, nói, viết</small></span></Link></li>
    </ul>
  )
}
