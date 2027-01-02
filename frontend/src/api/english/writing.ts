import { get, json, send } from '@/lib/http'

export interface WritingSummary { id: string; title: string; level: string; kind: 'email' | 'message' | 'paragraph'; situation: string; best: number | null; attempts: number }

export interface WritingPrompt { id: string; title: string; level: string; kind: WritingSummary['kind']; situation: string; task: string; minWords: number; maxWords: number; hints: string[]; sample: string }

export interface WritingFix { kind: 'error' | 'style'; said: string; better: string; why: string }

export interface WritingResult {
  score: number; task: number; grammar: number; vocabulary: number; naturalness: number; summary: string; strengths: string[]
  fixes: WritingFix[]; improved: string
}

export const writingApi = {
  list: () => send<WritingSummary[]>('/english/writing', {}),
  get: (id: string) => get<WritingPrompt>(`/english/writing/${id}`),
  check: (id: string, text: string) => send<WritingResult>(`/english/writing/${id}/check`, json('POST', { text })),
}
