import { useEffect, useRef } from 'react'
import { NavLink } from 'react-router-dom'
import { Icon, useLoad } from '../../components/ui'
import { FocusTimer } from '../../features/tech/timer'
import { api, urls } from '../../lib/api'
import { useSession } from '../auth'
import { useSubject } from '../subjects'
import { ModeMenu } from './ModeMenu'

/** Thanh bên trên màn hình rộng: chọn môn, menu của môn, chủ đề đang học, tài khoản. */
export function Sidebar({ onSearch, onHelp, themeButton }: { onSearch: () => void; onHelp: () => void; themeButton: React.ReactNode }) {
  const { user, logout } = useSession()
  const subject = useSubject()
  const tech = subject.id === 'tech'
  const initials = user.displayName.split(' ').map(w => w[0]).slice(-2).join('').toUpperCase()
  return (
    <aside className="sidebar" aria-label="Thanh bên">
      <div className="side-top"><ModeMenu />{themeButton}</div>
      {tech && <button className="search-btn wide" onClick={onSearch}><Icon name="search" /><span>Tìm bài…</span><kbd>Ctrl K</kbd></button>}
      <nav className="side-nav" aria-label="Menu chính">
        {subject.menu.map(([to, name, icon]) => <NavLink key={to} to={to} end={to === subject.home}><Icon name={icon} />{name}</NavLink>)}
      </nav>
      {tech && <Topics />}
      {tech && <FocusTimer />}
      <div className="side-user">
        <span className="avatar round" aria-hidden>{initials}</span>
        <span className="grow"><b>{user.displayName}</b><small>@{user.username}{user.isAdmin && ' · Quản trị'}</small></span>
        <button className="icon-btn" onClick={onHelp} title="Phím tắt (?)" aria-label="Phím tắt">?</button>
        <button className="icon-btn" onClick={logout} title="Đăng xuất" aria-label="Đăng xuất"><Icon name="logout" /></button>
      </div>
    </aside>
  )
}

/** Các chủ đề đang mở, kèm vòng tiến độ. Tải lại khi tick xong bài ở trang khác. */
function Topics() {
  const { data: topics, reload } = useLoad(api.topics, [], urls.topics)
  useEffect(() => {
    addEventListener('devpath:changed', reload)
    return () => removeEventListener('devpath:changed', reload)
  }, [reload])
  const last = useRef(topics)   // giữ danh sách cũ trong lúc tải lại để khỏi nháy
  if (topics) last.current = topics
  const ready = last.current?.filter(t => t.status === 'ready') ?? []
  if (!ready.length) return null
  return (
    <div className="side-section">
      <small className="side-label">Chủ đề</small>
      {ready.map(t => {
        const pct = t.total ? Math.round(t.done * 100 / t.total) : 0
        return (
          <NavLink key={t.id} to={`/t/${t.id}`} className="side-topic" title={t.title}>
            <span className="mini-ring" style={{ '--p': pct } as React.CSSProperties} aria-hidden />
            <span className="grow">{t.title}</span>
            <small>{pct}%</small>
          </NavLink>
        )
      })}
    </div>
  )
}
