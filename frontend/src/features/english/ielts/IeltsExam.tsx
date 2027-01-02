import { useEffect, useRef, useState } from 'react'
import { Link, useNavigate, useParams } from 'react-router-dom'
import { clearDraft, loadDraft, modeName, saveDraft, saveUnsure } from './meta'
import { Group, Passage, Transcript } from './parts'
import { ieltsApi, type IeltsExam, type IeltsSection } from '@/api/english/ielts'
import { Failed, Loading, Page } from '@/components/ui'
import { useLoad } from '@/hooks/useLoad'
import { useTitle } from '@/hooks/useTitle'
import { setPrefs, usePrefs } from '@/lib/prefs'
import { canSpeak, speakLines, stopSpeaking, unlockSpeech } from '@/lib/voice'
import { clock } from '@/utils/clock'

export default function IeltsExamPage() {
  const { id = '', mode = 'listening' } = useParams()
  const { data, error } = useLoad(() => ieltsApi.exam(id, mode), [id, mode])
  useTitle(data ? `${data.title}: ${modeName(data.mode)}` : 'Đề IELTS')
  if (error) return <Failed error={error} back="/en/ielts" />
  if (!data) return <Loading />
  return <Runner key={`${id}:${mode}`} exam={data} />
}

const newToken = () => globalThis.crypto?.randomUUID?.() ?? `${Date.now().toString(36)}-${Math.random().toString(36).slice(2, 12)}`

function Runner({ exam }: { exam: IeltsExam }) {
  const navigate = useNavigate()
  const [draft] = useState(() => loadDraft(exam.id, exam.mode))
  const [token] = useState(() => draft?.token ?? newToken())
  const [answers, setAnswers] = useState<Record<number, string>>(draft?.answers ?? {})
  const [played, setPlayed] = useState<string[]>(draft?.played ?? [])
  const [elapsed, setElapsed] = useState(draft?.elapsed ?? 0)
  const [index, setIndex] = useState(0)
  const [unsure, setUnsure] = useState<number[]>(draft?.unsure ?? [])
  const [busy, setBusy] = useState(false)
  const [pane, setPane] = useState<'text' | 'questions'>('text')   // màn hẹp: xem bài đọc hoặc câu hỏi
  const [error, setError] = useState('')
  const live = useRef(true)
  const done = useRef(false)
  const timed = exam.minutes !== null
  const left = timed ? Math.max(0, exam.minutes! * 60 - elapsed) : null
  const section = exam.sections[index]
  const total = exam.sections.reduce((n, s) => n + s.groups.reduce((m, g) => m + g.questions.length, 0), 0)
  const answered = Object.values(answers).filter(a => a.trim()).length

  useEffect(() => { live.current = true; return () => { live.current = false; stopSpeaking() } }, [])
  useEffect(() => { const t = setInterval(() => setElapsed(e => e + 1), 1000); return () => clearInterval(t) }, [])
  useEffect(() => {
    if (!done.current && (draft || answered || played.length)) saveDraft(exam.id, exam.mode, { token, answers, played, elapsed, at: Date.now(), unsure })
  }, [answers, played, elapsed, unsure]) // eslint-disable-line react-hooks/exhaustive-deps

  async function submit() {
    if (busy) return
    setBusy(true); setError(''); stopSpeaking()
    try {
      const r = await ieltsApi.submit(exam.id, { mode: exam.mode, token, answers, seconds: elapsed })
      done.current = true
      clearDraft(exam.id, exam.mode)
      saveUnsure(r.id, unsure)
      if (live.current) navigate(`/en/ielts/attempt/${r.id}`, { replace: true })
    } catch (e) { if (live.current) { setError((e as Error).message); setBusy(false) } }
  }
  // Hết giờ thì nộp; nộp lỗi (mất mạng) thì người học bấm Nộp lại
  useEffect(() => { if (left === 0 && !error) void submit() }, [left === 0]) // eslint-disable-line react-hooks/exhaustive-deps

  const finish = () => { if (answered === total || confirm(`Còn ${total - answered} câu chưa trả lời. Nộp bài?`)) void submit() }
  const go = (i: number) => { stopSpeaking(); setIndex(i); setPane('text'); window.scrollTo({ top: 0 }) }
  const groups = section.groups.map((g, i) => (
    <Group key={i} group={g} answers={answers} onAnswer={(n, v) => setAnswers(a => ({ ...a, [n]: v }))}
      unsure={unsure} onUnsure={n => setUnsure(u => u.includes(n) ? u.filter(x => x !== n) : [...u, n])} />
  ))

  return (
    <Page wide>
      <p className="back"><Link to="/en/ielts">Luyện thi IELTS</Link> / {exam.title}</p>
      <div className="exam-bar">
        <b className="grow">{modeName(exam.mode)}</b>
        <span>{answered}/{total} câu</span>
        <span className={left !== null && left <= 300 ? 'bad-text' : ''} role="timer" aria-label={timed ? 'Thời gian còn lại' : 'Thời gian đã làm'}>{clock(left ?? elapsed)}</span>
        <button className="btn" disabled={busy} onClick={finish}>{busy ? 'Đang nộp…' : 'Nộp bài'}</button>
      </div>
      {error && <p className="callout bad" role="alert">{error}</p>}
      {exam.sections.length > 1 && (
        <div className="seg" role="tablist">
          {exam.sections.map((s, i) => <button key={s.id} role="tab" aria-selected={i === index} onClick={() => go(i)}>{s.lines ? `Part ${s.id.slice(1)}` : `Passage ${s.id.slice(1)}`}</button>)}
        </div>
      )}

      {section.paragraphs ? (
        <>
          <div className="seg ielts-panes" role="group" aria-label="Xem">
            <button aria-pressed={pane === 'text'} onClick={() => setPane('text')}>Bài đọc</button>
            <button aria-pressed={pane === 'questions'} onClick={() => setPane('questions')}>Câu hỏi</button>
          </div>
          <div className={`ielts-read show-${pane}`}>
            <div className="card"><Passage section={section} /></div>
            <div className="card">{groups}</div>
          </div>
        </>
      ) : (
        <div className="card">
          <h3 lang="en">{section.title}</h3>
          <Player key={section.id} section={section} once={exam.mode === 'listening'} played={played.includes(section.id)}
            onPlay={() => setPlayed(p => p.includes(section.id) ? p : [...p, section.id])} />
          {groups}
        </div>
      )}

      <div className="actions">
        {index > 0 && <button className="btn ghost" onClick={() => go(index - 1)}>Phần trước</button>}
        {index < exam.sections.length - 1
          ? <button className="btn" onClick={() => go(index + 1)}>Phần sau</button>
          : <button className="btn" disabled={busy} onClick={finish}>Nộp bài</button>}
      </div>
    </Page>
  )
}

/** Phát phần nghe bằng giọng đọc của máy. Làm cả bài thi thì mỗi phần chỉ nghe một lần. */
function Player({ section, once, played, onPlay }: { section: IeltsSection; once: boolean; played: boolean; onPlay: () => void }) {
  const [playing, setPlaying] = useState(false)
  const turn = useRef(0)
  const { ieltsRate } = usePrefs()
  if (!canSpeak) return (
    <><p className="callout">Trình duyệt này không đọc được thành tiếng, nên hiện lời thoại để bạn vẫn luyện được.</p><Transcript section={section} /></>
  )
  const play = async () => {
    const mine = ++turn.current
    unlockSpeech(); setPlaying(true); onPlay()
    await speakLines([...(section.intro ? [{ s: 'N', t: section.intro }] : []), ...(section.lines ?? [])], once ? 0.95 : 0.95 * ieltsRate)
    if (mine === turn.current) setPlaying(false)
  }
  const spent = once && played && !playing
  return (
    <div className="actions">
      {playing && !once
        ? <button className="btn ghost" onClick={() => { turn.current++; stopSpeaking(); setPlaying(false) }}>Dừng</button>
        : <button className="btn" disabled={playing || spent} onClick={play}>{playing ? 'Đang phát…' : spent ? 'Đã nghe' : '▶ Nghe'}</button>}
      {!once && (
        <label className="inline small">Tốc độ
          <select value={ieltsRate} onChange={e => setPrefs({ ieltsRate: +e.target.value })}>
            {[0.75, 0.85, 1, 1.1, 1.25].map(r => <option key={r} value={r}>{r === 1 ? 'Như thi' : `${r}×`}</option>)}
          </select>
        </label>
      )}
      <small className="muted">{once ? 'Như thi thật: mỗi phần chỉ nghe một lần, hãy đọc câu hỏi trước.' : 'Luyện tập: nghe lại bao nhiêu lần cũng được.'}</small>
    </div>
  )
}
