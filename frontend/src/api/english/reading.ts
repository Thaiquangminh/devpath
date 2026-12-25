import { get, json, localDate, send } from '@/lib/http'

export interface PassageSummary { id: string; title: string; level: string; words: number; questions: number; bestReading: number | null; bestQuiz: number | null }

export interface Passage { id: string; title: string; level: string; text: string; questions: { id: string; text: string; options: string[] }[] }

export interface PassageResult { score: number; total: number; results: { id: string; chosen: number; correct: number; explain: string }[] }

export const readingApi = {
  list: () => send<PassageSummary[]>('/english/passages', {}),
  get: (id: string) => get<Passage>(`/english/passages/${id}`),
  answer: (id: string, answers: Record<string, number>) => send<PassageResult>(`/english/passages/${id}/answers`, json('POST', { answers, today: localDate() })),
  log: (id: string, accuracy: number, seconds: number) => send<void>(`/english/passages/${id}/read`, json('POST', { accuracy, seconds })),
}
