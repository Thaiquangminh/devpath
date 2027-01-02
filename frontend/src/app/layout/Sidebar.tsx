import { useEffect, useRef } from 'react'
import { Link, NavLink, useLocation } from 'react-router-dom'
import { ModeMenu } from './ModeMenu'
import { topicsApi } from '@/api/topics'
import { urls } from '@/api/urls'
import { useSubject } from '@/app/subjects'
import { Avatar, Icon } from '@/components/ui'
import { FocusTimer } from '@/features/shared/focus-timer'
import { useUnread } from '@/features/shared/social'
import { useLoad } from '@/hooks/useLoad'
import { useSession } from '@/lib/session'

/** Thanh bên trên màn hình rộng: chọn môn, menu của môn, chủ đề đang học, tài khoản. */
export function Sidebar({ onSearch, onHelp, themeButton }: { onSearch: () => void; onHelp: () => void; themeButton: React.ReactNode }) {
  const { user, logout } = useSession()
  const subject = useSubject()
  const unread = useUnread()
  const tech = subject.id === 'tech'
  return (
    <aside className="sidebar" aria-label="Thanh bên">
      <div className="side-top"><ModeMenu />{themeButton}</div>
      {tech && <button className="search-btn wide" onClick={onSearch}><Icon name="search" /><span>Tìm bài…</span><kbd>Ctrl K</kbd></button>}
      <div className="side-scroll">
      <nav className="side-nav" aria-label="Menu chính">
        {subject.menu.map(([to, name, icon]) => <NavLink key={to} to={to} end={to === subject.home}><Icon name={icon} />{name}{to === '/chat' && unread > 0 && <i className="count-badge" aria-label={`${unread} tin chưa đọc`}>{unread > 99 ? '99+' : unread}</i>}</NavLink>)}
      </nav>
      {tech && <Topics />}
      {tech && <FocusTimer />}
      <button className="text-btn side-help" onClick={onHelp}>Phím tắt <kbd>?</kbd></button>
      </div>
      <div className="side-user">
        <NavLink to="/profile" className="side-me" title="Hồ sơ của bạn">
          <Avatar id={user.id} name={user.displayName} version={user.avatar} size={38} />
          <span className="grow"><b>{user.displayName}</b><small>@{user.username}{user.isAdmin && ' · Quản trị'}</small></span>
        </NavLink>
        <button className="icon-btn" onClick={logout} title="Đăng xuất" aria-label="Đăng xuất"><Icon name="logout" /></button>
      </div>
    </aside>
  )
}

/** Vài chủ đề đang học (và chủ đề đang xem), kèm vòng tiến độ; danh sách đầy đủ ở trang chủ. Tải lại khi tick xong bài ở trang khác. */
function Topics() {
  const { data: topics, reload } = useLoad(topicsApi.list, [], urls.topics)
  useEffect(() => {
    addEventListener('devpath:changed', reload)
    return () => removeEventListener('devpath:changed', reload)
  }, [reload])
  const last = useRef(topics)   // giữ danh sách cũ trong lúc tải lại để khỏi nháy
  if (topics) last.current = topics
  const ready = last.current?.filter(t => t.status === 'ready') ?? []
  const { pathname } = useLocation()
  if (!ready.length) return null
  const open = pathname.startsWith('/t/') ? pathname.split('/')[2] : ''
  const started = ready.filter(t => t.done > 0).slice(0, 5)
  const shown = started.length ? started : ready.slice(0, 3)
  const viewing = ready.find(t => t.id === open)
  const list = viewing && !shown.includes(viewing) ? [...shown, viewing] : shown
  return (
    <div className="side-section">
      <small className="side-label">Chủ đề</small>
      {list.map(t => {
        const pct = t.total ? Math.round(t.done * 100 / t.total) : 0
        return (
          <NavLink key={t.id} to={`/t/${t.id}`} className="side-topic" title={t.title}>
            <span className="mini-ring" style={{ '--p': pct } as React.CSSProperties} aria-hidden />
            <span className="grow">{t.title}</span>
            <small>{pct}%</small>
          </NavLink>
        )
      })}
      {ready.length > list.length && <Link className="side-topic side-all" to="/#chu-de">Tất cả {ready.length} chủ đề →</Link>}
    </div>
  )
}
