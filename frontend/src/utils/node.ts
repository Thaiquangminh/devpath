import type { Node } from '@/api/topics'

export const nodeTitle = (n: Node) => n.day ? `Ngày ${n.day}. ${n.title}` : n.title

export const nodePath = (topic: string, n: Node) => n.type === 'day' ? `/t/${topic}/day/${n.day}` : `/t/${topic}/quiz/${n.id}`

/** Đường dẫn theo id chặng (day-3, week-1...). */
export const refPath = (topic: string, ref: string) => ref.startsWith('day-') ? `/t/${topic}/day/${ref.slice(4)}` : `/t/${topic}/quiz/${ref}`
