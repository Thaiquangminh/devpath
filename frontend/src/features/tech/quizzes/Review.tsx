import { useMemo, useState } from 'react'
import { Link, useParams } from 'react-router-dom'
import { quizzesApi, type ReviewQuestion } from '@/api/quizzes'
import { topicsApi } from '@/api/topics'
import { urls } from '@/api/urls'
import { Markdown } from '@/components/markdown'
import { Inline, QuestionText } from '@/components/Question'
import { Bar, Failed, Loading, Page, Result, toneOf } from '@/components/ui'
import { useKeys } from '@/hooks/useKeys'
import { useLoad } from '@/hooks/useLoad'
import { useTitle } from '@/hooks/useTitle'
import { answered } from '@/lib/feedback'
import { localDate } from '@/lib/http'
import { shuffle } from '@/utils/random'

export interface Card { q: ReviewQuestion; order: number[]; topic: string }   // order: vị trí đáp án sau khi xáo

export const deal = (qs: ReviewQuestion[], topic: string): Card[] => shuffle(qs).map(q => ({ q, topic, order: shuffle(q.options.map((_, i) => i)) }))

export default function Review() {
  const { topic = '' } = useParams()
  const { data, error } = useLoad(() => quizzesApi.review(topic), [topic])
  const { data: detail } = useLoad(() => topicsApi.get(topic), [topic], urls.topic(topic))
  useTitle(`Ôn tập${detail ? ` · ${detail.title}` : ''}`)
  const [cards, setCards] = useState<Card[]>()
  if (error) return <Failed error={error} back={`/t/${topic}`} />
  if (!data) return <Loading />
  return (
    <Page>
      <p className="back"><Link to={`/t/${topic}`}>Lộ trình</Link>{detail && ` / ${detail.title}`}</p>
      {cards ? <Session key={cards.map(c => c.q.id).join()} cards={cards} onRestart={setCards} onExit={() => setCards(undefined)} />
        : <Setup questions={data} onStart={setCards} topic={topic} />}
    </Page>
  )
}

/** Câu chưa ôn lần nào, hoặc đã đến hạn ôn lại. */
const isDue = (q: ReviewQuestion, today: string) => q.due === null || q.due <= today

function Setup({ questions, onStart, topic }: { questions: ReviewQuestion[]; onStart: (c: Card[]) => void; topic: string }) {
  const today = localDate()
  const due = questions.filter(q => isDue(q, today))
  const wrong = questions.filter(q => q.stillWrong)
  const ever = questions.filter(q => q.wrong > 0)
  const [source, setSource] = useState<'due' | 'wrong' | 'ever' | 'all'>(due.length ? 'due' : wrong.length ? 'wrong' : 'all')
  const [size, setSize] = useState(10)
  const pool = source === 'due' ? due : source === 'wrong' ? wrong : source === 'ever' ? ever : questions
  const reviewed = questions.filter(q => q.due !== null).length
  const weeks = [...new Set(questions.map(q => q.week))].sort((a, b) => a - b)

  if (!questions.length) return (
    <div className="card empty">
      <h1>Ôn tập</h1>
      <p className="muted">Chưa có câu hỏi để ôn. Học xong một tuần hoặc làm một bài test, các câu hỏi sẽ xuất hiện ở đây.</p>
      <Link className="btn" to={`/t/${topic}`}>Về lộ trình</Link>
    </div>
  )
  return (
    <>
      <h1>Ôn tập</h1>
      <p className="muted">Luyện lại câu hỏi test, xem đáp án ngay sau mỗi câu. Không tính điểm, không ảnh hưởng lộ trình.</p>
      <div className="callout srs">
        <b>Ôn tập ngắt quãng.</b> Trả lời đúng thì lần sau gặp lại câu đó muộn hơn, sai thì gặp lại ngay. Miu tính riêng cho từng câu lúc bạn sắp quên (thuật toán FSRS) rồi hẹn ôn đúng lúc đó.
        {reviewed > 0 && <> Đã có <b>{reviewed}</b> câu trong lịch ôn.</>}
      </div>
      <section className="card">
        <h3>Chọn câu hỏi</h3>
        <div className="choices">
          {([['due', 'Đến hạn hôm nay', 'Câu mới và câu đến lúc ôn lại', due.length],
            ['wrong', 'Câu đang sai', 'Lần gần nhất gặp vẫn chọn sai', wrong.length],
            ['ever', 'Câu từng sai', 'Đã sai ít nhất một lần', ever.length],
            ['all', 'Mọi câu đã học', `Tuần ${weeks.join(', ')}`, questions.length]] as const).map(([id, name, hint, n]) => (
            <label key={id} className={`choice ${source === id ? 'on' : ''} ${n ? '' : 'off'}`}>
              <input type="radio" name="source" checked={source === id} disabled={!n} onChange={() => setSource(id)} />
              <b>{name} <span className="count">{n}</span></b><small>{hint}</small>
            </label>
          ))}
        </div>
        <div className="actions">
          <label className="inline">Số câu
            <select value={size} onChange={e => setSize(Number(e.target.value))} style={{ width: 'auto' }}>
              {[5, 10, 20, 40].map(n => <option key={n} value={n}>{n}</option>)}
              <option value={9999}>Tất cả</option>
            </select>
          </label>
          <button className="btn" disabled={!pool.length} onClick={() => onStart(deal(pool, topic).slice(0, size))}>Bắt đầu ({Math.min(size, pool.length)} câu)</button>
        </div>
      </section>
    </>
  )
}

export function Session({ cards, onRestart, onExit }: { cards: Card[]; onRestart: (c: Card[]) => void; onExit: () => void }) {
  const [at, setAt] = useState(0)
  const [picked, setPicked] = useState<Record<number, number>>({})   // số thứ tự câu → vị trí đáp án gốc đã chọn
  const done = at >= cards.length
  const card = cards[at]
  const chosen = picked[at]
  const right = useMemo(() => cards.filter((c, i) => picked[i] === c.q.correct).length, [cards, picked])

  const pick = (k: number) => {
    if (chosen !== undefined || !card) return
    setPicked(p => ({ ...p, [at]: card.order[k] }))
    // Ghi vào lịch ôn tập ngắt quãng; lỗi mạng không làm gián đoạn buổi ôn
    quizzesApi.answerReview(card.topic, card.q.id, card.order[k] === card.q.correct).catch(() => {})
    answered(card.order[k] === card.q.correct)
  }
  const next = () => { if (chosen !== undefined) setAt(a => a + 1) }
  useKeys(e => {
    if (done) return
    const k = Number(e.key) - 1
    if (k >= 0 && k < card.order.length) pick(k)
    else if (e.key === 'Enter' || e.key === 'ArrowRight') next()
  })

  if (done) {
    const missed = cards.filter((c, i) => picked[i] !== c.q.correct)
    return (
      <Result tone={missed.length ? toneOf(right, cards.length) : 'pass'}>
        <h2>{missed.length ? 'Xong một lượt ôn' : 'Đúng hết!'}</h2>
        <p>Đúng {right}/{cards.length} câu.</p>
        <div className="actions">
          {missed.length > 0 && <button className="btn" onClick={() => onRestart(shuffle(missed).map(c => ({ ...c, order: shuffle(c.q.options.map((_, i) => i)) })))}>Ôn lại {missed.length} câu sai</button>}
          <button className="btn ghost" onClick={onExit}>Chọn bộ câu khác</button>
        </div>
      </Result>
    )
  }
  return (
    <>
      <div className="step"><small>Câu {at + 1} / {cards.length} · đúng {right}</small><Bar value={at / cards.length} /></div>
      <fieldset key={at} className="question fade">
        <legend className="sr">Câu {at + 1}</legend>
        <small className="muted">Tuần {card.q.week}{card.q.wrong > 0 && ` · đã sai ${card.q.wrong} lần`}{card.q.box === null ? ' · câu mới' : ` · đúng liên tiếp ${card.q.box + 1}/7`}</small>
        <QuestionText text={card.q.text} body={card.q.body} />
        {card.order.map((o, k) => {
          const state = chosen === undefined ? '' : o === card.q.correct ? 'right' : o === chosen ? 'wrong' : ''
          return (
            <label key={k} className={`option ${state}`}>
              <input type="radio" name="review" disabled={chosen !== undefined} checked={chosen === o} onChange={() => pick(k)} />
              <kbd aria-hidden>{state === 'right' ? '✓' : state === 'wrong' ? '✗' : k + 1}</kbd>
              <span><Inline text={card.q.options[o]} /></span>
            </label>
          )
        })}
        {chosen !== undefined && (
          <div className="callout fade explain" role="status">
            <b className={chosen === card.q.correct ? 'good-text' : 'bad-text'}>{chosen === card.q.correct ? 'Chính xác!' : 'Chưa đúng.'}</b>
            {card.q.explain && <Markdown text={card.q.explain} />}
          </div>
        )}
      </fieldset>
      <div className="submit-bar">
        <button className="btn ghost" onClick={onExit}>Dừng</button>
        <span>Phím 1–4 để chọn, Enter để sang câu</span>
        <button className="btn" disabled={chosen === undefined} onClick={next}>{at === cards.length - 1 ? 'Xem kết quả' : 'Câu tiếp'}</button>
      </div>
    </>
  )
}
