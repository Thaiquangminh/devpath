import { bandText } from './meta'
import type { IeltsAnswer, IeltsFeedback, IeltsGroup, IeltsSection } from '@/api/english/ielts'

const LETTERS = 'ABCDEFGHIJKL'

/** Một nhóm câu. Có `marks` là đang xem lại: khóa ô trả lời và hiện đúng/sai kèm giải thích. */
export function Group({ group, answers, onAnswer, marks, unsure, onUnsure, after }: {
  group: IeltsGroup; answers: Record<number, string>; onAnswer?: (num: number, value: string) => void; marks?: Map<number, IeltsAnswer>
  /** Câu đang đoán: đánh dấu để khi xem lại biết mình sai vì đoán hay vì tưởng đúng. */
  unsure?: number[]; onUnsure?: (num: number) => void
  /** Phần thêm dưới một câu (nghe chép lại…). */
  after?: (num: number) => React.ReactNode
}) {
  const first = group.questions[0].num, last = group.questions[group.questions.length - 1].num
  return (
    <section className="ielts-group">
      <p className="ielts-instruction"><small>{first === last ? `Câu ${first}` : `Câu ${first}–${last}`}</small><span lang="en">{group.instruction}</span></p>
      {group.title && <h4 lang="en">{group.title}</h4>}
      {group.options && group.options.length > 3 && (
        <ol className="ielts-options" type="A" lang="en">{group.options.map(o => <li key={o}>{o}</li>)}</ol>
      )}
      {group.questions.map(q => {
        const options = q.options ?? group.options
        const value = answers[q.num] ?? ''
        const mark = marks?.get(q.num)
        const set = (v: string) => onAnswer?.(q.num, v)
        return (
          <div key={q.num} id={`q${q.num}`} className={`ielts-q${mark ? (mark.right ? ' right' : ' wrong') : ''}`}>
            <p lang="en"><b className="ielts-num">{q.num}</b>{q.text}</p>
            {!options ? (
              <input className="input" value={value} maxLength={100} disabled={!!marks || !onAnswer} onChange={e => set(e.target.value)} lang="en"
                autoComplete="off" autoCapitalize="off" spellCheck={false} aria-label={`Trả lời câu ${q.num}`} placeholder="Gõ câu trả lời" />
            ) : !q.options && options.length > 4 ? (
              <select value={value} disabled={!!marks || !onAnswer} onChange={e => set(e.target.value)} aria-label={`Trả lời câu ${q.num}`}>
                <option value="">Chọn…</option>
                {options.map((o, i) => <option key={o} value={o}>{LETTERS[i]}. {o}</option>)}
              </select>
            ) : (
              <div className="ielts-choices" role="radiogroup" aria-label={`Câu ${q.num}`}>
                {options.map((o, i) => (
                  <label key={o} className={value === o ? 'on' : ''}>
                    <input type="radio" name={`q${q.num}`} checked={value === o} disabled={!!marks || !onAnswer} onChange={() => set(o)} />
                    {q.options && <b>{LETTERS[i]}</b>}<span lang="en">{o}</span>
                  </label>
                ))}
              </div>
            )}
            {onUnsure && (
              <label className="ielts-unsure small"><input type="checkbox" checked={!!unsure?.includes(q.num)} onChange={() => onUnsure(q.num)} /> Đang đoán</label>
            )}
            {after?.(q.num)}
            {mark && (
              <p className="ielts-mark small">
                {mark.right ? <b className="good-text">Đúng</b> : <><b className="bad-text">{mark.chosen ? 'Sai' : 'Bỏ trống'}</b> Đáp án: <b lang="en">{mark.correct}</b></>}
                {mark.explain && <span className="muted"> {mark.explain}</span>}
              </p>
            )}
          </div>
        )
      })}
    </section>
  )
}

export const Passage = ({ section }: { section: IeltsSection }) => (
  <article className="ielts-passage" lang="en">
    <h3>{section.title}</h3>
    {section.paragraphs?.map((p, i) => {
      const [, letter, rest] = /^([A-H])\s+(.*)$/s.exec(p) ?? [, '', p]
      return <p key={i}>{letter && <b className="ielts-letter">{letter}</b>}{rest}</p>
    })}
  </article>
)

export const Transcript = ({ section }: { section: IeltsSection }) => (
  <div className="transcript" lang="en">
    {section.lines?.map((l, i) => <p key={i}><b className={`who ${l.s.startsWith('W') ? 'w' : 'm'}`}>{l.s}</b>{l.t}</p>)}
  </div>
)

/** Nhận xét của AI cho một bài viết hoặc một câu trả lời nói. */
export const Feedback = ({ r, improvedLabel }: { r: IeltsFeedback; improvedLabel: string }) => (
  <>
    <h3>Band {bandText(r.band)}</h3>
    <p>{r.summary}</p>
    {r.criteria.map(c => <p key={c.id}><b>{c.name}: {bandText(c.band)}</b><br /><small className="muted">{c.comment}</small></p>)}
    {r.fixes.length > 0 && <><h4>Nên sửa</h4><div className="fixes">{r.fixes.map((f, i) => (
      <p key={i}><s>{f.said}</s> → <b>{f.better}</b><br /><small className="muted">{f.why}</small></p>
    ))}</div></>}
    {r.improved && <details className="better-answer"><summary>{improvedLabel}</summary><p className="writing-text" lang="en">{r.improved}</p></details>}
  </>
)
