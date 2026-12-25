import { useEffect, useState } from 'react'
import { Link, useLocation, useParams } from 'react-router-dom'
import { modeName, PARTS, script } from './meta'
import { PartTag, ReviewQuestion, Stimulus } from './parts'
import { toeicApi, type ToeicExam, type ToeicGroup, type ToeicResult } from '@/api/english/toeic'
import { Bar, Failed, Loading, Page, Result, Tile, toneOf } from '@/components/ui'
import { useLoad } from '@/hooks/useLoad'
import { useTitle } from '@/hooks/useTitle'
import { usePrefs } from '@/lib/prefs'
import { speakLines, stopSpeaking } from '@/lib/voice'
import { clock } from '@/utils/clock'

type Filter = 'wrong' | 'all' | 'listening' | 'reading'

/** Kết quả một lần làm đề và xem lại từng câu (lời thoại, đáp án, giải thích). */
export default function ToeicAttempt() {
  const { attemptId = '' } = useParams()
  const state = useLocation().state as { result?: ToeicResult; exam?: ToeicExam } | null
  const id = Number(attemptId)
  const { data: result, error } = useLoad(() => (state?.result?.id === id ? Promise.resolve(state.result) : toeicApi.attempt(id)), [id])
  const { data: exam, error: examError } = useLoad<ToeicExam | undefined>(() => !result ? Promise.resolve(undefined)
    : state?.exam && state.exam.id === result.testId && state.exam.mode === result.mode ? Promise.resolve(state.exam) : toeicApi.exam(result.testId, result.mode), [result?.id])
  useTitle(result ? `Kết quả ${result.title}` : 'Kết quả TOEIC')
  useEffect(() => () => stopSpeaking(), [])
  if (error || examError) return <Failed error={(error ?? examError)!} back="/en/toeic" />
  if (!result || !exam) return <Loading />
  return <Page wide><Summary result={result} /><Review exam={exam} result={result} /></Page>
}

function Summary({ result: r }: { result: ToeicResult }) {
  const { toeicGoal } = usePrefs()
  const scaled = r.totalScaled ?? r.listeningScaled ?? r.readingScaled
  const max = r.totalScaled !== null ? 990 : 495
  const tone = scaled !== null ? toneOf(scaled, max, 0.7) : toneOf(r.score, r.total)
  return (
    <>
      <p className="back"><Link to="/en/toeic">Đề TOEIC</Link></p>
      <Result tone={tone}>
        <p className="muted">{r.title}, {modeName(r.mode)}</p>
        {scaled !== null
          ? <h2 className="big toeic-score">{scaled}<small>/{max}</small></h2>
          : <h2 className="big">{r.score}/{r.total}</h2>}
        <p>{scaled !== null ? `Đúng ${r.score}/${r.total} câu. Điểm thang ${max} là ước tính.` : `Đúng ${Math.round((r.score / Math.max(1, r.total)) * 100)}% số câu.`}
          {r.totalScaled !== null && toeicGoal > 0 && (r.totalScaled >= toeicGoal ? ` Đã vượt mục tiêu ${toeicGoal}!` : ` Còn ${toeicGoal - r.totalScaled} điểm nữa là tới mục tiêu ${toeicGoal}.`)}</p>
      </Result>
      <div className="tiles">
        {r.listeningScaled !== null && <Tile label="Nghe" value={`${r.listeningScaled}/495`} sub={`${r.listening}/100 câu đúng`} />}
        {r.readingScaled !== null && <Tile label="Đọc" value={`${r.readingScaled}/495`} sub={`${r.reading}/100 câu đúng`} />}
        <Tile label="Thời gian làm" value={clock(r.seconds)} sub={new Date(r.createdAt).toLocaleString('vi-VN', { dateStyle: 'medium', timeStyle: 'short' })} />
      </div>
      <section className="card">
        <h3>Theo từng Part</h3>
        <div className="skill-bars">{r.parts.map(p => (
          <div key={p.part} className="skill-bar"><span>Part {p.part}: {PARTS[p.part].name}</span><Bar value={p.total ? p.score / p.total : 0} /><b>{p.score}/{p.total}</b></div>
        ))}</div>
        <div className="actions">
          <Link className="btn" to={`/en/toeic/${r.testId}/${r.mode}`}>Làm lại</Link>
          {r.parts.length > 1 && (() => { const weak = [...r.parts].sort((a, b) => a.score / a.total - b.score / b.total)[0]
            return <Link className="btn ghost" to={`/en/toeic/${r.testId}/part${weak.part}`}>Luyện Part {weak.part} (yếu nhất)</Link> })()}
          <Link className="btn ghost" to="/en/toeic">Các đề khác</Link>
        </div>
      </section>
    </>
  )
}

function Review({ exam, result }: { exam: ToeicExam; result: ToeicResult }) {
  const { toeicRate } = usePrefs()
  const wrongCount = result.answers.filter(a => a.chosen !== a.correct).length
  const [filter, setFilter] = useState<Filter>(wrongCount ? 'wrong' : 'all')
  const [playing, setPlaying] = useState('')
  const byNum = new Map(result.answers.map(a => [a.num, a]))
  const keep = (g: ToeicGroup) => g.questions.some(q => {
    const a = byNum.get(q.num)
    return a && (filter === 'all' || (filter === 'wrong' && a.chosen !== a.correct) || (filter === 'listening' && g.part <= 4) || (filter === 'reading' && g.part >= 5))
  })
  async function play(g: ToeicGroup) {
    if (playing === g.id) { stopSpeaking(); setPlaying(''); return }
    setPlaying(g.id)
    await speakLines(script(g), 0.92 * toeicRate)
    setPlaying(p => (p === g.id ? '' : p))
  }
  const groups = exam.sections.flatMap(s => s.groups).filter(keep)
  const both = exam.sections.length > 1
  return (
    <>
      <div className="row section-head">
        <h2 className="grow">Xem lại bài</h2>
        <div className="seg" role="group" aria-label="Lọc câu">
          {([['wrong', `Câu sai và bỏ trống (${wrongCount})`], ['all', 'Tất cả'], ...(both ? [['listening', 'Phần nghe'], ['reading', 'Phần đọc']] : [])] as [Filter, string][]).map(([k, label]) => (
            <button key={k} aria-pressed={filter === k} onClick={() => setFilter(k)}>{label}</button>
          ))}
        </div>
      </div>
      {!groups.length && <p className="callout ok">Không có câu sai nào. Giỏi quá!</p>}
      {groups.map(g => (
        <section key={g.id} className={`card review-group ${g.texts ? 'split' : ''}`}>
          <div className="review-stim">
            <div className="row"><PartTag g={g} /><span className="grow" />
              {g.part <= 4 && <button className="btn ghost small-link" onClick={() => void play(g)}>{playing === g.id ? 'Dừng' : 'Nghe lại'}</button>}</div>
            <Stimulus g={g} review />
          </div>
          <div className="review-qs">
            {g.questions.filter(q => filter !== 'wrong' || byNum.get(q.num)!.chosen !== byNum.get(q.num)!.correct)
              .map(q => <ReviewQuestion key={q.num} q={q} part={g.part} a={byNum.get(q.num)!} />)}
          </div>
        </section>
      ))}
    </>
  )
}
