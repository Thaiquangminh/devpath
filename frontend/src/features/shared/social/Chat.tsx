import { useEffect, useLayoutEffect, useRef, useState } from 'react'
import { Link, NavLink, useParams } from 'react-router-dom'
import { BlockButton, FollowButton, PersonFace } from './People'
import { markRead, mergeMessages, startsDay } from './messages'
import { type ChatMessage, chatsApi, chatsUrl, peopleApi, type Person } from '@/api/social'
import { Empty } from '@/components/ui'
import { useLoad } from '@/hooks/useLoad'
import { useTitle } from '@/hooks/useTitle'
import { onLive } from '@/lib/live'
import { readOwn, removeOwn, writeOwn } from '@/lib/own'
import { useSession } from '@/lib/session'
import { ago } from '@/utils/date'

const PAGE = 50   // bằng ChatService.PageSize ở server
const TYPING_EVERY = 3000, TYPING_SHOWN = 5000

/** Danh sách trò chuyện và khung tin. Điện thoại hiện từng phần, máy tính hiện cả hai. */
export default function Chat() {
  const peer = Number(useParams().peer) || undefined
  return (
    <main className={`page wide messenger ${peer ? 'open' : ''}`}>
      <Chats />
      {peer ? <Thread key={peer} peer={peer} /> : <section className="thread none"><Empty mood="talk" title="Chọn một cuộc trò chuyện"><p>Hoặc tìm bạn học mới ở <Link to="/people">Cộng đồng</Link>.</p></Empty></section>}
    </main>
  )
}

function Chats() {
  const { user } = useSession()
  const { data, error, reload } = useLoad(chatsApi.list, [], chatsUrl)
  useEffect(() => onLive(e => { if (e.type !== 'typing' && e.type !== 'follow') reload() }), [reload])
  return (
    <section className="chat-list card" aria-label="Các cuộc trò chuyện">
      <div className="chat-list-head"><h1>Tin nhắn</h1><Link className="link small-link" to="/people">Tìm bạn</Link></div>
      {error && <p className="callout bad" role="alert">{error.message} <button className="link small-link" onClick={reload}>Thử lại</button></p>}
      {!data && !error && <><div className="skeleton" /><div className="skeleton" /></>}
      {data?.length === 0 && <p className="muted">Chưa có tin nhắn nào. Vào <Link to="/people">Cộng đồng</Link> để tìm bạn học.</p>}
      <ul>{data?.map(c => (
        <li key={c.peerId}><NavLink to={`/chat/${c.peerId}`} className={c.unread ? 'unread' : ''}>
          <PersonFace person={{ id: c.peerId, displayName: c.peerName, avatar: c.peerAvatar, online: c.online }} />
          <span className="grow"><b>{c.peerName}</b><small>{c.last.from === user.id && 'Bạn: '}{c.last.body}</small></span>
          <span className="chat-side"><small className="muted">{ago(c.last.createdAt)}</small>{c.unread > 0 && <i className="count-badge" aria-label={`${c.unread} tin chưa đọc`}>{c.unread > 99 ? '99+' : c.unread}</i>}</span>
        </NavLink></li>
      ))}</ul>
    </section>
  )
}

function Thread({ peer }: { peer: number }) {
  const { user } = useSession()
  const [person, setPerson] = useState<Person>()
  const [list, setList] = useState<ChatMessage[]>()
  const [older, setOlder] = useState(false)
  const [problem, setProblem] = useState('')
  const [typing, setTyping] = useState(false)
  const [visible, setVisible] = useState(document.visibilityState === 'visible')
  useTitle(person?.displayName ?? 'Tin nhắn')
  const latest = useRef(list); latest.current = list

  const add = (more: ChatMessage[]) => setList(l => mergeMessages(l ?? [], more))

  useEffect(() => {
    let live = true
    /** Tải trang mới nhất. Vừa nối lại sau khi mất mạng thì tải bù cho liền với phần đang có. */
    async function load() {
      const known = latest.current?.at(-1)?.id
      try {
        const [who, page] = await Promise.all([peopleApi.get(peer), chatsApi.messages(peer)])
        if (!live) return
        let gap: ChatMessage[] = []
        if (known !== undefined && page.length === PAGE && page[0].id > known)
          for (let at = known; ;) {
            const next = await chatsApi.messages(peer, { after: at })
            if (!live) return
            gap = gap.concat(next)
            if (next.length < PAGE) break
            at = next[next.length - 1].id
          }
        setPerson(who); setProblem('')
        if (known === undefined) setOlder(page.length === PAGE)
        add([...gap, ...page])
      } catch (e) { if (live) setProblem((e as Error).message) }
    }
    let quiet: ReturnType<typeof setTimeout> | undefined
    const off = onLive(e => {
      if (e.type === 'open') load()
      else if (e.type === 'message') {
        const m = e.data.message
        if (m.from !== peer && m.to !== peer) return
        // Chưa tải xong lần đầu thì để load() lo, kẻo danh sách tạm chỉ có một tin
        if (latest.current) add([m]); else load()
        if (m.from === peer) { clearTimeout(quiet); setTyping(false) }
      }
      else if (e.type === 'read' && e.data.by === peer) setList(l => l && markRead(l, user.id, e.data.upTo, new Date().toISOString()))
      else if (e.type === 'typing' && e.data.id === peer) { setTyping(true); clearTimeout(quiet); quiet = setTimeout(() => setTyping(false), TYPING_SHOWN) }
      else if (e.type === 'presence' && e.data.id === peer) setPerson(p => p && { ...p, online: e.data.online })
    })
    const look = () => setVisible(document.visibilityState === 'visible')
    document.addEventListener('visibilitychange', look)
    load()
    return () => { live = false; off(); clearTimeout(quiet); document.removeEventListener('visibilitychange', look) }
  }, [peer, user.id])

  // Tin hiện trên màn hình thì báo đã đọc
  const unread = list?.filter(m => m.from === peer && !m.readAt).at(-1)?.id
  useEffect(() => {
    if (!unread || !visible) return
    chatsApi.read(peer, unread).then(() => setList(l => l && markRead(l, peer, unread, new Date().toISOString())), () => {})
  }, [peer, unread, visible])

  // Giữ khung ở cuối khi có tin mới, trừ khi đang cuộn lên đọc tin cũ
  const box = useRef<HTMLDivElement>(null)
  const atEnd = useRef(true)
  const keep = useRef<number | undefined>(undefined)   // chiều cao trước khi chèn tin cũ lên đầu
  useLayoutEffect(() => {
    const el = box.current
    if (!el) return
    if (keep.current !== undefined) { el.scrollTop += el.scrollHeight - keep.current; keep.current = undefined }
    else if (atEnd.current) el.scrollTop = el.scrollHeight
  }, [list, typing])

  const [loadingOlder, setLoadingOlder] = useState(false)
  async function loadOlder() {
    setLoadingOlder(true)
    try {
      const page = await chatsApi.messages(peer, { before: list![0].id })
      keep.current = box.current?.scrollHeight
      setOlder(page.length === PAGE)
      add(page)
    } catch (e) { setProblem((e as Error).message) }
    finally { setLoadingOlder(false) }
  }

  if (!person || !list) return (
    <section className="thread card">{problem
      ? <Empty mood="sad" title="Chưa mở được"><p>{problem}</p><Link className="btn" to="/chat">Quay lại</Link></Empty>
      : <><div className="skeleton h1" /><div className="skeleton" /><div className="skeleton short" /></>}</section>
  )
  const lastMine = list.filter(m => m.from === user.id).at(-1)
  return (
    <section className="thread card" aria-label={`Trò chuyện với ${person.displayName}`}>
      <header className="thread-head">
        <Link className="icon-btn thread-back" to="/chat" aria-label="Về danh sách">←</Link>
        <PersonFace person={person} size={40} />
        <span className="grow"><b>{person.displayName}</b><small className="muted">{person.blocked ? 'Đã chặn' : person.online ? 'Đang có mặt' : person.bio || 'Không trực tuyến'}</small></span>
        {!person.blocked && person.canMessage && <FollowButton person={person} onChange={setPerson} />}
        <BlockButton person={person} onChange={setPerson} />
      </header>
      <div className="thread-body" ref={box} onScroll={e => { const el = e.currentTarget; atEnd.current = el.scrollHeight - el.scrollTop - el.clientHeight < 80 }}>
        {older && <button className="chip thread-older" disabled={loadingOlder} onClick={loadOlder}>{loadingOlder ? 'Đang tải…' : 'Xem tin cũ hơn'}</button>}
        {list.length === 0 && <p className="muted thread-empty">Chưa có tin nào. Gửi lời chào trước nhé!</p>}
        <div className="thread-log" role="log" aria-label="Tin nhắn">
          {list.map((m, i) => (
            <div key={m.id} className={`msg ${m.from === user.id ? 'mine' : ''}`}>
              {startsDay(m, list[i - 1]) && <small className="msg-day">{new Date(m.createdAt).toLocaleDateString('vi-VN', { weekday: 'long', day: 'numeric', month: 'numeric', year: 'numeric' })}</small>}
              <p>{m.body}</p>
              <small className="muted">{new Date(m.createdAt).toLocaleTimeString('vi-VN', { hour: '2-digit', minute: '2-digit' })}{m === lastMine && (m.readAt ? ' · Đã xem' : ' · Đã gửi')}</small>
            </div>
          ))}
        </div>
        {typing && <p className="muted small thread-typing" role="status">{person.displayName} đang gõ…</p>}
      </div>
      {problem && <p className="callout bad" role="alert">{problem}</p>}
      {person.canMessage
        ? <Composer peer={peer} name={person.displayName} onSent={m => { atEnd.current = true; add([m]) }} />
        : <p className="callout thread-closed">{person.blocked ? 'Bạn đang chặn người này. Bỏ chặn để nhắn tiếp.' : 'Không nhắn được cho người này.'}</p>}
    </section>
  )
}

function Composer({ peer, name, onSent }: { peer: number; name: string; onSent: (m: ChatMessage) => void }) {
  const draft = `chat:${peer}`
  const [text, setText] = useState(() => readOwn<string>(draft) ?? '')
  const [busy, setBusy] = useState(false)
  const [problem, setProblem] = useState('')
  const told = useRef(0)
  const input = useRef<HTMLTextAreaElement>(null)
  useLayoutEffect(() => {   // ô nhập cao dần theo số dòng
    const el = input.current!
    el.style.height = 'auto'
    el.style.height = `${Math.min(el.scrollHeight + 4, 140)}px`
  }, [text])

  function change(value: string) {
    setText(value)
    if (value) writeOwn(draft, value); else removeOwn(draft)
    if (value.trim() && Date.now() - told.current > TYPING_EVERY) { told.current = Date.now(); chatsApi.typing(peer).catch(() => {}) }
  }
  async function submit() {
    const body = text.trim()
    if (!body || busy) return
    setBusy(true); setProblem('')
    try {
      const sent = await chatsApi.send(peer, body)
      onSent(sent)
      // Trong lúc chờ đã gõ tiếp thì giữ phần mới gõ
      setText(now => { if (now !== text) return now; removeOwn(draft); return '' })
      told.current = 0
    } catch (e) { setProblem(`Chưa gửi được: ${(e as Error).message}`) }
    finally { setBusy(false); input.current?.focus() }
  }
  return (
    <>
      {problem && <p className="callout bad" role="alert">{problem}</p>}
      <form className="composer" onSubmit={e => { e.preventDefault(); submit() }}>
        <textarea ref={input} rows={1} value={text} maxLength={2000} onChange={e => change(e.target.value)} placeholder="Nhập tin nhắn…" aria-label={`Tin nhắn cho ${name}`}
          onKeyDown={e => {
            // Bộ gõ tiếng Việt đang ghép chữ, hoặc bàn phím điện thoại: Enter không phải là gửi
            if (e.key !== 'Enter' || e.shiftKey || e.nativeEvent.isComposing || matchMedia('(pointer: coarse)').matches) return
            e.preventDefault(); submit()
          }} />
        <button className="btn" disabled={busy || !text.trim()}>{busy ? 'Đang gửi…' : 'Gửi'}</button>
      </form>
    </>
  )
}
