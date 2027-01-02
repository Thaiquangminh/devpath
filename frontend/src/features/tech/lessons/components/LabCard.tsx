import { lazy, Suspense, useState } from 'react'
import { type Lab } from '@/api/lessons'
import { Sql } from '@/components/markdown'
import { saveFile } from '@/utils/file'

/** Tải khi cần: phần lớn bài không dùng SQL. */
export const SqlBox = lazy(() => import('@/features/tech/sql-lab/SqlBox'))

export function LabCard({ lab, topic, day }: { lab: Lab; topic: string; day: number }) {
  const [run, setRun] = useState(false)
  const [view, setView] = useState<'' | 'task' | 'answer'>('')
  const [copied, setCopied] = useState(false)
  const code = view === 'answer' ? lab.answer : lab.task
  const download = () => saveFile(`ngay-${day}-${lab.id}-${view === 'answer' ? 'dap-an' : 'de'}.sql`, code)
  return (
    <article className="lab">
      <h2>{lab.title}</h2>
      <div className="actions">
        <button className="btn ghost" aria-pressed={view === 'task'} onClick={() => { setView(view === 'task' ? '' : 'task'); setCopied(false) }}>Đề bài</button>
        <button className="btn ghost" aria-pressed={view === 'answer'} onClick={() => { setView(view === 'answer' ? '' : 'answer'); setCopied(false) }}>Đáp án</button>
        <button className="btn ghost" aria-pressed={run} onClick={() => setRun(!run)}>{run ? 'Đóng khung SQL' : 'Làm tại đây'}</button>
        {view && <><button className="btn ghost" onClick={() => navigator.clipboard.writeText(code).then(() => setCopied(true))}>{copied ? 'Đã chép ✓' : 'Chép'}</button><button className="btn ghost" onClick={download}>Tải .sql</button></>}
      </div>
      {run && <Suspense fallback={<p className="muted">Đang mở…</p>}><SqlBox storage={`sql:${topic}:${day}:${lab.id}`} start={lab.task} /></Suspense>}
      {view && <Sql code={code} />}
    </article>
  )
}
