import { json, send } from '@/lib/http'

export type HighlightColor = 'yellow' | 'green' | 'blue' | 'pink'

export interface HighlightMark { id: number; quote: string; occurrence: number; color: HighlightColor }

export interface HighlightItem { id: number; topicId: string; topicTitle: string; week: number; day: number; dayTitle: string; quote: string; color: HighlightColor; createdAt: string }

export const highlightsApi = {
  list: (t: string, d: number) => send<HighlightMark[]>(`/topics/${t}/days/${d}/highlights`, {}),
  add: (t: string, d: number, quote: string, occurrence: number, color: HighlightColor) => send<HighlightMark>(`/topics/${t}/days/${d}/highlights`, json('POST', { quote, occurrence, color })),
  remove: (id: number) => send<void>(`/highlights/${id}`, json('DELETE')),
  all: () => send<HighlightItem[]>('/highlights', {}),
}
