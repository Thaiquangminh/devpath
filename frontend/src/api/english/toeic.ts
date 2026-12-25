import { get, json, localDate, send } from '@/lib/http'

/* API đề TOEIC (`/api/english/toeic`). */

export interface ToeicLine { s: string; t: string }

export interface ToeicText { kind: string; title: string | null; body: string }

export interface ToeicGraphic { title: string; columns: string[]; rows: string[][] }

export interface ToeicQuestion { num: number; text: string | null; options: string[] }

export interface ToeicGroup {
  id: string; part: number; intro: string | null; scene: string | null; lines: ToeicLine[] | null
  texts: ToeicText[] | null; graphic: ToeicGraphic | null; questions: ToeicQuestion[]
}

export interface ToeicSection { kind: 'listening' | 'reading'; minutes: number | null; groups: ToeicGroup[] }

export interface ToeicExam { id: string; title: string; mode: string; timed: boolean; sections: ToeicSection[] }

export interface ToeicSummary {
  id: string; title: string; description: string; questions: number; attempts: number
  bestTotal: number | null; bestListening: number | null; bestReading: number | null; lastAt: string | null
}

export interface ToeicPartScore { part: number; score: number; total: number }

export interface ToeicAnswer { num: number; chosen: number; correct: number; explain: string }

export interface ToeicResult {
  id: number; testId: string; title: string; mode: string; score: number; total: number
  listening: number | null; reading: number | null; listeningScaled: number | null; readingScaled: number | null; totalScaled: number | null
  parts: ToeicPartScore[]; answers: ToeicAnswer[]; seconds: number; createdAt: string
}

export interface ToeicHistory {
  id: number; testId: string; title: string; mode: string; score: number; total: number
  listeningScaled: number | null; readingScaled: number | null; totalScaled: number | null; seconds: number; createdAt: string
}

export const toeicApi = {
  list: () => send<ToeicSummary[]>('/english/toeic', {}),
  exam: (id: string, mode: string) => get<ToeicExam>(`/english/toeic/${encodeURIComponent(id)}?mode=${mode}`),
  submit: (id: string, body: { mode: string; token: string; answers: Record<string, number>; seconds: number }) =>
    send<ToeicResult>(`/english/toeic/${encodeURIComponent(id)}/submit`, json('POST', { ...body, today: localDate() })),
  history: () => send<ToeicHistory[]>('/english/toeic/history', {}),
  attempt: (id: number) => send<ToeicResult>(`/english/toeic/attempts/${id}`, {}),
}
