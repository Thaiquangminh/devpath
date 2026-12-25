import { useEffect } from 'react'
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

/** Tấm "Thêm" trên điện thoại: đổi môn, các trang còn lại, chủ đề đang học, tài khoản. */
export function MoreSheet({ open, onClose, onHelp, onSearch, themeButton }: { open: boolean; onClose: () => void; onHelp: () => void; onSearch: () => void; themeButton: React.ReactNode }) {
  const { user, logout } = useSession()
  const subject = useSubject()
  const unread = useUnread()
  const tech = subject.id === 'tech'
  const { data: topics } = useLoad(topicsApi.list, [], urls.topics)
  const { pathname } = useLocation()
  useEffect(onClose, [pathname]) // eslint-disable-line
  if (!open) return null
  return (
    <div className="more-wrap" onClick={e => { if (e.target === e.currentTarget) onClose() }}>
      <div className="sheet more" role="dialog" aria-label="Menu">
        <div className="sheet-head"><ModeMenu /><span className="grow" />{themeButton}<button className="icon-btn" onClick={onClose} aria-label="Đóng">✕</button></div>
        <nav className="more-links">
          {subject.more.map(([to, name, icon]) => <NavLink key={to} to={to}><Icon name={icon} />{name}{to === '/chat' && unread > 0 && <i className="count-badge" aria-label={`${unread} tin chưa đọc`}>{unread > 99 ? '99+' : unread}</i>}</NavLink>)}
          {tech && <button onClick={() => { onClose(); onSearch() }}><Icon name="search" />Tìm bài</button>}
        </nav>
        {tech && topics?.filter(t => t.status === 'ready').map(t => (
          <div key={t.id} className="more-topic">
            <Link to={`/t/${t.id}`}><b>{t.title}</b><small>{t.total ? Math.round(t.done * 100 / t.total) : 0}%</small></Link>
            <Link className="link small-link" to={`/t/${t.id}/review`}>Ôn tập</Link>
            <Link className="link small-link" to={`/t/${t.id}/mock`}>Thi thử</Link>
          </div>
        ))}
        {tech && <FocusTimer />}
        <div className="actions">
          <Link className="side-me" to="/profile"><Avatar id={user.id} name={user.displayName} version={user.avatar} size={40} /><span className="grow"><b>{user.displayName}</b><small>Xem hồ sơ</small></span></Link>
          <button className="btn ghost" onClick={() => { onClose(); onHelp() }}>Phím tắt</button>
          <button className="btn ghost" onClick={logout}>Đăng xuất</button>
        </div>
      </div>
    </div>
  )
}
