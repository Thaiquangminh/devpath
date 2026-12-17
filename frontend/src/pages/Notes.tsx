import { useState } from 'react'
import { Link } from 'react-router-dom'
import { api, urls, type NoteItem } from '../api'
import { fold, Highlight } from '../search'
import { ago, Failed, Icon, Loading, Page, saveFile, useLoad, useTitle } from '../ui'

const filters = [['all', 'Tất cả'], ['star', 'Đã đánh dấu'], ['note', 'Có ghi chú']] as const

export default function Notes() {
  useTitle('Ghi chú')
  const { data, error, reload } = useLoad(api.notes, [], urls.notes)
  const [filter, setFilter] = useState<'all' | 'star' | 'note'>('all')
  const [q, setQ] = useState('')
  const [problem, setProblem] = useState('')
  if (error) return <Failed error={error} />
  if (!data) return <Loading />

  const query = fold(q.trim())
  const list = data.filter(n =>
    (filter === 'all' || (filter === 'star' ? n.bookmarked : n.note.trim() !== '')) &&
    (!query || fold(`${n.title} ${n.note} ${n.topicTitle}`).includes(query)))

  async function unstar(n: NoteItem) {
    try { await api.saveProgress(n.topicId, n.day, { bookmarked: false }); setProblem(''); reload() }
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
              {name} <small>{id === 'all' ? data.length : data.filter(n => id === 'star' ? n.bookmarked : n.note.trim()).length}</small>
            </button>
          ))}
        </div>
        <input className="input grow" type="search" value={q} onChange={e => setQ(e.target.value)} placeholder="Lọc theo chữ…" aria-label="Lọc ghi chú" />
        <button className="btn ghost" disabled={!data.some(n => n.note.trim())} onClick={exportMarkdown}>Xuất .md</button>
      </div>
      {problem && <p className="callout bad" role="alert">{problem}</p>}

      {list.length === 0 && (
        <div className="card empty"><p className="muted">{data.length ? 'Không có mục nào khớp.' : 'Chưa có ghi chú hay bài nào được đánh dấu.'}</p></div>
      )}
      {list.map(n => (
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
