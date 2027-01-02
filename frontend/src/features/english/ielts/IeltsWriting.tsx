import { useEffect, useRef, useState } from 'react'
import { Link, useParams } from 'react-router-dom'
import { bandText } from './meta'
import { Feedback } from './parts'
import { aiApi } from '@/api/ai'
import { ieltsApi, type IeltsFeedback, type IeltsWritingTask } from '@/api/english/ielts'
import { Failed, Loading, Page } from '@/components/ui'
import { useLoad } from '@/hooks/useLoad'
import { useTitle } from '@/hooks/useTitle'
import { readOwn, removeOwn, writeOwn } from '@/lib/own'
import { countWords } from '@/utils/englishText'

const LEAST = 50

export default function IeltsWritingPage() {
  const { id = '' } = useParams()
  const { data, error } = useLoad(() => ieltsApi.papers(id), [id])
  const { data: ai } = useLoad(aiApi.status, [])
  const [task, setTask] = useState(1)
  useTitle(data ? `${data.title}: Writing` : 'IELTS Writing')
  if (error) return <Failed error={error} back="/en/ielts" />
  if (!data || !ai) return <Loading />
  const paper = data.writing.find(w => w.task === task) ?? data.writing[0]
  return (
    <Page>
      <p className="back"><Link to="/en/ielts">Luyện thi IELTS</Link> / {data.title}</p>
      <h1>Writing</h1>
      <div className="seg" role="tablist">
        {data.writing.map(w => <button key={w.task} role="tab" aria-selected={w === paper} onClick={() => setTask(w.task)}>Task {w.task}</button>)}
      </div>
      {paper && <Editor key={paper.task} testId={data.id} paper={paper} enabled={ai.enabled} />}
    </Page>
  )
}

function Editor({ testId, paper, enabled }: { testId: string; paper: IeltsWritingTask; enabled: boolean }) {
  const key = `ielts-writing:${testId}:${paper.task}`
  const [text, setText] = useState(() => { const d = readOwn<unknown>(key); return typeof d === 'string' ? d : '' })
  const [busy, setBusy] = useState(false)
  const [error, setError] = useState('')
  const [result, setResult] = useState<IeltsFeedback>()
  const bandKey = `ielts-writing-band:${testId}:${paper.task}`
  const [bands, setBands] = useState<number[]>(() => { const b = readOwn<unknown>(bandKey); return Array.isArray(b) ? b as number[] : [] })
  const live = useRef(true)
  useEffect(() => { live.current = true; return () => { live.current = false } }, [])
  const words = countWords(text)
  const change = (v: string) => { setText(v); if (v) writeOwn(key, v); else removeOwn(key) }

  async function check() {
    setBusy(true); setError('')
    try {
      const r = await ieltsApi.grade(testId, paper.task, text)
      const next = [...bands, r.band].slice(-10)
      writeOwn(bandKey, next)
      if (live.current) { setResult(r); setBands(next) }
    } catch (e) { if (live.current) setError((e as Error).message) }
    finally { if (live.current) setBusy(false) }
  }

  return (
    <>
      <section className="card">
        <h3 lang="en">{paper.title}</h3>
        <p className="writing-text" lang="en">{paper.prompt}</p>
        {paper.table && (
          <div className="toeic-graphic"><div className="table"><table lang="en">
            <caption>{paper.table.title}</caption>
            <thead><tr>{paper.table.columns.map(c => <th key={c}>{c}</th>)}</tr></thead>
            <tbody>{paper.table.rows.map((r, i) => <tr key={i}>{r.map((c, j) => <td key={j}>{c}</td>)}</tr>)}</tbody>
          </table></div></div>
        )}
        <p className="muted small">Ít nhất {paper.minWords} từ, khoảng {paper.minutes} phút.</p>
        <textarea className="input writing-box" rows={14} maxLength={5000} value={text} onChange={e => change(e.target.value)} disabled={busy} lang="en" spellCheck={false}
          placeholder="Viết bằng tiếng Anh ở đây…" aria-label={`Bài viết Task ${paper.task}`} />
        <div className="actions">
          <button className="btn" disabled={!enabled || busy || words < LEAST} onClick={check}>{busy ? 'Đang chấm…' : result ? 'Chấm lại bản đã sửa' : 'Chấm bài'}</button>
          <small className="muted">{words}/{paper.minWords} từ</small>
        </div>
        {!enabled && <p className="callout">Trợ lý AI chưa được bật nên chưa chấm được.</p>}
        {error && <p className="callout bad" role="alert">{error}</p>}
      </section>
      {result && (
        <section className="card report fade" aria-label="Nhận xét bài viết">
          {bands.length > 1 && (
            <p className="callout"><b>Qua các lần viết lại: {bands.map(bandText).join(' → ')}.</b> {result.band > bands[bands.length - 2] ? 'Bản này tốt hơn bản trước.' : 'Thử sửa từng lỗi bên dưới rồi chấm lại.'}</p>
          )}
          <Feedback r={result} improvedLabel="Bản viết lại cao hơn một band" />
          <p className="muted small">AI chấm theo tiêu chí công khai của IELTS, chỉ để tham khảo; giám khảo thật có thể cho khác.</p>
        </section>
      )}
      {paper.sample && (
        <details className="card better-answer">
          <summary>Bài mẫu (hãy tự viết trước rồi mới xem)</summary>
          <p className="writing-text" lang="en">{paper.sample}</p>
        </details>
      )}
    </>
  )
}
