import { useEffect, useMemo, useState } from 'react'
import { type Vocab, vocabularyApi } from '@/api/english/vocabulary'
import { Speak } from '@/components/Speak'
import { Bar, Empty, Result, toneOf } from '@/components/ui'
import { useKeys } from '@/hooks/useKeys'
import { Match } from './Match'
import { answered } from '@/lib/feedback'
import { speak } from '@/lib/voice'
import { shuffle } from '@/utils/random'

interface Q { word: Vocab; kind: 'meaning' | 'listen' | 'spell'; options: string[]; correct: string }

/** Kiểm tra 10 từ, xoay vòng 3 kiểu: nhìn từ chọn nghĩa, nghe chọn từ, nghe và xem nghĩa rồi gõ đúng chính tả. */
export function Quiz({ words, onDone }: { words: Vocab[]; onDone: () => void }) {
  const [qs, setQs] = useState<Q[]>()
  const [at, setAt] = useState(0)
  const [picked, setPicked] = useState<string>()
  const [typed, setTyped] = useState('')
  const [score, setScore] = useState(0)
  const [finished, setFinished] = useState(false)
  const [matching, setMatching] = useState(false)
  const start = () => {
    const pool = shuffle(words).slice(0, 10)
    setQs(pool.map((w, i) => {
      const others = shuffle(words.filter(x => x.id !== w.id && x.meaning !== w.meaning))
      const kind = (['meaning', 'listen', 'spell'] as const)[i % 3]
      return kind === 'meaning'
        ? { word: w, kind, correct: w.meaning, options: shuffle([w.meaning, ...others.slice(0, 3).map(x => x.meaning)]) }
        : { word: w, kind, correct: w.word, options: kind === 'listen' ? shuffle([w.word, ...others.slice(0, 3).map(x => x.word)]) : [] }
    }))
    setAt(0); setPicked(undefined); setTyped(''); setScore(0); setFinished(false)
  }
  const q = qs?.[at]
  useEffect(() => { if (q && q.kind !== 'meaning') speak(q.word.word) }, [q])
  const missed = useMemo(() => new Set<number>(), [qs])
  function choose(o: string) {
    if (picked !== undefined || !q) return
    setPicked(o)
    const ok = q.kind === 'spell' ? o.trim().toLowerCase() === q.correct.toLowerCase() : o === q.correct
    answered(ok)
    if (ok) setScore(s => s + 1)
    else { missed.add(q.word.id); vocabularyApi.review(q.word.id, false).catch(() => {}) }
  }
  function next() {
    if (at + 1 >= qs!.length) { setFinished(true); vocabularyApi.log('vocab-quiz', Math.round(score * 100 / qs!.length)).catch(() => {}); onDone() }
    else { setAt(at + 1); setPicked(undefined); setTyped('') }
  }
  // Phím tắt: 1–4 chọn đáp án, Enter sang câu tiếp
  useKeys(e => {
    if (!qs || finished || !q) return
    if (picked === undefined && q.kind !== 'spell' && /^[1-4]$/.test(e.key) && q.options[Number(e.key) - 1]) choose(q.options[Number(e.key) - 1])
    else if (picked !== undefined && e.key === 'Enter') { e.preventDefault(); next() }
  })
  if (words.length < 4) return <Empty title="Cần ít nhất 4 từ"><p className="muted">Thêm một bộ từ có sẵn trước rồi quay lại kiểm tra.</p></Empty>
  if (matching) return <Match words={words} onExit={() => { setMatching(false); onDone() }} />
  if (!qs) return (
    <Empty mood="wave" title="Kiểm tra 10 từ">
      <p className="muted">Xoay vòng ba kiểu câu: chọn nghĩa, nghe rồi chọn từ, nghe rồi gõ đúng chính tả. Từ làm sai được xếp lịch ôn lại ngay hôm nay.</p>
      <div className="actions"><button className="btn" onClick={start}>Bắt đầu</button><button className="btn ghost" onClick={() => setMatching(true)}>Chơi ghép cặp</button></div>
    </Empty>
  )
  if (finished) return (
    <Result tone={toneOf(score, qs.length)}>
      <h2 className="big">{Math.round(score * 100 / qs.length)}%</h2>
      <p>Đúng {score}/{qs.length} câu.{missed.size > 0 && ` ${missed.size} từ sai đã được xếp ôn lại hôm nay.`}</p>
      <div className="actions"><button className="btn" onClick={start}>Làm lại với từ khác</button></div>
    </Result>
  )
  const ok = picked !== undefined && (q!.kind === 'spell' ? picked.trim().toLowerCase() === q!.correct.toLowerCase() : picked === q!.correct)
  return (
    <>
      <div className="step"><small>Câu {at + 1}/{qs.length}, đúng {score}</small><Bar value={at / qs.length} /></div>
      <fieldset className="question" key={at}>
        <legend className="sr">Câu {at + 1}</legend>
        {q!.kind === 'meaning' && <h3>“{q!.word.word}” nghĩa là gì? <Speak text={q!.word.word} /></h3>}
        {q!.kind === 'listen' && <h3>Nghe và chọn từ bạn nghe được <Speak text={q!.word.word} /><Speak text={q!.word.word} slow /></h3>}
        {q!.kind === 'spell' && <>
          <h3>Nghe rồi gõ từ có nghĩa “{q!.word.meaning}” <Speak text={q!.word.word} /><Speak text={q!.word.word} slow /></h3>
          <form className="spell" onSubmit={e => { e.preventDefault(); if (typed.trim()) choose(typed) }}>
            <input className={`input ${picked === undefined ? '' : ok ? 'right' : 'wrong'}`} value={typed} onChange={e => setTyped(e.target.value)} disabled={picked !== undefined}
              autoFocus autoCapitalize="off" autoCorrect="off" spellCheck={false} aria-label="Gõ từ bạn nghe được" />
            {picked === undefined && <button className="btn" disabled={!typed.trim()}>Kiểm tra</button>}
          </form>
          {picked !== undefined && <p className={ok ? 'good-text' : 'bad-text'}><b>{ok ? 'Đúng rồi!' : `Đáp án: ${q!.correct}`}</b></p>}
        </>}
        {q!.options.map(o => {
          const state = picked === undefined ? '' : o === q!.correct ? 'right' : o === picked ? 'wrong' : ''
          return <label key={o} className={`option ${state}`}><input type="radio" name="vq" disabled={picked !== undefined} checked={picked === o} onChange={() => choose(o)} /><kbd>{q!.options.indexOf(o) + 1}</kbd><span>{o}</span></label>
        })}
      </fieldset>
      <div className="submit-bar"><span /><button className="btn" disabled={picked === undefined} onClick={next}>{at + 1 === qs.length ? 'Xem kết quả' : 'Câu tiếp'}</button></div>
    </>
  )
}
