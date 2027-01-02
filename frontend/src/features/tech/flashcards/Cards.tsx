import { useEffect, useState } from 'react'
import { Link } from 'react-router-dom'
import { type CardItem, cardsApi } from '@/api/cards'
import { Bar, Empty, Failed, Icon, Loading, Page, Result, toneOf } from '@/components/ui'
import { useKeys } from '@/hooks/useKeys'
import { useLoad } from '@/hooks/useLoad'
import { useTitle } from '@/hooks/useTitle'
import { answered } from '@/lib/feedback'
import { localDate } from '@/lib/http'
import { shuffle } from '@/utils/random'

export default function Cards() {
  useTitle('Thẻ ghi nhớ')
  const { data, error, reload } = useLoad(cardsApi.list, [])
  const [session, setSession] = useState<CardItem[]>()
  if (error) return <Failed error={error} />
  if (!data) return <Loading />
  if (session) return <Page><Session cards={session} onExit={() => { setSession(undefined); reload() }} /></Page>
  return <List data={data.cards} due={data.due} onStart={setSession} reload={reload} />
}

const isDue = (c: CardItem, today: string) => c.due <= today

function List({ data, due, onStart, reload }: { data: CardItem[]; due: number; onStart: (c: CardItem[]) => void; reload: () => void }) {
  const today = localDate()
  const [problem, setProblem] = useState('')
  const dueCards = data.filter(c => isDue(c, today))

  async function remove(c: CardItem) {
    try { await cardsApi.remove(c.id); setProblem(''); reload() }
    catch (e) { setProblem((e as Error).message) }
  }
  return (
    <Page>
      <h1>Thẻ ghi nhớ</h1>
      <p className="muted">Bôi đen một đoạn trong bài học rồi chọn <b>Tạo thẻ</b>. Thẻ được ôn lại theo lịch ngắt quãng: nhớ thì lần sau gặp muộn hơn, quên thì gặp lại ngay.</p>
      <div className="summary">
        <span><b>{due}</b> thẻ đến hạn hôm nay · <b>{data.length}</b> thẻ tất cả</span>
        <button className="btn" disabled={!dueCards.length} onClick={() => onStart(dueCards)}>Ôn {dueCards.length} thẻ</button>
        <button className="btn ghost" disabled={!data.length} onClick={() => onStart(data)}>Ôn tất cả</button>
      </div>
      {problem && <p className="callout bad" role="alert">{problem}</p>}
      {data.length === 0 && <Empty title="Chưa có thẻ nào"><p className="muted">Mở một bài học, bôi đen đoạn cần nhớ và bấm Tạo thẻ.</p></Empty>}
      {data.map(c => (
        <article key={c.id} className="card flash-item">
          <div className="row">
            <div className="grow">
              <small className="muted">{c.topicTitle}{c.day > 0 && <> · <Link to={`/t/${c.topicId}/day/${c.day}`}>Ngày {c.day}</Link></>} · {isDue(c, today) ? 'đến hạn' : `ôn lại ${c.due}`}</small>
              <h3>{c.front}</h3>
              <p className="muted flash-back">{c.back}</p>
            </div>
            <button className="icon-btn" onClick={() => remove(c)} title="Xóa thẻ" aria-label={`Xóa thẻ ${c.front}`}><Icon name="trash" /></button>
          </div>
        </article>
      ))}
    </Page>
  )
}

function Session({ cards, onExit }: { cards: CardItem[]; onExit: () => void }) {
  const [order] = useState(() => shuffle(cards))
  const [at, setAt] = useState(0)
  const [shown, setShown] = useState(false)
  const [right, setRight] = useState(0)
  const done = at >= order.length
  const card = order[at]

  function answer(correct: boolean) {
    cardsApi.review(card.id, correct).catch(() => {})
    answered(correct)
    if (correct) setRight(r => r + 1)
    setShown(false)
    setAt(a => a + 1)
  }
  useKeys(e => {
    if (done) return
    if (!shown && (e.key === ' ' || e.key === 'Enter')) { e.preventDefault(); setShown(true) }
    else if (shown && e.key === '1') answer(false)
    else if (shown && e.key === '2') answer(true)
  })
  useEffect(() => { window.scrollTo(0, 0) }, [at])

  if (done) return (
    <Result tone={toneOf(right, order.length, 1)}>
      <h2>{right === order.length ? 'Nhớ hết!' : 'Xong lượt ôn'}</h2>
      <p>Nhớ {right}/{order.length} thẻ. Thẻ chưa nhớ sẽ gặp lại hôm nay.</p>
      <div className="actions"><button className="btn" onClick={onExit}>Về danh sách thẻ</button></div>
    </Result>
  )
  return (
    <>
      <div className="step"><small>Thẻ {at + 1} / {order.length} · nhớ {right}</small><Bar value={at / order.length} /></div>
      <div className="flash fade" key={at}>
        <small className="muted">{card.topicTitle}{card.day > 0 && ` · Ngày ${card.day}`}</small>
        <h2>{card.front}</h2>
        {shown ? <p className="flash-answer fade">{card.back}</p> : <button className="btn ghost" onClick={() => setShown(true)}>Hiện đáp án</button>}
      </div>
      {shown && (
        <div className="submit-bar">
          <button className="btn ghost" onClick={() => answer(false)}>Chưa nhớ<span className="key-hint"> (1)</span></button>
          <span>Tự đánh giá thật lòng nhé</span>
          <button className="btn" onClick={() => answer(true)}>Đã nhớ<span className="key-hint"> (2)</span></button>
        </div>
      )}
      <p><button className="link small-link" onClick={onExit}>Dừng ôn</button></p>
    </>
  )
}
