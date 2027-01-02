import { useState } from 'react'
import { Link, useParams } from 'react-router-dom'
import { type Kind, KINDS, kindOf } from './analyse'
import { Dictate } from './Dictate'
import { bandText, loadUnsure, modeName } from './meta'
import { Group, Passage, Transcript } from './parts'
import { aiApi } from '@/api/ai'
import { ieltsApi, type IeltsResult } from '@/api/english/ielts'
import { Bar, Failed, Loading, Page, Result, toneOf } from '@/components/ui'
import { WordSheet } from '@/features/english/vocabulary'
import { useLoad } from '@/hooks/useLoad'
import { useTitle } from '@/hooks/useTitle'
import { clock } from '@/utils/clock'
import { isAccepted } from '@/utils/englishText'

export default function IeltsReviewPage() {
  const { attemptId = '' } = useParams()
  const { data, error } = useLoad(() => ieltsApi.attempt(+attemptId), [attemptId])
  useTitle('Kết quả IELTS')
  if (error) return <Failed error={error} back="/en/ielts" />
  if (!data) return <Loading />
  return <Review key={data.id} data={data} />
}

function Review({ data }: { data: IeltsResult }) {
  const wrong = data.answers.filter(a => !a.right)
  // Tự làm lại câu sai trước khi xem đáp án nhớ lâu hơn đọc đáp án ngay
  const [retry, setRetry] = useState(false)
  const unsure = loadUnsure(data.id)
  // Sai mà tưởng là đúng: đáng xem trước nhất, và sửa được thì nhớ lâu
  const sure = unsure ? wrong.filter(a => a.chosen && !unsure.includes(a.num)) : []
  return (
    <Page wide>
      <p className="back"><Link to="/en/ielts">Luyện thi IELTS</Link> / {data.title}</p>
      <Result tone={toneOf(data.score, data.total)}>
        <h2 className="big">{data.band === null ? `${data.score}/${data.total}` : `Band ${bandText(data.band)}`}</h2>
        <p>{modeName(data.mode)}: đúng {data.score}/{data.total} câu trong {clock(data.seconds)}.{data.band !== null ? ' Band là ước tính.' : ''}</p>
      </Result>
      {retry ? <Retry data={data} onDone={() => setRetry(false)} /> : (
        <>
          <ByKind data={data} />
          {wrong.length > 0 && (
            <section className="review-banner">
              <span className="review-icon" aria-hidden>🔁</span>
              <span className="grow"><b>Làm lại {wrong.length} câu chưa đúng trước khi xem đáp án</b><small>{sure.length ? `Chú ý câu ${sure.map(a => a.num).join(', ')}: bạn không đánh dấu đoán mà vẫn sai.` : 'Tự nghĩ lại giúp nhớ lâu hơn đọc đáp án. Đừng kéo xuống vội.'}</small></span>
              <button className="btn" onClick={() => { setRetry(true); window.scrollTo({ top: 0 }) }}>Làm lại</button>
            </section>
          )}
          <Answers data={data} />
        </>
      )}
      <div className="actions">
        <Link className="btn" to={`/en/ielts/${data.testId}/${data.mode}`}>Làm lại cả bài</Link>
        <Link className="btn ghost" to="/en/ielts">Về danh sách đề</Link>
      </div>
    </Page>
  )
}

/** Tỉ lệ đúng theo dạng câu, kèm cách luyện cho dạng yếu nhất. */
function ByKind({ data }: { data: IeltsResult }) {
  const marks = new Map(data.answers.map(a => [a.num, a.right]))
  const totals = new Map<Kind, { right: number; all: number }>()
  for (const s of data.sections) for (const g of s.groups) for (const q of g.questions) {
    const kind = kindOf(g, q.num)
    const t = totals.get(kind) ?? { right: 0, all: 0 }
    totals.set(kind, { right: t.right + (marks.get(q.num) ? 1 : 0), all: t.all + 1 })
  }
  const rows = [...totals].sort((a, b) => a[1].right / a[1].all - b[1].right / b[1].all)
  const weakest = rows[0]
  return (
    <section className="card" aria-label="Kết quả theo dạng câu">
      <h3>Theo dạng câu</h3>
      {rows.map(([kind, t]) => (
        <div key={kind} className="row ielts-kind">
          <span className="grow">{KINDS[kind].name}</span>
          <span className="progress wide"><Bar value={t.right / t.all} /><small>{t.right}/{t.all}</small></span>
        </div>
      ))}
      {weakest && weakest[1].right < weakest[1].all && <p className="callout"><b>Nên luyện:</b> {KINDS[weakest[0]].tip}</p>}
    </section>
  )
}

/** Câu thoại chứa đáp án; đáp án là một lựa chọn diễn đạt lại thì không tìm được. */
const lineWith = (lines: { s: string; t: string }[], answer: string) => {
  const found = lines.find(l => l.t.toLowerCase().includes(answer.toLowerCase()))
  if (!found) return undefined
  const sentence = found.t.split(/(?<=[.?!])\s+/).find(x => x.toLowerCase().includes(answer.toLowerCase()))
  return { s: found.s, t: sentence ?? found.t }
}

/** Chỉ hiện các câu chưa đúng, để trống ô trả lời; bấm kiểm tra mới chấm. */
function Retry({ data, onDone }: { data: IeltsResult; onDone: () => void }) {
  const right = new Map(data.answers.map(a => [a.num, a.correct]))
  const wrong = new Set(data.answers.filter(a => !a.right).map(a => a.num))
  const [answers, setAnswers] = useState<Record<number, string>>({})
  const [checked, setChecked] = useState(false)
  const fixed = [...wrong].filter(n => isAccepted(answers[n] ?? '', [right.get(n)!])).length
  return (
    <>
      {data.sections.map(s => {
        const groups = s.groups.map(g => ({ ...g, questions: g.questions.filter(q => wrong.has(q.num)) })).filter(g => g.questions.length)
        if (!groups.length) return null
        return (
          <section key={s.id} className="card">
            <h3 lang="en">{s.title}</h3>
            <details className="better-answer">
              <summary>{s.lines ? 'Lời thoại (cố nhớ trước rồi mới mở)' : 'Xem bài đọc'}</summary>
              {s.lines ? <Transcript section={s} /> : <Passage section={s} />}
            </details>
            {groups.map((g, i) => <Group key={i} group={g} answers={answers} onAnswer={checked ? undefined : (n, v) => setAnswers(a => ({ ...a, [n]: v }))}
              after={s.lines ? n => { const line = lineWith(s.lines!, right.get(n)!); return line && <Dictate line={line} /> } : undefined} />)}
          </section>
        )
      })}
      {checked && <p className="callout ok" role="status">Lần này bạn sửa được {fixed}/{wrong.size} câu. Xem đáp án và giải thích để hiểu chỗ còn sai.</p>}
      <div className="actions">
        {!checked && <button className="btn" onClick={() => setChecked(true)}>Kiểm tra</button>}
        <button className="btn ghost" onClick={() => { onDone(); window.scrollTo({ top: 0 }) }}>Xem đáp án và giải thích</button>
      </div>
    </>
  )
}

/** Toàn bộ đáp án, lời thoại và bài đọc. Bấm vào một từ trong đó để tra và đưa vào lịch ôn. */
function Answers({ data }: { data: IeltsResult }) {
  const { data: ai } = useLoad(aiApi.status, [])
  const [word, setWord] = useState<{ word: string; context: string }>()
  const marks = new Map(data.answers.map(a => [a.num, a]))
  const chosen = Object.fromEntries(data.answers.map(a => [a.num, a.chosen]))
  const pick = () => {
    const selected = window.getSelection()
    const text = selected?.toString().trim() ?? ''
    if (!/^[A-Za-z][A-Za-z' -]{1,40}$/.test(text)) return
    setWord({ word: text, context: (selected?.anchorNode?.parentElement?.closest('p')?.textContent ?? '').slice(0, 400) })
  }
  return (
    <>
      <p className="muted small">Gặp từ lạ trong bài đọc hay lời thoại: bôi chọn (điện thoại: nhấn giữ) để tra và lưu vào Từ vựng.</p>
      {data.sections.map(s => (
        <section key={s.id} className="card">
          <h3 lang="en">{s.title}</h3>
          <details className="better-answer" onMouseUp={pick} onTouchEnd={pick}>
            <summary>{s.lines ? 'Xem lời thoại' : 'Xem bài đọc'}</summary>
            {s.lines ? <Transcript section={s} /> : <Passage section={s} />}
          </details>
          {s.groups.map((g, i) => <Group key={i} group={g} answers={chosen} marks={marks} />)}
        </section>
      ))}
      {word && <WordSheet word={word.word} context={word.context} aiEnabled={!!ai?.enabled} onClose={() => setWord(undefined)} />}
    </>
  )
}
