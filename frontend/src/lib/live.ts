/*
 * Kết nối WebSocket tới /api/live: server báo ngay khi có tin nhắn, người theo dõi mới…
 * Chỉ nhận. Mất mạng thì tự nối lại; mỗi lần nối được phát sự kiện `open` để trang tải bù những gì đã lỡ.
 */
import type { ChatMessage } from '@/api/social'

export type LiveEvent =
  | { type: 'open' }
  | { type: 'message'; data: { message: ChatMessage; name: string } }
  | { type: 'read'; data: { by: number; peer: number; upTo: number } }
  | { type: 'typing'; data: { id: number } }
  | { type: 'presence'; data: { id: number; online: boolean } }
  | { type: 'follow'; data: { id: number; name: string } }

/** Server gửi "ping" mỗi 25 giây; quá mức này mà im lặng thì coi như đã đứt. */
const SILENT_MS = 60_000

const listeners = new Set<(e: LiveEvent) => void>()

/** Nghe sự kiện; trả về hàm để thôi nghe. */
export function onLive(fn: (e: LiveEvent) => void) {
  listeners.add(fn)
  return () => { listeners.delete(fn) }
}

/** Chờ bao lâu trước lần nối thứ `tries` (từ 0): 1, 2, 4… tối đa 30 giây, lệch ngẫu nhiên để mọi máy không cùng ập vào khi server vừa bật lại. */
export const retryDelay = (tries: number, random = Math.random()) => Math.min(30_000, 1000 * 2 ** tries) * (0.75 + random / 2)

/** Mở kết nối cho tới khi gọi hàm trả về. `onRefused`: không nối được, có thể vì phiên đăng nhập đã hết. */
export function connectLive(onRefused: () => void): () => void {
  let socket: WebSocket | undefined
  let retry: ReturnType<typeof setTimeout> | undefined
  let heard = 0, tries = 0, stopped = false

  const drop = () => {
    const old = socket
    socket = undefined
    if (old) { old.onopen = old.onmessage = old.onclose = null; old.close() }
  }
  const open = () => {
    clearTimeout(retry); drop()
    if (stopped) return
    const ws = new WebSocket(`${location.protocol === 'https:' ? 'wss' : 'ws'}://${location.host}/api/live`)
    let opened = false
    socket = ws
    heard = Date.now()
    ws.onopen = () => { opened = true; heard = Date.now(); emit({ type: 'open' }) }
    ws.onmessage = e => {
      heard = Date.now(); tries = 0   // chỉ đặt lại khi thật sự nhận được tin, để kết nối vừa mở đã đóng không nối lại dồn dập
      const m = JSON.parse(e.data as string) as LiveEvent | { type: 'ping' }
      if (m.type !== 'ping') emit(m)
    }
    ws.onclose = () => {
      socket = undefined
      if (!opened) onRefused()
      retry = setTimeout(open, retryDelay(tries++))
    }
  }
  // Máy ngủ dậy, mở lại app, có mạng trở lại: nối ngay thay vì đợi hết giờ chờ
  const check = () => { if (!socket || Date.now() - heard > SILENT_MS) open() }
  const wake = () => { if (document.visibilityState === 'visible') check() }
  const watch = setInterval(() => { if (socket) check() }, 15_000)
  addEventListener('online', check)
  document.addEventListener('visibilitychange', wake)
  open()
  return () => {
    stopped = true
    clearTimeout(retry); clearInterval(watch)
    removeEventListener('online', check)
    document.removeEventListener('visibilitychange', wake)
    drop()
  }
}

function emit(e: LiveEvent) { listeners.forEach(l => l(e)) }
