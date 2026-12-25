import type { ChatMessage } from '@/api/social'

/** Gộp tin mới vào danh sách: cùng một tin có thể tới hai đường (trả lời của lệnh gửi và WebSocket), và tới không đúng thứ tự. */
export function mergeMessages(old: ChatMessage[], incoming: ChatMessage[]): ChatMessage[] {
  const all = new Map(old.map(m => [m.id, m]))
  for (const m of incoming) all.set(m.id, { ...m, readAt: m.readAt ?? all.get(m.id)?.readAt ?? null })
  return [...all.values()].sort((a, b) => a.id - b.id)
}

/** Người kia đã xem tới tin `upTo`: các tin tôi gửi tới đó thành đã xem. */
export const markRead = (list: ChatMessage[], from: number, upTo: number, at: string) =>
  list.map(m => m.from === from && m.id <= upTo && !m.readAt ? { ...m, readAt: at } : m)

/** Tin này mở đầu một ngày mới (theo giờ máy) so với tin trước nó. */
export const startsDay = (m: ChatMessage, before?: ChatMessage) =>
  !before || new Date(m.createdAt).toDateString() !== new Date(before.createdAt).toDateString()
