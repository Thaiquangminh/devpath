import { urls } from './urls'
import { appHeader, get, write } from '@/lib/http'

export type Status = 'locked' | 'open' | 'done'

export interface Node { id: string; type: 'day' | 'week' | 'big' | 'final'; week: number; day: number | null; title: string; status: Status; theoryDone: boolean; practiceDone: boolean }

export interface TopicSummary { id: string; title: string; description: string; status: 'ready' | 'soon'; total: number; done: number; weeks: number; next: Node | null }

export interface Week { number: number; title: string; focus: string; nodes: Node[] }

export interface TopicDetail { id: string; title: string; description: string; weeks: Week[]; best: Record<string, number> }

export const topicsApi = {
  list: () => get<TopicSummary[]>(urls.topics),
  get: (t: string) => get<TopicDetail>(urls.topic(t)),
  reset: (t: string) => write<void>(`/topics/${t}/progress`, { method: 'DELETE', headers: appHeader }),
}
