import { useState } from 'react'
import { Link } from 'react-router-dom'
import { type Card, Session } from './Review'
import { type Mistake, quizzesApi } from '@/api/quizzes'
import { Inline, QuestionText } from '@/components/Question'
import { Empty, Failed, Loading, Page } from '@/components/ui'
import { useLoad } from '@/hooks/useLoad'
import { useTitle } from '@/hooks/useTitle'
import { localDate } from '@/lib/http'
import { shuffle } from '@/utils/random'

const deal = (items: Mistake[]): Card[] => shuffle(items).map(m => ({ q: m.question, topic: m.topicId, order: shuffle(m.question.options.map((_, i) => i)) }))

export default function Mistakes() {
  useTitle('Câu sai của tôi')
  const { data, error } = useLoad(quizzesApi.mistakes, [])
  const [cards, setCards] = useState<Card[]>()
  const [topic, setTopic] = useState('')
  if (error) return <Failed error={error} />
  if (!data) return <Loading />
  const topics = [...new Map(data.map(m => [m.topicId, m.topicTitle]))]
  const shown = topic ? data.filter(m => m.topicId === topic) : data
  const still = shown.filter(m => m.question.stillWrong)
  const today = localDate()

  if (cards) return <Page><Session key={cards.map(c => c.q.id).join()} cards={cards} onRestart={setCards} onExit={() => setCards(undefined)} /></Page>
  return (
    <Page>
      <h1>Câu sai của tôi</h1>
      <p className="muted">Mọi câu bạn từng làm sai ở test, ôn tập và thi thử, của tất cả chủ đề. Làm lại đúng thì câu rời khỏi mục “đang sai”.</p>
      {data.length === 0
        ? <Empty mood="happy" title="Chưa có câu sai nào"><p className="muted">Làm test hoặc thi thử, các câu sai sẽ được gom về đây.</p><Link className="btn" to="/">Về trang chủ</Link></Empty>
        : <>
          <div className="summary">
            <span><b>{still.length}</b> câu đang sai · <b>{shown.length}</b> câu từng sai</span>
            {topics.length > 1 && (
              <select value={topic} onChange={e => setTopic(e.target.value)} aria-label="Lọc theo chủ đề" style={{ width: 'auto' }}>
                <option value="">Mọi chủ đề</option>
                {topics.map(([id, name]) => <option key={id} value={id}>{name}</option>)}
              </select>
            )}
            <button className="btn" disabled={!still.length} onClick={() => setCards(deal(still))}>Luyện {still.length} câu đang sai</button>
            <button className="btn ghost" onClick={() => setCards(deal(shown))}>Luyện tất cả</button>
          </div>
          {shown.map(m => (
            <article key={`${m.topicId}/${m.question.id}`} className="card mistake">
              <small className="muted">{m.topicTitle} · Tuần {m.question.week} · sai {m.question.wrong} lần{m.question.stillWrong ? ' · đang sai' : ' · đã làm đúng lại'}
                {m.question.due && m.question.due <= today ? ' · đến hạn ôn' : ''}</small>
              <QuestionText text={m.question.text} body={m.question.body} />
              <p className="good-text">✓ <Inline text={m.question.options[m.question.correct]} /></p>
              {m.question.explain && <p className="muted"><Inline text={m.question.explain} /></p>}
            </article>
          ))}
        </>}
    </Page>
  )
}
