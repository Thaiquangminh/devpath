import { get, json, send } from '@/lib/http'

export interface DictationSummary { id: string; title: string; level: string; sentences: number; bestDictation: number | null; bestShadowing: number | null }

export interface DictationSet { id: string; title: string; level: string; sentences: string[] }

export const dictationApi = {
  list: () => send<DictationSummary[]>('/english/dictation', {}),
  get: (id: string) => get<DictationSet>(`/english/dictation/${id}`),
  log: (id: string, mode: 'dictation' | 'shadowing', score: number) => send<void>(`/english/dictation/${id}/log`, json('POST', { mode, score })),
}
