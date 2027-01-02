import { useEffect, useState } from 'react'
import { Link, useLocation } from 'react-router-dom'
import type { topicsApi } from '@/api/topics'
import { Bar } from '@/components/ui'
import { fold } from '@/utils/text'

type Topic = Awaited<ReturnType<typeof topicsApi.list>>[number]

/** Chủ đề đang học lên trước, sắp mở xuống cuối; nhiều chủ đề thì có ô lọc. */
export function TopicList({ topics }: { topics: Topic[] }) {
  const [query, setQuery] = useState('')
  const { hash } = useLocation()
  useEffect(() => {
    if (hash === '#chu-de') document.getElementById('chu-de')?.scrollIntoView()
  }, [hash])

  const q = fold(query.trim())
  const found = topics.filter(t => fold(`${t.title} ${t.description}`).includes(q))
  const rank = (t: Topic) => t.status !== 'ready' ? 2 : t.done > 0 ? 0 : 1
  const sorted = [...found].sort((a, b) => rank(a) - rank(b))
  const started = sorted.filter(t => rank(t) === 0)
  const rest = sorted.slice(started.length)

  return (
    <div id="chu-de">
      {topics.length > 8 && <input type="search" className="topic-search" value={query} onChange={e => setQuery(e.target.value)} placeholder="Lọc chủ đề, ví dụ: aws, bảo mật…" aria-label="Lọc chủ đề" />}
      {started.length > 0 && <><h2 className="label">Đang học</h2><Cards topics={started} /></>}
      {rest.length > 0 && <><h2 className="label">{started.length ? 'Chủ đề khác' : 'Tất cả chủ đề'} ({rest.length})</h2><Cards topics={rest} /></>}
      {q && found.length === 0 && <p className="muted">Không có chủ đề nào khớp “{query.trim()}”.</p>}
    </div>
  )
}

function Cards({ topics }: { topics: Topic[] }) {
  return (
    <ul className="cards">
      {topics.map((t, i) => {
        const ready = t.status === 'ready'
        const inner = (
          <>
            <i className="avatar" aria-hidden>{t.title[0]}</i>
            <span className="grow"><b>{t.title}</b><small>{t.description}</small></span>
            {ready ? <span className="progress"><Bar value={t.total ? t.done / t.total : 0} /><small>{t.done}/{t.total}</small></span> : <small>Sắp mở</small>}
          </>
        )
        return <li key={t.id} className={ready ? '' : 'locked'} style={{ '--i': i } as React.CSSProperties}>{ready ? <Link to={`/t/${t.id}`}>{inner}</Link> : <div>{inner}</div>}</li>
      })}
    </ul>
  )
}
