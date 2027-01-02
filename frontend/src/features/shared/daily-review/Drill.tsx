import { useEffect, useRef, useState } from 'react'
import { Markdown } from '@/components/markdown'
import { Inline, QuestionText } from '@/components/Question'
import { Bar, Icon, Result, toneOf } from '@/components/ui'
import { useKeys } from '@/hooks/useKeys'
import { answered } from '@/lib/feedback'
import { canSpeak, stopSpeaking } from '@/lib/voice'
import { isAccepted } from '@/utils/englishText'

interface Base {
  key: string
  /** Dòng nhỏ phía trên: câu này từ đâu ra. */
  label: string
  /** Ghi kết quả vào lịch ôn. Lỗi mạng không dừng buổi học: cuối buổi cho lưu lại. */
  save: (correct: boolean) => Promise<unknown>
  /** Đọc to nội dung nghe. */
  play?: () => void
  /** Tự đọc ngay khi hiện mục này. */
  autoPlay?: boolean
  /** Bài đọc, bảng, đoạn nghe đi kèm. `done`: đã trả lời, được hiện lời thoại. */
  extra?: (done: boolean) => React.ReactNode
}

/** `hideOptions`: đáp án chỉ được đọc to (TOEIC Part 1–2), trả lời xong mới hiện chữ. */
export interface ChoiceItem extends Base { kind: 'choice'; text: string; body?: string; options: string[]; correct: number; explain?: string; hideOptions?: boolean }

export interface GapItem extends Base { kind: 'gap'; text: string; answers: string[]; explain?: string }

export interface FlashItem extends Base { kind: 'flash'; front: string; note?: string; back: string; example?: string }

export type DrillItem = ChoiceItem | GapItem | FlashItem

/**
 * Buổi luyện trộn nhiều loại câu: chọn đáp án, điền từ, thẻ lật. Mỗi câu trả lời xong là ghi ngay vào lịch ôn của nó.
 * `finish`: nội dung thêm ở màn kết quả.
 */
export function Drill({ items, onExit, exitLabel = 'Xong', finish }: { items: DrillItem[]; onExit: () => void; exitLabel?: string; finish?: React.ReactNode }) {
  const [list, setList] = useState(items)
  const [at, setAt] = useState(0)
  const [outcome, setOutcome] = useState<boolean>()   // kết quả câu đang xem; chưa trả lời thì undefined
  const [missed, setMissed] = useState<DrillItem[]>([])
  const unsaved = useRef<(() => Promise<unknown>)[]>([])
  const [failed, setFailed] = useState(0)
  const [saving, setSaving] = useState(false)
  const item = list[at]
  const finished = at >= list.length

  useEffect(() => {
    window.scrollTo(0, 0)
    if (item?.autoPlay) item.play?.()
    return () => stopSpeaking()
  }, [item])

  const store = (run: () => Promise<unknown>) => run().catch(() => { unsaved.current.push(run); setFailed(unsaved.current.length) })
  function record(correct: boolean) {
    if (outcome !== undefined) return
    setOutcome(correct)
    answered(correct)
    if (!correct) setMissed(m => [...m, item])
    void store(() => item.save(correct))
  }
  function next() { setOutcome(undefined); setAt(a => a + 1) }
  async function saveAgain() {
    const runs = unsaved.current
    unsaved.current = []
    setSaving(true)
    await Promise.all(runs.map(store))
    setFailed(unsaved.current.length); setSaving(false)
  }
  function again() { setList(missed); setMissed([]); setAt(0); setOutcome(undefined) }

  if (finished) {
    const right = list.length - missed.length
    return (
      <>
        <Result tone={toneOf(right, list.length)}>
          <h2>{missed.length ? 'Xong buổi ôn' : 'Đúng hết!'}</h2>
          <p>Đúng {right}/{list.length} mục.{missed.length > 0 && ' Các mục chưa đúng vẫn nằm trong lịch ôn hôm nay.'}</p>
          <div className="actions">
            {missed.length > 0 && <button className="btn" onClick={again}>Ôn lại {missed.length} mục chưa đúng</button>}
            <button className={`btn ${missed.length ? 'ghost' : ''}`} onClick={onExit}>{exitLabel}</button>
          </div>
        </Result>
        {failed > 0 && (
          <div className="callout bad" role="alert">
            Có {failed} kết quả chưa lưu được vào lịch ôn. <button className="btn ghost" disabled={saving} onClick={saveAgain}>{saving ? 'Đang lưu…' : 'Lưu lại'}</button>
          </div>
        )}
        {finish}
      </>
    )
  }
  const last = at === list.length - 1
  return (
    <>
      <div className="step"><small>{at + 1}/{list.length}, chưa đúng {missed.length}</small><Bar value={at / list.length} /></div>
      <Step key={`${item.key}/${at}`} item={item} outcome={outcome} record={record} next={next} last={last} />
      <p><button className="link small-link" onClick={onExit}>Dừng buổi ôn</button></p>
    </>
  )
}

interface StepProps<T> { item: T; outcome: boolean | undefined; record: (correct: boolean) => void; next: () => void; last: boolean }

function Step({ item, ...rest }: StepProps<DrillItem>) {
  return item.kind === 'choice' ? <Choice item={item} {...rest} /> : item.kind === 'gap' ? <Gap item={item} {...rest} /> : <Flash item={item} {...rest} />
}

const Play = ({ item }: { item: DrillItem }) => item.play && canSpeak
  ? <button type="button" className="btn ghost drill-play" onClick={item.play}><Icon name="sound" /> Nghe</button> : null

const Verdict = ({ ok, explain }: { ok: boolean; explain?: string }) => (
  <div className="callout fade explain" role="status">
    <b className={ok ? 'good-text' : 'bad-text'}>{ok ? 'Chính xác!' : 'Chưa đúng.'}</b>
    {explain && <Markdown text={explain} />}
  </div>
)

const NextBar = ({ enabled, last, next, hint }: { enabled: boolean; last: boolean; next: () => void; hint: string }) => (
  <div className="submit-bar"><span>{hint}</span><button type="button" className="btn" disabled={!enabled} onClick={next}>{last ? 'Xem kết quả' : 'Câu tiếp'}</button></div>
)

function Choice({ item, outcome, record, next, last }: StepProps<ChoiceItem>) {
  const [chosen, setChosen] = useState<number>()
  const done = outcome !== undefined
  const pick = (i: number) => { if (done) return; setChosen(i); record(i === item.correct) }
  useKeys(e => {
    const k = Number(e.key) - 1
    if (!done && k >= 0 && k < item.options.length) pick(k)
    else if (done && (e.key === 'Enter' || e.key === 'ArrowRight')) { e.preventDefault(); next() }
  })
  return (
    <>
      <fieldset className="question fade">
        <legend className="sr">{item.label}</legend>
        <small className="muted">{item.label}</small>
        {item.extra?.(done)}
        <Play item={item} />
        <QuestionText text={item.text} body={item.body} />
        {item.options.map((o, i) => {
          const state = !done ? '' : i === item.correct ? 'right' : i === chosen ? 'wrong' : ''
          return (
            <label key={i} className={`option ${state}`}>
              <input type="radio" name="drill" disabled={done} checked={chosen === i} onChange={() => pick(i)} />
              <kbd aria-hidden>{state === 'right' ? '✓' : state === 'wrong' ? '✗' : item.hideOptions ? 'ABCD'[i] : i + 1}</kbd>
              <span>{item.hideOptions && !done ? `Đáp án ${'ABCD'[i]}` : <Inline text={o} />}</span>
            </label>
          )
        })}
        {done && <Verdict ok={outcome} explain={item.explain} />}
      </fieldset>
      <NextBar enabled={done} last={last} next={next} hint={`Phím 1–${item.options.length} để chọn, Enter để sang câu`} />
    </>
  )
}

function Gap({ item, outcome, record, next, last }: StepProps<GapItem>) {
  const [typed, setTyped] = useState('')
  const done = outcome !== undefined
  const [before, ...rest] = item.text.split(/_{3,}/)
  useKeys(e => { if (done && (e.key === 'Enter' || e.key === 'ArrowRight')) { e.preventDefault(); next() } })
  return (
    <form onSubmit={e => { e.preventDefault(); if (!done && typed.trim()) record(isAccepted(typed, item.answers)) }}>
      <div className="question fade">
        <small className="muted">{item.label}</small>
        {item.extra?.(done)}
        <Play item={item} />
        <p className="gap-q">{before}
          <input className={`input ${!done ? '' : outcome ? 'right' : 'wrong'}`} value={typed} onChange={e => setTyped(e.target.value)} disabled={done} autoFocus maxLength={200}
            size={Math.max(8, typed.length + 2)} autoCapitalize="off" autoCorrect="off" spellCheck={false} aria-label="Điền vào chỗ trống" />
          {rest.join('___')}</p>
        {done && !outcome && <p className="fixline">Đáp án: <b className="good-text">{item.answers[0]}</b></p>}
        {done && <Verdict ok={outcome} explain={item.explain} />}
      </div>
      {done ? <NextBar enabled last={last} next={next} hint="Enter để sang câu" />
        : <div className="submit-bar">
            <button type="button" className="btn ghost" onClick={() => record(false)}>Không nhớ</button>
            <span>Gõ rồi nhấn Enter</span><button className="btn" disabled={!typed.trim()}>Kiểm tra</button>
          </div>}
    </form>
  )
}

function Flash({ item, outcome, record, next }: StepProps<FlashItem>) {
  const [shown, setShown] = useState(false)
  // Thẻ tự đánh giá thì không có gì để xem thêm: ghi xong sang mục sau luôn
  const rate = (ok: boolean) => { if (outcome === undefined) { record(ok); next() } }
  useKeys(e => {
    if (!shown && (e.key === ' ' || e.key === 'Enter')) { e.preventDefault(); setShown(true) }
    else if (shown && e.key === '1') rate(false)
    else if (shown && e.key === '2') rate(true)
  })
  return (
    <>
      <div className="flash fade">
        <small className="muted">{item.label}</small>
        <h2>{item.front}</h2>
        {item.note && <small className="muted">{item.note}</small>}
        <Play item={item} />
        {shown ? <div className="flash-answer fade"><p>{item.back}</p>{item.example && <p className="muted">“{item.example}”</p>}</div>
          : <button className="btn ghost" onClick={() => setShown(true)}>Hiện đáp án</button>}
      </div>
      {shown && (
        <div className="submit-bar">
          <button className="btn ghost" onClick={() => rate(false)}>Chưa nhớ<span className="key-hint"> (1)</span></button>
          <span>Tự đánh giá thật lòng nhé</span>
          <button className="btn" onClick={() => rate(true)}>Đã nhớ<span className="key-hint"> (2)</span></button>
        </div>
      )}
    </>
  )
}
