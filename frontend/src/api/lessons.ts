import type { Node } from './topics'
import { urls } from './urls'
import { forget, get, json, write } from '@/lib/http'

export interface Lab { id: string; title: string; task: string; answer: string }

export interface DayResponse {
  day: { number: number; title: string; goal: string; output: string; theory: string; exercise: string; answer: string; labs: Lab[] }
  progress: { theory: boolean; practice: boolean; note: string; bookmarked: boolean }
  node: Node
  next: Node | null
  /** Trắc nghiệm riêng của ngày; null nếu bài chưa có. best là phần trăm cao nhất. */
  quiz: { count: number; best: number | null; passed: boolean } | null
}

export const lessonsApi = {
  get: (t: string, d: string) => get<DayResponse>(urls.day(t, d)),
  saveProgress: (t: string, d: number, body: { theory?: boolean; practice?: boolean; note?: string; bookmarked?: boolean }) =>
    write<void>(`/topics/${t}/days/${d}/progress`, json('PUT', body), body.theory === undefined && body.practice === undefined ? urls.day(t, String(d)) : undefined)
      .finally(() => forget(urls.notes, urls.stats())),
}
