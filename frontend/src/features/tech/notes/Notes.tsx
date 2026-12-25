import { useState } from 'react'
import { Link } from 'react-router-dom'
import { type HighlightItem, highlightsApi } from '@/api/highlights'
import { lessonsApi } from '@/api/lessons'
import { type NoteItem, notesApi } from '@/api/notes'
import { urls } from '@/api/urls'
import { Highlight } from '@/components/Highlight'
import { Empty, Failed, Icon, Loading, Page } from '@/components/ui'
import { useLoad } from '@/hooks/useLoad'
import { useTitle } from '@/hooks/useTitle'
import { ago } from '@/utils/date'
import { saveFile } from '@/utils/file'
import { fold } from '@/utils/text'

const filters = [['all', 'Tất cả'], ['star', 'Đã đánh dấu'], ['note', 'Có ghi chú'], ['hl', 'Đoạn đã tô']] as const

export default function Notes() {
  useTitle('Ghi chú')
  const { data, error, reload } = useLoad(notesApi.list, [], urls.notes)
  const [filter, setFilter] = useState<'all' | 'star' | 'note' | 'hl'>('all')
  const [q, setQ] = useState('')
  const [problem, setProblem] = useState('')
  const { data: marks, reload: reloadMarks } = useLoad(highlightsApi.all, [])
  if (error) return <Failed error={error} />
  if (!data) return <Loading />

  const query = fold(q.trim())
  const list = data.filter(n =>
    (filter === 'all' || (filter === 'star' ? n.bookmarked : filter === 'note' ? n.note.trim() !== '' : false)) &&
    (!query || fold(`${n.title} ${n.note} ${n.topicTitle}`).includes(query)))

  async function unstar(n: NoteItem) {
    try { await lessonsApi.saveProgress(n.topicId, n.day, { bookmarked: false }); setProblem(''); reload() }
    catch (e) { setProblem((e as Error).message) }
  }

  function exportMarkdown() {
    const byTopic = new Map<string, NoteItem[]>()
    for (const n of data!.filter(n => n.note.trim())) byTopic.set(n.topicTitle, [...(byTopic.get(n.topicTitle) ?? []), n])
    const text = [...byTopic].map(([topic, notes]) =>
      `# ${topic}\n\n` + notes.sort((a, b) => a.day - b.day).map(n => `## Ngày ${n.day}. ${n.title}\n\n${n.note.trim()}\n`).join('\n')).join('\n')
    saveFile(`devpath-ghi-chu-${new Date().toISOString().slice(0, 10)}.md`, text, 'text/markdown')
  }

  return (
    <Page>
      <h1>Ghi chú và đánh dấu</h1>
      <p className="muted">Ghi chú viết ở cột bên phải mỗi bài học. Bấm ngôi sao trong bài để đánh dấu bài cần xem lại.</p>

      <div className="toolbar">
        <div className="seg" role="tablist">
          {filters.map(([id, name]) => (
            <button key={id} role="tab" aria-selected={filter === id} onClick={() => setFilter(id)}>
              {name} <small>{id === 'all' ? data.length : id === 'hl' ? marks?.length ?? 0 : data.filter(n => id === 'star' ? n.bookmarked : n.note.trim()).length}</small>
            </button>
          ))}
        </div>
        <input className="input grow" type="search" value={q} onChange={e => setQ(e.target.value)} placeholder="Lọc theo chữ…" aria-label="Lọc ghi chú" />
        <button className="btn ghost" disabled={!data.some(n => n.note.trim())} onClick={exportMarkdown}>Xuất .md</button>
      </div>
      {problem && <p className="callout bad" role="alert">{problem}</p>}

      {filter === 'hl' && <Marks items={marks ?? []} query={query} onRemoved={reloadMarks} onError={setProblem} />}
      {filter !== 'hl' && list.length === 0 && (
        <Empty title={data.length ? 'Không có mục nào khớp' : 'Chưa có ghi chú'}><p className="muted">{data.length ? 'Thử từ khóa khác.' : 'Viết ghi chú hoặc bấm ☆ trong bài học để lưu bài cần xem lại.'}</p></Empty>
      )}
      {filter !== 'hl' && list.map(n => (
        <article key={`${n.topicId}/${n.day}`} className="card note-card">
          <div className="row">
            <div className="grow">
              <small className="muted">{n.topicTitle} · Tuần {n.week} · sửa {ago(n.updatedAt)}</small>
              <h3><Link to={`/t/${n.topicId}/day/${n.day}`}><Highlight text={`Ngày ${n.day}. ${n.title}`} query={q} /></Link></h3>
            </div>
            {n.bookmarked && <button className="star on" onClick={() => unstar(n)} title="Bỏ đánh dấu" aria-label="Bỏ đánh dấu"><Icon name="star" /></button>}
          </div>
          {n.note.trim() && <p className="note-text"><Highlight text={n.note} query={q} /></p>}
        </article>
      ))}
    </Page>
  )
}

function Marks({ items, query, onRemoved, onError }: { items: HighlightItem[]; query: string; onRemoved: () => void; onError: (m: string) => void }) {
  const list = items.filter(h => !query || fold(`${h.quote} ${h.dayTitle} ${h.topicTitle}`).includes(query))
  if (!list.length) return <div className="card empty"><p className="muted">{items.length ? 'Không có đoạn nào khớp.' : 'Chưa tô đoạn nào. Trong bài học, bôi đen một đoạn chữ rồi chọn màu để tô.'}</p></div>
  return <>{list.map(h => (
    <article key={h.id} className="card note-card">
      <div className="row">
        <div className="grow">
          <small className="muted">{h.topicTitle} · Tuần {h.week} · <Link to={`/t/${h.topicId}/day/${h.day}`}>Ngày {h.day}. {h.dayTitle}</Link></small>
          <blockquote className={`hl-quote hl-${h.color}`}>{h.quote}</blockquote>
        </div>
        <button className="icon-btn" title="Bỏ tô" aria-label="Bỏ tô đoạn này" onClick={() => highlightsApi.remove(h.id).then(onRemoved, e => onError((e as Error).message))}>✕</button>
      </div>
    </article>
  ))}</>
}
