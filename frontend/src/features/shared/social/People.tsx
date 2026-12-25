import { useEffect, useState } from 'react'
import { Link } from 'react-router-dom'
import { peopleApi, type PeopleTab, type Person } from '@/api/social'
import { toast } from '@/components/effects'
import { Avatar, Empty, Page } from '@/components/ui'
import { useLoad } from '@/hooks/useLoad'
import { useTitle } from '@/hooks/useTitle'
import { onLive } from '@/lib/live'

const tabs: [PeopleTab, string][] = [['discover', 'Khám phá'], ['following', 'Đang theo dõi'], ['followers', 'Người theo dõi'], ['blocked', 'Đã chặn']]

const nothing: Record<PeopleTab, [string, string]> = {
  discover: ['Chưa có ai để gợi ý', 'Bạn đã theo dõi hết mọi người ở đây rồi.'],
  following: ['Chưa theo dõi ai', 'Tìm bạn học ở mục Khám phá.'],
  followers: ['Chưa có ai theo dõi bạn', 'Hãy bắt chuyện trước, họ sẽ theo dõi lại.'],
  blocked: ['Không chặn ai', 'Người bị chặn không nhắn tin và không theo dõi bạn được.'],
}

export default function People() {
  useTitle('Cộng đồng')
  const [tab, setTab] = useState<PeopleTab>('discover')
  const [text, setText] = useState('')
  const [q, setQ] = useState('')
  useEffect(() => { const t = setTimeout(() => setQ(text.trim()), 300); return () => clearTimeout(t) }, [text])
  const query = tab === 'discover' ? q : ''
  const { data, error, reload } = useLoad(() => peopleApi.list(tab, query), [tab, query])
  // Vừa bấm theo dõi thì sửa ngay dòng đó, không tải lại để danh sách khỏi nhảy
  const [changed, setChanged] = useState<Record<number, Person>>({})
  useEffect(() => setChanged({}), [data])
  useEffect(() => onLive(e => {
    if (e.type === 'follow' || e.type === 'open') reload()
    if (e.type === 'presence') setChanged(c => {
      const p = c[e.data.id] ?? data?.find(x => x.id === e.data.id)
      return p ? { ...c, [p.id]: { ...p, online: e.data.online } } : c
    })
  }), [reload, data])

  return (
    <Page>
      <h1>Cộng đồng</h1>
      <p className="muted">Theo dõi bạn học để biết khi họ có mặt, và nhắn tin riêng với nhau.</p>
      <div className="seg" role="tablist">{tabs.map(([id, name]) => <button key={id} role="tab" aria-selected={tab === id} onClick={() => setTab(id)}>{name}</button>)}</div>
      {tab === 'discover' && <input className="input people-search" type="search" value={text} maxLength={50} onChange={e => setText(e.target.value)} placeholder="Tìm theo tên, hoặc gõ đúng tên đăng nhập…" aria-label="Tìm người" />}
      {error && <p className="callout bad" role="alert">{error.message} <button className="link small-link" onClick={reload}>Thử lại</button></p>}
      {!data && !error && <><div className="skeleton" /><div className="skeleton" /></>}
      {data?.length === 0 && (query
        ? <Empty title="Không tìm thấy ai"><p>Thử tên khác. Người đã chặn bạn hoặc bạn đã chặn thì không hiện ở đây.</p></Empty>
        : <Empty title={nothing[tab][0]}><p>{nothing[tab][1]}</p></Empty>)}
      {!!data?.length && <ul className="people">{data.map(p => <Row key={p.id} person={changed[p.id] ?? p} onChange={n => setChanged(c => ({ ...c, [n.id]: n }))} />)}</ul>}
    </Page>
  )
}

function Row({ person: p, onChange }: { person: Person; onChange: (p: Person) => void }) {
  return (
    <li className="card person">
      <PersonFace person={p} />
      <span className="grow">
        <b>{p.displayName}{p.followsMe && <small className="tag">Theo dõi bạn</small>}</b>
        <small className="muted">{p.bio || (p.followers ? `${p.followers} người theo dõi` : 'Chưa có người theo dõi')}</small>
      </span>
      <span className="person-actions">
        {p.blocked ? <BlockButton person={p} onChange={onChange} /> : <FollowButton person={p} onChange={onChange} />}
        {p.canMessage && <Link className="btn ghost" to={`/chat/${p.id}`} aria-label={`Nhắn tin cho ${p.displayName}`}>Nhắn tin</Link>}
      </span>
    </li>
  )
}

/** Ảnh đại diện kèm chấm xanh khi đang có mặt. */
export function PersonFace({ person: p, size = 44 }: { person: Pick<Person, 'id' | 'displayName' | 'avatar' | 'online'>; size?: number }) {
  return <span className="face"><Avatar id={p.id} name={p.displayName} version={p.avatar} size={size} />{p.online && <i className="online-dot" role="img" aria-label="Đang có mặt" title="Đang có mặt" />}</span>
}

function useChange(onChange: (p: Person) => void) {
  const [busy, setBusy] = useState(false)
  return [busy, async (run: () => Promise<Person>) => {
    setBusy(true)
    try { onChange(await run()) }
    catch (e) { toast('Chưa làm được', (e as Error).message, '⚠️') }
    finally { setBusy(false) }
  }] as const
}

export function FollowButton({ person: p, onChange }: { person: Person; onChange: (p: Person) => void }) {
  const [busy, change] = useChange(onChange)
  return (
    <button className={p.following ? 'btn ghost' : 'btn'} disabled={busy} aria-pressed={p.following} onClick={() => change(() => peopleApi.follow(p.id, !p.following))}>
      {p.following ? 'Đang theo dõi' : p.followsMe ? 'Theo dõi lại' : 'Theo dõi'}
    </button>
  )
}

export function BlockButton({ person: p, onChange }: { person: Person; onChange: (p: Person) => void }) {
  const [busy, change] = useChange(onChange)
  return (
    <button className="btn ghost" disabled={busy} onClick={() => {
      if (!p.blocked && !confirm(`Chặn ${p.displayName}?\nHai bên sẽ thôi theo dõi nhau, không nhắn tin được và không thấy nhau có mặt.`)) return
      change(() => peopleApi.block(p.id, !p.blocked))
    }}>{p.blocked ? 'Bỏ chặn' : 'Chặn'}</button>
  )
}
