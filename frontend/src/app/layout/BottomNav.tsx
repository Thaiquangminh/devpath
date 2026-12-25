import { NavLink } from 'react-router-dom'
import { cardsApi } from '@/api/cards'
import { useSubject } from '@/app/subjects'
import { Icon } from '@/components/ui'
import { useUnread } from '@/features/shared/social'
import { useLoad } from '@/hooks/useLoad'

/** Thanh đáy trên điện thoại và máy tính bảng: 4 trang chính của môn và nút "Thêm". */
export function BottomNav({ onMore, moreOpen }: { onMore: () => void; moreOpen: boolean }) {
  const subject = useSubject()
  const unread = useUnread()
  const { data } = useLoad(cardsApi.summary, [])
  return (
    <nav className="tabbar" aria-label="Menu chính">
      {subject.tabs.map(([to, name, icon]) => (
        <NavLink key={to} to={to} end={to === subject.home}>
          <span className="tab-icon"><Icon name={icon} />{to === '/cards' && !!data?.due && <i className="badge-dot">{data.due > 99 ? '99+' : data.due}</i>}</span>{name}
        </NavLink>
      ))}
      <button className={moreOpen ? 'active' : ''} onClick={onMore} aria-expanded={moreOpen}><span className="tab-icon"><Icon name="more" />{unread > 0 && <i className="badge-dot" aria-label={`${unread} tin nhắn chưa đọc`}>{unread > 99 ? '99+' : unread}</i>}</span>Thêm</button>
    </nav>
  )
}
