import { useEffect, useRef, useState } from 'react'
import { Link, useParams } from 'react-router-dom'
import { aiApi } from '@/api/ai'
import { writingApi, type WritingPrompt, type WritingResult, type WritingSummary } from '@/api/english/writing'
import { Speak } from '@/components/Speak'
import { Bar, Failed, Loading, Page, Result, toneOf } from '@/components/ui'
import { useLoad } from '@/hooks/useLoad'
import { useTitle } from '@/hooks/useTitle'
import { readOwn, removeOwn, writeOwn } from '@/lib/own'

const kinds: Record<WritingSummary['kind'], string> = { email: 'Email', message: 'Tin nhắn', paragraph: 'Đoạn văn' }

/** Khớp với WritingService.LeastWords ở server. */
const LEAST = 15

const countWords = (s: string) => s.trim() ? s.trim().split(/\s+/).length : 0

export function WritingList() {
  useTitle('Luyện viết')
  const { data, error } = useLoad(writingApi.list, [])
  if (error) return <Failed error={error} back="/en" />
  if (!data) return <Loading />
  return (
    <Page>
      <p className="back"><Link to="/en">Tiếng Anh</Link></p>
      <h1>Luyện viết</h1>
      <p className="muted">Viết email, tin nhắn hoặc đoạn văn ngắn theo tình huống thật. AI chỉ ra lỗi, gợi ý cách nói tự nhiên hơn và viết lại bài của bạn.</p>
      <ul className="cards compact">
        {data.map(w => (
          <li key={w.id}><Link to={`/en/write/${w.id}`}>
            <span className="grow"><b>{w.title}</b><small>{kinds[w.kind]}, {w.level}. {w.situation}</small></span>
            <span className="progress wide"><Bar value={(w.best ?? 0) / 100} /><small>{w.best === null ? 'Chưa viết' : `Tốt nhất ${w.best}`}</small></span>
          </Link></li>
        ))}
      </ul>
    </Page>
  )
}

export default function WritingPage() {
  const { id = '' } = useParams()
  const { data, error } = useLoad(() => writingApi.get(id), [id])
  const { data: ai } = useLoad(aiApi.status, [])
  if (error) return <Failed error={error} back="/en/write" />
  if (!data || !ai) return <Loading />
  return <Editor key={data.id} p={data} enabled={ai.enabled} />
}

function Editor({ p, enabled }: { p: WritingPrompt; enabled: boolean }) {
  useTitle(p.title)
  const key = `writing:${p.id}`
  const [text, setText] = useState(() => { const d = readOwn<unknown>(key); return typeof d === 'string' ? d : '' })
  const [busy, setBusy] = useState(false)
  const [error, setError] = useState('')
  const [result, setResult] = useState<WritingResult>()
  const [sample, setSample] = useState(false)
  const live = useRef(true)
  useEffect(() => { live.current = true; return () => { live.current = false } }, [])
  const words = countWords(text)
  const change = (v: string) => { setText(v); if (v) writeOwn(key, v); else removeOwn(key) }

  async function check() {
    setBusy(true); setError('')
    try {
      const r = await writingApi.check(p.id, text)
      if (!live.current) return
      setResult(r)
      window.scrollTo({ top: 0, behavior: 'smooth' })
    } catch (e) { if (live.current) setError((e as Error).message) }
    finally { if (live.current) setBusy(false) }
  }
  return (
    <Page>
      <p className="back"><Link to="/en/write">Luyện viết</Link> / {kinds[p.kind]}, {p.level}</p>
      <h1>{p.title}</h1>
      {result && <Feedback r={result} />}
      <section className="card">
        <p>{p.situation}</p>
        <p><b>{p.task}</b></p>
        <p className="muted small">Độ dài gợi ý: {p.minWords}–{p.maxWords} từ. Cụm từ có thể dùng:</p>
        <div className="chips">{p.hints.map(h => <span key={h} className="hint-chip">{h}</span>)}</div>
        <textarea className="input writing-box" rows={11} maxLength={3000} value={text} onChange={e => change(e.target.value)} disabled={busy} lang="en" spellCheck={false}
          placeholder="Viết bằng tiếng Anh ở đây…" aria-label="Bài viết của bạn" />
        <div className="actions">
          <button className="btn" disabled={!enabled || busy || words < LEAST} onClick={check}>{busy ? 'Đang chấm…' : result ? 'Chấm lại bản đã sửa' : 'Chấm bài'}</button>
          <button className="btn ghost" disabled={!sample && words < LEAST} onClick={() => setSample(!sample)}>{sample ? 'Ẩn bài mẫu' : 'Xem bài mẫu'}</button>
          <small className="muted">{words} từ{words < LEAST ? `, cần ít nhất ${LEAST}` : ''}</small>
        </div>
        {!enabled && <p className="callout">Trợ lý AI chưa được bật nên chưa chấm được. Bạn vẫn viết và so với bài mẫu được.</p>}
        {error && <p className="callout bad" role="alert">{error}</p>}
      </section>
      {sample && <section className="card fade"><h3>Bài mẫu <Speak text={p.sample} /></h3><p className="writing-text" lang="en">{p.sample}</p></section>}
    </Page>
  )
}

function Feedback({ r }: { r: WritingResult }) {
  return (
    <>
      <Result tone={toneOf(r.score, 100)}>
        <h2 className="big">{r.score}/100</h2>
        <p>{r.summary}</p>
      </Result>
      <section className="card report" aria-label="Nhận xét bài viết">
        <div className="report-grid">
          {([['Đúng yêu cầu', r.task], ['Ngữ pháp', r.grammar], ['Từ vựng', r.vocabulary], ['Tự nhiên', r.naturalness]] as const).map(([name, n]) => <div key={name}><small>{name}</small><b>{n}/10</b></div>)}
        </div>
        {r.strengths.length > 0 && <><h3>Bạn làm tốt</h3><ul>{r.strengths.map((s, i) => <li key={i}>{s}</li>)}</ul></>}
        {r.fixes.length > 0 && <><h3>Nên sửa</h3><div className="fixes">{r.fixes.map((f, i) => (
          <p key={i}>{f.kind === 'style' && <small className="tag">Tự nhiên hơn</small>} <s>{f.said}</s> → <b>{f.better}</b><br /><small className="muted">{f.why}</small></p>
        ))}</div></>}
        {r.improved && <details className="better-answer"><summary>Bản viết lại</summary><p className="writing-text" lang="en">{r.improved}</p></details>}
        <p className="muted small">Hãy tự sửa bài theo gợi ý rồi chấm lại: tự sửa nhớ lâu hơn đọc bản viết lại.</p>
      </section>
    </>
  )
}
