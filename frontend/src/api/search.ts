import { send } from '@/lib/http'

export interface SearchHit { topicId: string; topicTitle: string; week: number; day: number; title: string; snippet: string; locked: boolean }

export const searchApi = {
  search: (q: string, signal?: AbortSignal) => send<SearchHit[]>(`/search?q=${encodeURIComponent(q)}`, { signal }),
}
