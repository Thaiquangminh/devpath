import { useSyncExternalStore } from 'react'
import { chatsApi } from '@/api/social'

let count = 0
let asked = 0
const listeners = new Set<() => void>()

function set(n: number) {
  if (n === count) return
  count = n
  listeners.forEach(l => l())
}

/** Hỏi lại server số tin chưa đọc. Nhiều lần hỏi chồng nhau thì chỉ lấy kết quả của lần cuối. */
export function refreshUnread() {
  const me = ++asked
  chatsApi.unread().then(r => { if (me === asked) set(r.unread) }, () => {})
}

/** Đổi tài khoản: số của người trước không được hiện cho người sau. */
export function resetUnread() { asked++; set(0) }

/** Số tin nhắn chưa đọc, cho chấm đỏ ở menu. */
export const useUnread = () => useSyncExternalStore(l => { listeners.add(l); return () => { listeners.delete(l) } }, () => count)
