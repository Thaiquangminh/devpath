import { useEffect, useState } from 'react'
import { type Vocab, vocabularyApi } from '@/api/english/vocabulary'
import { Speak } from '@/components/Speak'
import { Bar, Result, toneOf } from '@/components/ui'
import { useKeys } from '@/hooks/useKeys'
import { answered } from '@/lib/feedback'
import { speak } from '@/lib/voice'
import { shuffle } from '@/utils/random'

/** Ôn thẻ từ: hiện từ, đoán nghĩa, tự đánh giá. Nhớ thì lần sau gặp muộn hơn, chưa nhớ thì gặp lại hôm nay. */
export function Review({ words, onExit }: { words: Vocab[]; onExit: () => void }) {
  const [order] = useState(() => shuffle(words))
  const [at, setAt] = useState(0)
  const [shown, setShown] = useState(false)
  const [right, setRight] = useState(0)
  const done = at >= order.length
  const w = order[at]
  useEffect(() => { if (w) speak(w.word) }, [w])
  function answer(correct: boolean) {
    vocabularyApi.review(w.id, correct).catch(() => {})
    if (correct) setRight(r => r + 1)
    answered(correct)
    setShown(false); setAt(a => a + 1)
  }
  useKeys(e => {
    if (done) return
    if (!shown && (e.key === ' ' || e.key === 'Enter')) { e.preventDefault(); setShown(true) }
    else if (shown && e.key === '1') answer(false)
    else if (shown && e.key === '2') answer(true)
  })
  if (done) return (
    <Result tone={toneOf(right, order.length)}>
      <h2>{right === order.length ? 'Nhớ hết!' : 'Xong lượt ôn'}</h2>
      <p>Nhớ {right}/{order.length} từ. Từ chưa nhớ sẽ gặp lại hôm nay.</p>
      <div className="actions"><button className="btn" onClick={onExit}>Về danh sách từ</button></div>
    </Result>
  )
  return (
    <>
      <div className="step"><small>Từ {at + 1}/{order.length}, nhớ {right}</small><Bar value={at / order.length} /></div>
      <div className="flash word-flash card" key={at}>
        <h2 className="flash-word">{w.word} <Speak text={w.word} /><Speak text={w.word} slow /></h2>
        {w.pos && <small className="muted">{w.pos}</small>}
        {shown ? <div className="flash-answer fade"><b>{w.meaning}</b>{w.example && <p className="muted">“{w.example}” <Speak text={w.example} /></p>}</div>
          : <button className="btn ghost" onClick={() => setShown(true)}>Hiện nghĩa<span className="key-hint"> (Space)</span></button>}
      </div>
      {shown && <div className="submit-bar"><button className="btn ghost" onClick={() => answer(false)}>Chưa nhớ<span className="key-hint"> (1)</span></button><span>Tự đánh giá thật lòng nhé</span><button className="btn good" onClick={() => answer(true)}>Đã nhớ<span className="key-hint"> (2)</span></button></div>}
      <p><button className="link small-link" onClick={onExit}>Dừng ôn</button></p>
    </>
  )
}
