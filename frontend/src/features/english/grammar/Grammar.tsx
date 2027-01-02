import { useState } from 'react'
import { Link, useParams, useSearchParams } from 'react-router-dom'
import { grammarApi, type GrammarExercise, type GrammarResult, type GrammarUnit } from '@/api/english/grammar'
import { Speak } from '@/components/Speak'
import { Bar, Failed, Loading, Page, Result, toneOf } from '@/components/ui'
import { useLoad } from '@/hooks/useLoad'
import { useTitle } from '@/hooks/useTitle'
import { sfx } from '@/lib/sound'

const GROUPS = [
  { id: '', name: 'Ngữ pháp', hint: 'Các chủ điểm người Việt hay sai ở trình độ B1–B2.' },
  { id: 'TOEIC', name: 'TOEIC', hint: 'Cách làm và bẫy của từng Part, ngữ pháp hay ra trong đề.' },
  { id: 'IELTS', name: 'IELTS', hint: 'Cách làm từng dạng câu, cách viết và nói để lên band.' },
]

export function GrammarList() {
  useTitle('Bài học tiếng Anh')
  const { data, error } = useLoad(grammarApi.list, [])
  const [params, setParams] = useSearchParams()
  const tab = GROUPS.find(g => g.id === params.get('nhom')) ?? GROUPS[0]
  const [q, setQ] = useState('')
  if (error) return <Failed error={error} back="/en" />
  if (!data) return <Loading />
  return (
    <Page>
      <p className="back"><Link to="/en">Tiếng Anh</Link></p>
      <h1>Bài học</h1>
      <div className="seg" role="tablist">
        {GROUPS.map(g => <button key={g.id} role="tab" aria-selected={g === tab} onClick={() => setParams(g.id ? { nhom: g.id } : {}, { replace: true })}>{g.name}</button>)}
      </div>
      <p className="muted">{tab.hint} Mỗi bài có lý thuyết ngắn, ví dụ nghe được và câu luyện chấm ngay.</p>
      {(() => {
        const all = data.filter(u => (u.group ?? '') === tab.id)
        const done = all.filter(u => u.best !== null).length
        return <p className="progress wide"><Bar value={all.length ? done / all.length : 0} /><small>{done}/{all.length} bài đã làm</small></p>
      })()}
      <div className="toolbar"><input className="input grow" type="search" value={q} onChange={e => setQ(e.target.value)} placeholder="Tìm bài học…" aria-label="Tìm bài học" /></div>
      <ul className="cards compact">
        {data.filter(u => (u.group ?? '') === tab.id && `${u.title} ${u.summary}`.toLowerCase().includes(q.trim().toLowerCase())).map(u => (
          <li key={u.id}><Link to={`/en/grammar/${u.id}`}>
            <span className="grow"><b>{u.title}</b><small>{u.summary}</small></span>
            <span className="progress wide"><Bar value={(u.best ?? 0) / 100} /><small>{u.best === null ? 'Chưa làm' : `Tốt nhất ${u.best}%`}</small></span>
          </Link></li>
        ))}
      </ul>
    </Page>
  )
}

export default function GrammarPage() {
  const { id = '' } = useParams()
  const { data, error } = useLoad(() => grammarApi.get(id), [id])
  if (error) return <Failed error={error} back="/en/grammar" />
  if (!data) return <Loading />
  return <Unit unit={data} />
}

function Unit({ unit }: { unit: GrammarUnit }) {
  useTitle(unit.title)
  const [answers, setAnswers] = useState<Record<string, string>>({})
  const [result, setResult] = useState<GrammarResult>()
  const [error, setError] = useState('')
  const [busy, setBusy] = useState(false)
  const set = (id: string, v: string) => setAnswers(a => ({ ...a, [id]: v }))
  const filled = unit.exercises.filter(e => (answers[e.id] ?? '').trim()).length

  async function submit() {
    setBusy(true); setError('')
    try {
      const r = await grammarApi.answer(unit.id, answers)
      setResult(r)
      if (r.score < r.total) (r.score / r.total >= 0.5 ? sfx.right : sfx.wrong)()
      window.scrollTo({ top: 0, behavior: 'smooth' })
    } catch (e) { setError((e as Error).message) }
    finally { setBusy(false) }
  }
  function again() { setAnswers({}); setResult(undefined); window.scrollTo({ top: 0, behavior: 'smooth' }) }

  return (
    <Page>
      <p className="back"><Link to="/en/grammar">Ngữ pháp</Link> / {unit.level}</p>
      <h1>{unit.title}</h1>
      <p className="muted">{unit.summary}</p>

      {result && (
        <Result tone={toneOf(result.score, result.total)}>
          <h2 className="big">{result.score}/{result.total}</h2>
          <p>{result.score === result.total ? 'Không sai câu nào. Chủ điểm này bạn nắm chắc rồi!' : 'Xem lại các câu sai bên dưới, đọc giải thích rồi làm lại nhé.'}</p>
          <div className="actions"><button className="btn" onClick={again}>Làm lại</button><Link className="btn ghost" to="/en/grammar">Chủ điểm khác</Link></div>
        </Result>
      )}

      {!result && unit.rules.map(r => (
        <section key={r.title} className="card">
          <h3>{r.title}</h3>
          <p>{r.text}</p>
          <ul className="examples">{r.examples.map(x => <li key={x}><Speak text={x.replace(/^.*→\s*/, '')} /><span>{x}</span></li>)}</ul>
        </section>
      ))}

      <h2 className="label">Luyện tập</h2>
      {unit.exercises.map((e, i) => <Exercise key={e.id} n={i + 1} e={e} value={answers[e.id] ?? ''} onChange={v => set(e.id, v)} result={result?.results.find(r => r.id === e.id)} />)}

      {error && <p className="callout bad" role="alert">{error}</p>}
      {!result && (
        <div className="submit-bar">
          <span>Đã làm {filled}/{unit.exercises.length} câu</span>
          <button className="btn" disabled={busy || filled === 0} onClick={submit}>Nộp bài</button>
        </div>
      )}
    </Page>
  )
}

function Exercise({ n, e, value, onChange, result }: { n: number; e: GrammarExercise; value: string; onChange: (v: string) => void; result?: GrammarResult['results'][number] }) {
  const done = !!result
  if (e.type === 'choice') return (
    <fieldset className="question">
      <legend className="sr">Câu {n}</legend>
      <h3>{n}. {e.text}</h3>
      {e.options!.map((o, i) => {
        const chosen = value === String(i)
        const state = !result ? '' : o === result.expected ? 'right' : chosen ? 'wrong' : ''
        return <label key={i} className={`option ${state}`}><input type="radio" name={e.id} disabled={done} checked={chosen} onChange={() => onChange(String(i))} /><span>{o}</span></label>
      })}
      {result && <p className="callout explain">{result.explain}</p>}
    </fieldset>
  )
  const [before, ...rest] = e.text.split('___')
  return (
    <div className="question">
      <h3 className="sr">Câu {n}</h3>
      <p className="gap-q"><b>{n}.</b> {before}
        <input className={`input ${!result ? '' : result.correct ? 'right' : 'wrong'}`} value={value} onChange={ev => onChange(ev.target.value)} disabled={done}
          size={Math.max(8, value.length + 2)} autoCapitalize="off" autoCorrect="off" spellCheck={false} aria-label={`Điền vào chỗ trống câu ${n}`} />
        {rest.join('___')}</p>
      {result && !result.correct && <p className="fixline">Đáp án: <b className="good-text">{result.expected}</b></p>}
      {result && <p className="callout explain">{result.explain}</p>}
    </div>
  )
}
