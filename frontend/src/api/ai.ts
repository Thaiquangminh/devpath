import { get, json, send, sendStream } from '@/lib/http'

export interface AiStatus { enabled: boolean; model: string }

export interface AiGrade { score: number | null; verdict: string; good: string[]; missing: string[]; advice: string; review?: { severity: string; where: string; problem: string; fix: string }[] | null }

export interface AskExchange { question: string; answer: string }

export type AskMode = 'simpler' | 'example' | 'explain' | 'custom'

export const aiApi = {
  status: () => get<AiStatus>('/ai/status'),
  /** Hỏi về một đoạn bài. `history`: các câu đã hỏi về cùng đoạn; `onText` nhận chữ dần dần. */
  ask: (body: { topicId: string; day: number; selection: string; mode: AskMode; question: string; history: AskExchange[] }, onText: (all: string) => void, signal: AbortSignal) =>
    sendStream('/ai/ask/stream', { ...json('POST', body), signal }, onText),
  grade: (topicId: string, day: number, answer: string) => send<AiGrade>('/ai/grade', json('POST', { topicId, day, answer })),
  draftCard: (topicId: string, day: number, selection: string) => send<{ front: string; back: string }>('/ai/card', json('POST', { topicId, day, selection })),
}
