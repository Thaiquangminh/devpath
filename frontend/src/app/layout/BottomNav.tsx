import { NavLink } from 'react-router-dom'
import { Icon, useLoad } from '../../components/ui'
import { api } from '../../lib/api'
import { useSubject } from '../subjects'

/** Thanh đáy trên điện thoại và máy tính bảng: 4 trang chính của môn và nút "Thêm". */
export function BottomNav({ onMore, moreOpen }: { onMore: () => void; moreOpen: boolean }) {
  const subject = useSubject()
  const { data } = useLoad(api.cardSummary, [])
  return (
    <nav className="tabbar" aria-label="Menu chính">
      {subject.tabs.map(([to, name, icon]) => (
        <NavLink key={to} to={to} end={to === subject.home}>
          <span className="tab-icon"><Icon name={icon} />{to === '/cards' && !!data?.due && <i className="badge-dot">{data.due > 99 ? '99+' : data.due}</i>}</span>{name}
        </NavLink>
      ))}
      <button className={moreOpen ? 'active' : ''} onClick={onMore} aria-expanded={moreOpen}><span className="tab-icon"><Icon name="more" /></span>Thêm</button>
    </nav>
  )
}
