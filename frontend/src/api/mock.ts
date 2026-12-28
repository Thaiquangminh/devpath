import { json, localDate, send } from '@/lib/http'

export interface MockOptions { weeks: { number: number; title: string; questions: number }[]; history: { id: number; score: number; total: number; seconds: number; createdAt: string }[] }

export interface MockStart { seed: number; minutes: number; questions: { id: string; text: string; options: string[]; body: string }[] }

export interface MockResult { score: number; total: number; percent: number; timedOut: boolean; byWeek: { week: number; title: string; correct: number; total: number }[]; results: { id: string; chosen: number; correct: number; explain: string }[] }

export const mockApi = {
  options: (t: string) => send<MockOptions>(`/topics/${t}/mock`, {}),
  start: (t: string, weeks: number[], count: number) => send<MockStart>(`/topics/${t}/mock/start`, json('POST', { weeks, count })),
  submit: (t: string, body: { seed: number; weeks: number[]; count: number; answers: Record<string, number>; seconds: number }) =>
    send<MockResult>(`/topics/${t}/mock/submit`, json('POST', { ...body, today: localDate() })),
}
