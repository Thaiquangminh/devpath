import { get, json, send } from '@/lib/http'

export interface Scenario { id: string; title: string; description: string }

export interface Correction { said: string; better: string; why: string }

export interface ChatReply { reply: string; vi: string; corrections: Correction[]; tip: string }

export interface TalkReport { fluency: number; grammar: number; vocabulary: number; summary: string; strengths: string[]; improve: string[]; words: { word: string; meaning: string }[] }

export const speakingApi = {
  scenarios: () => get<Scenario[]>('/english/scenarios'),
  chat: (scenario: string, history: { role: 'ai' | 'user'; text: string }[]) => send<ChatReply>('/english/chat', json('POST', { scenario, history })),
  report: (scenario: string, history: { role: 'ai' | 'user'; text: string }[]) => send<TalkReport>('/english/chat/report', json('POST', { scenario, history })),
}
