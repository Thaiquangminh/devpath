import { useEffect, useMemo, useState } from 'react'
import { Link, useParams } from 'react-router-dom'
import { dictationApi, type DictationSet } from '@/api/english/dictation'
import { Bar, Failed, Icon, Loading, Page, Result, toneOf } from '@/components/ui'
import { useLoad } from '@/hooks/useLoad'
import { useTitle } from '@/hooks/useTitle'
import { answered } from '@/lib/feedback'
import { accuracy, alignReading, canListen, canSpeak, speak, stopSpeaking, useListener, type WordResult } from '@/lib/voice'

type Mode = 'dictation' | 'shadowing'

export function DictationList() {
  useTitle('Nghe chép và nói theo')
  const { data, error } = useLoad(dictationApi.list, [])
  if (error) return <Failed error={error} back="/en" />
  if (!data) return <Loading />
  return (
    <Page>
      <p className="back"><Link to="/en">Tiếng Anh</Link></p>
      <h1>Nghe chép và nói theo</h1>
      <p className="muted">Nghe chép: nghe một câu rồi gõ lại đúng từng chữ, luyện tai và chính tả. Nói theo: nghe rồi nói lại cả câu, luyện phát âm và ngữ điệu.</p>
      {!canSpeak && <p className="callout bad">Trình duyệt này không đọc to được. Hãy dùng Chrome, Edge hoặc Safari.</p>}
      <ul className="cards compact">
        {data.map(s => (
          <li key={s.id}><Link to={`/en/dictation/${s.id}`}>
            <span className="grow"><b>{s.title}</b><small>{s.level}, {s.sentences} câu</small></span>
            <small>Nghe chép: {s.bestDictation === null ? 'chưa làm' : `${s.bestDictation}%`}. Nói theo: {s.bestShadowing === null ? 'chưa làm' : `${s.bestShadowing}%`}</small>
          </Link></li>
        ))}
      </ul>
    </Page>
  )
}

export default function DictationPage() {
  const { id = '' } = useParams()
  const { data, error } = useLoad(() => dictationApi.get(id), [id])
  const [mode, setMode] = useState<Mode>('dictation')
  if (error) return <Failed error={error} back="/en/dictation" />
  if (!data) return <Loading />
  return (
    <Page>
      <p className="back"><Link to="/en/dictation">Nghe chép</Link> / {data.level}</p>
      <h1>{data.title}</h1>
      <div className="seg" role="tablist">
        <button role="tab" aria-selected={mode === 'dictation'} onClick={() => setMode('dictation')}>Nghe chép</button>
        <button role="tab" aria-selected={mode === 'shadowing'} onClick={() => setMode('shadowing')} disabled={!canListen} title={canListen ? undefined : 'Cần trình duyệt nhận giọng nói (Chrome, Edge, Safari)'}>Nói theo</button>
      </div>
      <Practice key={mode} set={data} mode={mode} />
    </Page>
  )
}

/** Một lượt luyện cả bộ câu. Mỗi câu chấm theo tỉ lệ từ đúng; hết bộ thì ghi điểm trung bình. */
function Practice({ set, mode }: { set: DictationSet; mode: Mode }) {
  const [at, setAt] = useState(0)
  const [scores, setScores] = useState<number[]>([])
  const finished = at >= set.sentences.length
  useEffect(() => () => stopSpeaking(), [])
  useEffect(() => {
    if (!finished || !scores.length) return
    dictationApi.log(set.id, mode, Math.round(scores.reduce((a, b) => a + b, 0) / scores.length)).catch(() => {})
  }, [finished]) // eslint-disable-line
  if (finished) {
    const avg = Math.round(scores.reduce((a, b) => a + b, 0) / Math.max(1, scores.length))
    return (
      <Result tone={toneOf(avg, 100)}>
        <h2 className="big">{avg}%</h2>
        <p>{mode === 'dictation' ? 'Tỉ lệ từ chép đúng' : 'Tỉ lệ từ nói đúng'} trên {scores.length} câu.</p>
        <div className="actions"><button className="btn" onClick={() => { setAt(0); setScores([]) }}>Làm lại</button><Link className="btn ghost" to="/en/dictation">Bộ câu khác</Link></div>
      </Result>
    )
  }
  const next = (score: number) => { setScores(s => [...s, score]); setAt(a => a + 1) }
  return (
    <>
      <div className="step"><small>Câu {at + 1}/{set.sentences.length}</small><Bar value={at / set.sentences.length} /></div>
      {mode === 'dictation' ? <DictationItem key={at} sentence={set.sentences[at]} onNext={next} /> : <ShadowItem key={at} sentence={set.sentences[at]} onNext={next} />}
    </>
  )
}

function Players({ sentence, autoPlay = true }: { sentence: string; autoPlay?: boolean }) {
  useEffect(() => { if (autoPlay) speak(sentence, 0.9) }, [sentence, autoPlay])
  return (
    <div className="actions" style={{ justifyContent: 'center' }}>
      <button type="button" className="play-big" onClick={() => speak(sentence, 0.9)} aria-label="Nghe câu"><Icon name="sound" /></button>
      <button type="button" className="play-big slow" onClick={() => speak(sentence, 0.6)} aria-label="Nghe chậm" title="Nghe chậm">🐢</button>
    </div>
  )
}

function Words({ words }: { words: WordResult[] }) {
  return <p className="diff">{words.map((w, i) => <span key={i}><span className={w.state === 'ok' ? 'ok' : w.state === 'wrong' ? 'bad' : w.state === 'extra' ? 'extra' : 'miss'} title={w.heard ? `Bạn: ${w.heard}` : w.state === 'extra' ? 'Bạn gõ thừa từ này' : undefined}>{w.text}</span> </span>)}</p>
}

function DictationItem({ sentence, onNext }: { sentence: string; onNext: (score: number) => void }) {
  const [typed, setTyped] = useState('')
  const [checked, setChecked] = useState<WordResult[]>()
  const words = useMemo(() => sentence.split(/\s+/), [sentence])
  const score = checked ? accuracy(checked) : 0
  function check() {
    const r = alignReading(words, typed, { strict: true, complete: true })
    setChecked(r)
    answered(accuracy(r) === 100)
  }
  return (
    <section className="card listen-box">
      <Players sentence={sentence} />
      <textarea value={typed} onChange={e => setTyped(e.target.value)} disabled={!!checked} placeholder="Gõ lại câu bạn nghe được…" aria-label="Câu bạn nghe được"
        autoCapitalize="sentences" autoCorrect="off" spellCheck={false} onKeyDown={e => { if (e.key === 'Enter' && !e.shiftKey) { e.preventDefault(); if (!checked && typed.trim()) check() } }} />
      {!checked
        ? <div className="actions"><button className="btn ghost" onClick={() => { setChecked(alignReading(words, '', { strict: true, complete: true })); answered(false) }}>Chịu, xem đáp án</button><button className="btn" disabled={!typed.trim()} onClick={check}>Kiểm tra (Enter)</button></div>
        : <>
          <Words words={checked} />
          <p className={score === 100 ? 'good-text' : 'muted'}><b>{score === 100 ? 'Chính xác từng chữ!' : `Đúng ${score}%. Từ gạch là chép sai, từ tô cam là bị thiếu${checked.some(w => w.state === 'extra') ? ', từ nghiêng trong ngoặc là bạn gõ thừa' : ''}.`}</b></p>
          <button className="btn" onClick={() => onNext(score)} autoFocus>Câu tiếp</button>
        </>}
    </section>
  )
}

function ShadowItem({ sentence, onNext }: { sentence: string; onNext: (score: number) => void }) {
  const words = useMemo(() => sentence.split(/\s+/), [sentence])
  const [result, setResult] = useState<WordResult[]>()
  const [best, setBest] = useState(0)
  const listener = useListener({
    continuous: false,
    onEnd: t => {
      const r = alignReading(words, t, { complete: true })
      const s = accuracy(r)
      setResult(r); setBest(b => Math.max(b, s))
      answered(s >= 80)
    },
  })
  const live = listener.listening ? alignReading(words, `${listener.final} ${listener.interim}`) : undefined
  return (
    <section className="card listen-box">
      <Players sentence={sentence} />
      <p className="shadow-line">{(live ?? result)?.map((w, i) => <span key={i} className={w.state === 'ok' ? 'good-text' : w.state === 'pending' ? '' : 'bad-text'}>{w.text} </span>) ?? sentence}</p>
      <button type="button" className={`mic ${listener.listening ? 'on' : ''}`} style={{ width: 72, height: 72 }} onClick={() => listener.listening ? listener.stop() : (stopSpeaking(), listener.start())}
        aria-pressed={listener.listening} aria-label={listener.listening ? 'Dừng' : 'Bấm rồi nói lại câu'}><Icon name="mic" /></button>
      <small className="muted">{listener.listening ? 'Đang nghe… nói lại cả câu' : result ? `Lần này đúng ${accuracy(result)}%, tốt nhất ${best}%` : 'Nghe xong, bấm micro rồi nói lại cả câu'}</small>
      {listener.error && <p className="callout bad">{listener.error}</p>}
      <div className="actions">
        {result && <button className="btn ghost" onClick={() => setResult(undefined)}>Nói lại</button>}
        <button className="btn" disabled={listener.listening} onClick={() => onNext(best)}>{result ? 'Câu tiếp' : 'Bỏ qua'}</button>
      </div>
    </section>
  )
}
