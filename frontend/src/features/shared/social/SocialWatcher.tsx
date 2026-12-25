import { useEffect, useRef } from 'react'
import { useLocation } from 'react-router-dom'
import { refreshUnread, resetUnread } from './unread'
import { toast } from '@/components/effects'
import { connectLive, onLive } from '@/lib/live'

/** Luôn chạy khi đã đăng nhập: giữ kết nối, đếm tin chưa đọc, báo tin mới và người theo dõi mới. */
export function SocialWatcher({ userId }: { userId: number }) {
  const { pathname } = useLocation()
  const path = useRef(pathname)
  path.current = pathname
  useEffect(() => {
    const off = onLive(e => {
      if (e.type === 'open' || e.type === 'read') refreshUnread()
      else if (e.type === 'follow') toast(`${e.data.name} vừa theo dõi bạn`, 'Xem ở trang Cộng đồng.', '👋')
      else if (e.type === 'message') {
        const { message, name } = e.data
        if (message.to !== userId) return
        refreshUnread()
        // Đang mở đúng cuộc trò chuyện đó thì tin đã hiện trước mắt
        if (path.current !== `/chat/${message.from}` || document.visibilityState !== 'visible')
          toast(name, message.body.length > 80 ? `${message.body.slice(0, 80)}…` : message.body, '💬')
      }
    })
    // Hỏi thử một API thường: nếu là vì hết phiên thì http.ts nhận 401 và đưa về màn đăng nhập
    const close = connectLive(refreshUnread)
    return () => { off(); close(); resetUnread() }
  }, [userId])
  return null
}
