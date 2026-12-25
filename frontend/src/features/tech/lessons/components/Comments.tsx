import { useState } from 'react'
import { commentsApi } from '@/api/comments'
import { Avatar } from '@/components/ui'
import { useLoad } from '@/hooks/useLoad'
import { ago } from '@/utils/date'

/** Thảo luận dưới mỗi bài: mọi người dùng đã mở được bài đều đọc và viết được. */
export function Comments({ topic, day }: { topic: string; day: number }) {
  const { data, error, reload } = useLoad(() => commentsApi.list(topic, day), [topic, day])
  const [text, setText] = useState('')
  const [busy, setBusy] = useState(false)
  const [problem, setProblem] = useState('')

  async function post(e: React.FormEvent) {
    e.preventDefault()
    if (!text.trim() || busy) return
    setBusy(true); setProblem('')
    try { await commentsApi.add(topic, day, text); setText(''); reload() }
    catch (err) { setProblem((err as Error).message) }
    finally { setBusy(false) }
  }
  async function remove(id: number) {
    if (!confirm('Xóa bình luận này?')) return
    try { await commentsApi.remove(id); reload() } catch (err) { setProblem((err as Error).message) }
  }

  return (
    <section className="comments card" aria-label="Thảo luận">
      <h3>Thảo luận {data && data.length > 0 && <small className="muted">{data.length}</small>}</h3>
      {error && <p className="callout bad">{error.message}</p>}
      {data?.length === 0 && <p className="muted small">Chưa có ai bình luận. Đặt câu hỏi hoặc chia sẻ mẹo của bạn về bài này.</p>}
      <ul className="comment-list">
        {data?.map(c => (
          <li key={c.id} className={c.mine ? 'mine' : ''}>
            <Avatar id={c.authorId} name={c.author} version={c.authorAvatar} size={36} />
            <div className="grow">
              <p className="comment-meta"><b>{c.author}</b>{c.mine && <small className="tag">Bạn</small>}<small className="muted">{ago(c.createdAt)}</small>
                {c.canDelete && <button className="link small-link" onClick={() => remove(c.id)}>Xóa</button>}</p>
              <p className="comment-body">{c.body}</p>
            </div>
          </li>
        ))}
      </ul>
      <form onSubmit={post} className="comment-form">
        <textarea value={text} maxLength={2000} onChange={e => setText(e.target.value)} placeholder="Viết bình luận…" aria-label="Bình luận"
          onKeyDown={e => { if (e.key === 'Enter' && (e.metaKey || e.ctrlKey)) post(e) }} />
        <div className="actions">
          <button className="btn" disabled={busy || !text.trim()}>{busy ? 'Đang gửi…' : 'Gửi'}</button>
          <small className="muted">Ctrl + Enter để gửi</small>
          {problem && <span className="bad-text small">{problem}</span>}
        </div>
      </form>
    </section>
  )
}
