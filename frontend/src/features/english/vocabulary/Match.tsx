import { useEffect, useMemo, useState } from 'react'
import { type Vocab, vocabularyApi } from '@/api/english/vocabulary'
import { Result, toneOf } from '@/components/ui'
import { answered } from '@/lib/feedback'
import { readOwn, writeOwn } from '@/lib/own'
import { speak } from '@/lib/voice'
import { shuffle } from '@/utils/random'
import { clock } from '@/utils/clock'

const PAIRS = 6, BEST = 'match-best'

/** Ghép cặp từ với nghĩa, tính giờ. Ghép sai một từ thì từ đó quay về lịch ôn hôm nay. */
export function Match({ words, onExit }: { words: Vocab[]; onExit: () => void }) {
  const [round, setRound] = useState(0)
  const { left, right } = useMemo(() => {
    // Hai từ cùng nghĩa trên một bàn thì không biết ghép với ô nào
    const seen = new Set<string>()
    const pick = shuffle(words).filter(w => !seen.has(w.meaning) && !!seen.add(w.meaning)).slice(0, PAIRS)
    return { left: shuffle(pick), right: shuffle(pick) }
  }, [round]) // eslint-disable-line react-hooks/exhaustive-deps
  const [word, setWord] = useState<number>()
  const [done, setDone] = useState<number[]>([])
  const [wrong, setWrong] = useState<number>()
  const [missed] = useState(() => new Set<number>())
  const [seconds, setSeconds] = useState(0)
  const [record, setRecord] = useState(false)
  const finished = done.length === left.length
  useEffect(() => {
    if (finished) return
    const t = setInterval(() => setSeconds(s => s + 1), 1000)
    return () => clearInterval(t)
  }, [finished, round])

  function meaning(id: number) {
    if (word === undefined || wrong !== undefined) return
    const ok = id === word
    answered(ok)
    if (ok) {
      const next = [...done, id]
      setDone(next); setWord(undefined)
      if (next.length === left.length) {
        const best = readOwn<number>(BEST)
        if (left.length === PAIRS && (!best || seconds < best)) { writeOwn(BEST, seconds); setRecord(true) }
        vocabularyApi.log('vocab-quiz', Math.round(left.length * 100 / (left.length + missed.size))).catch(() => {})
      }
    } else {
      if (!missed.has(word)) { missed.add(word); vocabularyApi.review(word, false).catch(() => {}) }
      setWrong(id)
      setTimeout(() => { setWrong(undefined); setWord(undefined) }, 600)
    }
  }
  function again() { setRound(r => r + 1); setDone([]); setWord(undefined); setSeconds(0); setRecord(false); missed.clear() }

  if (finished) return (
    <Result tone={toneOf(Math.max(0, left.length - missed.size), left.length)}>
      <h2>Xong trong {clock(seconds)}</h2>
      <p>{record ? 'Kỷ lục mới của bạn!' : `Kỷ lục: ${clock(readOwn<number>(BEST) ?? seconds)}.`}{missed.size ? ` ${missed.size} từ ghép nhầm đã được xếp lại vào lịch ôn.` : ' Không ghép nhầm lần nào.'}</p>
      <div className="actions"><button className="btn" onClick={again}>Chơi tiếp</button><button className="btn ghost" onClick={onExit}>Xong</button></div>
    </Result>
  )
  return (
    <section className="card">
      <div className="row"><b className="grow">Ghép từ với nghĩa</b><span role="timer">{clock(seconds)}</span><button className="btn ghost" onClick={onExit}>Thoát</button></div>
      <div className="match">
        <div>{left.map(w => (
          <button key={w.id} lang="en" className={`match-tile ${word === w.id ? 'on' : ''} ${done.includes(w.id) ? 'done' : ''}`} disabled={done.includes(w.id)}
            aria-pressed={word === w.id} onClick={() => { setWord(w.id); void speak(w.word) }}>{w.word}</button>
        ))}</div>
        <div>{right.map(w => (
          <button key={w.id} className={`match-tile ${wrong === w.id ? 'bad' : ''} ${done.includes(w.id) ? 'done' : ''}`} disabled={done.includes(w.id)} onClick={() => meaning(w.id)}>{w.meaning}</button>
        ))}</div>
      </div>
    </section>
  )
}
