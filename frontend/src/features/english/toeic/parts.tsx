import { Fragment } from 'react'
import { LETTERS, PARTS, SPEAKER } from './meta'
import type { ToeicAnswer, ToeicGraphic, ToeicGroup, ToeicQuestion, ToeicText } from '@/api/english/toeic'
import { Icon } from '@/components/ui'

/* Các phần hiển thị dùng chung cho trang làm bài và trang xem lại. */

const KIND: Record<string, string> = {
  'e-mail': 'E-mail', letter: 'Thư', notice: 'Thông báo', advertisement: 'Quảng cáo', article: 'Bài báo', memo: 'Thông báo nội bộ',
  'text-message chain': 'Tin nhắn', 'online chat discussion': 'Trò chuyện trực tuyến', invoice: 'Hóa đơn', schedule: 'Lịch',
  form: 'Phiếu', 'Web page': 'Trang web', 'online review': 'Đánh giá', coupon: 'Phiếu ưu đãi', information: 'Thông tin',
  instructions: 'Hướng dẫn', brochure: 'Tờ giới thiệu', receipt: 'Biên lai', survey: 'Phiếu khảo sát', agenda: 'Chương trình họp',
  itinerary: 'Lịch trình', announcement: 'Thông báo', review: 'Đánh giá', 'press release': 'Thông cáo báo chí', report: 'Báo cáo',
}

/** Bức ảnh Part 1, thay bằng lời mô tả. */
export const Scene = ({ text }: { text: string }) => (
  <figure className="toeic-scene">
    <span className="scene-icon" aria-hidden>📷</span>
    <figcaption><small>Bức ảnh (mô tả thay cho ảnh in trong đề)</small>{text}</figcaption>
  </figure>
)

export const Graphic = ({ g }: { g: ToeicGraphic }) => (
  <div className="toeic-graphic">
    <div className="table"><table>
      <caption>{g.title}</caption>
      <thead><tr>{g.columns.map(c => <th key={c}>{c}</th>)}</tr></thead>
      <tbody>{g.rows.map((r, i) => <tr key={i}>{r.map((c, j) => <td key={j}>{c}</td>)}</tr>)}</tbody>
    </table></div>
  </div>
)

/** Lời thoại (chỉ hiện khi xem lại). */
export const Transcript = ({ g }: { g: ToeicGroup }) => (
  <div className="transcript">
    {g.part === 2 && g.questions[0].text && <p><b className="who">Hỏi</b>{g.questions[0].text}</p>}
    {(g.part === 1 || g.part === 2) && g.questions[0].options.map((o, i) => <p key={i}><b className="who">{LETTERS[i]}</b>{o}</p>)}
    {g.lines?.map((l, i) => <p key={i}><b className={`who ${l.s.startsWith('W') ? 'w' : 'm'}`}>{SPEAKER[l.s] ?? l.s}</b>{l.t}</p>)}
  </div>
)

/** Văn bản phần đọc. Dòng bắt đầu bằng | là bảng, - là danh sách; [[131]] là chỗ trống Part 6, [1]–[4] là vị trí chèn câu. */
export function Doc({ text, active, onBlank }: { text: ToeicText; active?: number; onBlank?: (n: number) => void }) {
  return (
    <article className="toeic-doc">
      <small className="doc-kind">{KIND[text.kind] ?? text.kind}</small>
      {text.title && <h4>{text.title}</h4>}
      {text.body.split(/\n\s*\n/).map((b, i) => <Block key={i} text={b} active={active} onBlank={onBlank} />)}
    </article>
  )
}

function Block({ text, active, onBlank }: { text: string; active?: number; onBlank?: (n: number) => void }) {
  const lines = text.split('\n').map(l => l.trimEnd())
  if (lines.every(l => l.trim().startsWith('|'))) {
    const rows = lines.map(l => l.trim().replace(/^\||\|$/g, '').split('|').map(c => c.trim()))
    return (
      <div className="table"><table>
        <thead><tr>{rows[0].map((c, i) => <th key={i}>{c}</th>)}</tr></thead>
        <tbody>{rows.slice(1).map((r, i) => <tr key={i}>{r.map((c, j) => <td key={j}>{c}</td>)}</tr>)}</tbody>
      </table></div>
    )
  }
  // Gom các dòng liền nhau cùng loại: đoạn văn (xuống dòng giữ nguyên) và danh sách gạch đầu dòng
  const runs: { list: boolean; lines: string[] }[] = []
  for (const l of lines) {
    const list = l.trim().startsWith('- ')
    const last = runs[runs.length - 1]
    if (last && last.list === list) last.lines.push(list ? l.trim().slice(2) : l)
    else runs.push({ list, lines: [list ? l.trim().slice(2) : l] })
  }
  return <>{runs.map((r, i) => r.list
    ? <ul key={i}>{r.lines.map((l, j) => <li key={j}><Inline text={l} active={active} onBlank={onBlank} /></li>)}</ul>
    : <p key={i}>{r.lines.map((l, j) => <Fragment key={j}>{j > 0 && <br />}<Inline text={l} active={active} onBlank={onBlank} /></Fragment>)}</p>)}</>
}

function Inline({ text, active, onBlank }: { text: string; active?: number; onBlank?: (n: number) => void }) {
  return <>{text.split(/(\[\[\d+\]\]|\[[1-4]\])/).map((p, i) => {
    const blank = /^\[\[(\d+)\]\]$/.exec(p)
    if (blank) {
      const n = +blank[1]
      return <button key={i} type="button" className={`blank ${active === n ? 'on' : ''}`} onClick={() => onBlank?.(n)} aria-label={`Chỗ trống câu ${n}`}>{n}</button>
    }
    if (/^\[[1-4]\]$/.test(p)) return <b key={i} className="slot">{p}</b>
    return p
  })}</>
}

/** Phần đề của một nhóm câu: ảnh (Part 1), bảng (Part 3–4), văn bản (Part 6–7). Lời thoại chỉ hiện khi xem lại. */
export function Stimulus({ g, review, active, onBlank }: { g: ToeicGroup; review?: boolean; active?: number; onBlank?: (n: number) => void }) {
  return (
    <>
      {g.scene && <Scene text={g.scene} />}
      {g.intro && g.part >= 3 && <p className="toeic-intro">{g.intro}</p>}
      {g.graphic && <Graphic g={g.graphic} />}
      {g.texts && <div className="toeic-docs">{g.texts.map((t, i) => <Doc key={i} text={t} active={active} onBlank={onBlank} />)}</div>}
      {review && g.part <= 4 && <Transcript g={g} />}
    </>
  )
}

/** Một câu khi đang làm bài. Part 1–2 chỉ có nút A B C (D), vì các lựa chọn chỉ được đọc to. */
export function QuestionCard({ q, part, value, onPick, flagged, onFlag, disabled }: {
  q: ToeicQuestion; part: number; value: number | undefined; onPick: (i: number) => void
  flagged: boolean; onFlag: () => void; disabled?: boolean
}) {
  const audioOnly = part <= 2
  const title = part === 1 ? 'Chọn câu mô tả đúng nhất bức ảnh.' : part === 2 ? 'Chọn câu đáp phù hợp nhất.' : part === 6 && !q.text ? 'Chọn từ, cụm từ hoặc câu điền vào chỗ trống.' : q.text
  return (
    <fieldset className={`question toeic-q ${value === undefined ? '' : 'done'}`} id={`q-${q.num}`} disabled={disabled}>
      <legend className="sr">Câu {q.num}</legend>
      <div className="q-head">
        <b className="q-num">{q.num}</b>
        <span className="grow q-text">{title}</span>
        <button type="button" className={`flag ${flagged ? 'on' : ''}`} onClick={onFlag} aria-pressed={flagged} title="Đánh dấu để xem lại">
          <svg viewBox="0 0 24 24" aria-hidden><path d="M5 21V4M5 4h11l-2 4 2 4H5" /></svg><span className="sr">Đánh dấu câu {q.num}</span>
        </button>
      </div>
      <div className={audioOnly ? 'letter-row' : 'options'}>
        {q.options.map((o, i) => (
          <label key={i} className={`option ${audioOnly ? 'letter' : ''}`}>
            <input type="radio" name={`q${q.num}`} checked={value === i} onChange={() => onPick(i)} />
            <kbd>{LETTERS[i]}</kbd>{!audioOnly && <span>{o}</span>}
          </label>
        ))}
      </div>
    </fieldset>
  )
}

/** Một câu khi xem lại: đáp án đúng, câu đã chọn, giải thích. */
export function ReviewQuestion({ q, part, a }: { q: ToeicQuestion; part: number; a: ToeicAnswer }) {
  const title = part === 1 ? 'Câu mô tả đúng bức ảnh' : part === 2 ? 'Câu đáp phù hợp' : q.text ?? 'Điền vào chỗ trống'
  const state = a.chosen < 0 ? 'blank' : a.chosen === a.correct ? 'right' : 'wrong'
  return (
    <div className={`question toeic-q review ${state}`} id={`q-${q.num}`}>
      <div className="q-head">
        <b className="q-num">{q.num}</b>
        <span className="grow q-text">{title}</span>
        <small className={`q-state ${state}`}>{state === 'right' ? 'Đúng' : state === 'wrong' ? 'Sai' : 'Bỏ trống'}</small>
      </div>
      {q.options.map((o, i) => (
        <div key={i} className={`option ${i === a.correct ? 'right' : i === a.chosen ? 'wrong' : ''}`}>
          <kbd>{LETTERS[i]}</kbd><span>{o}</span>
        </div>
      ))}
      <p className="callout explain">{a.explain}</p>
    </div>
  )
}

export const PartTag = ({ g }: { g: ToeicGroup }) => {
  const first = g.questions[0].num, last = g.questions[g.questions.length - 1].num
  return <span className="section-tag">Part {g.part}: {PARTS[g.part].name}, câu {first === last ? first : `${first}–${last}`}</span>
}

/** Bảng số câu: đã làm, đang ở, đánh dấu. Câu không bấm được khi đề không cho quay lại (phần nghe thi thật). */
export function Navigator({ groups, answers, flags, current, canJump, onJump }: {
  groups: { kind: string; nums: number[] }[]; answers: Record<number, number>; flags: number[]
  current: number[]; canJump: (n: number) => boolean; onJump: (n: number) => void
}) {
  return (
    <div className="toeic-nav">
      {groups.map(s => (
        <div key={s.kind}>
          <small className="muted">{s.kind === 'listening' ? 'Phần nghe' : 'Phần đọc'}</small>
          <div className="nav-grid">
            {s.nums.map(n => (
              <button key={n} type="button" disabled={!canJump(n)} onClick={() => onJump(n)}
                className={`${answers[n] !== undefined ? 'done' : ''} ${current.includes(n) ? 'here' : ''} ${flags.includes(n) ? 'flagged' : ''}`}
                aria-label={`Câu ${n}${answers[n] !== undefined ? ', đã làm' : ''}${flags.includes(n) ? ', đã đánh dấu' : ''}`}>{n}</button>
            ))}
          </div>
        </div>
      ))}
      <p className="nav-key small muted"><i className="k done" /> đã làm <i className="k here" /> đang xem <i className="k flagged" /> đánh dấu</p>
    </div>
  )
}

export const SoundIcon = () => <Icon name="sound" />
