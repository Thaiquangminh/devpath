import { json, localDate, send } from '@/lib/http'

export interface TestQuestion { id: string; text: string; options: string[]; audio: string | null }

export interface TestPart { kind: 'vocab' | 'grammar' | 'reading' | 'listening'; title: string; passage: string | null; questions: TestQuestion[] }

export interface TestStart { seed: number; minutes: number; parts: TestPart[] }

export interface TestPartResult { kind: string; title: string; score: number; total: number }

export interface TestResult { score: number; total: number; percent: number; parts: TestPartResult[]; results: { id: string; chosen: number; correct: number; explain: string }[] }

export interface TestHistory { id: number; percent: number; score: number; total: number; parts: TestPartResult[]; seconds: number; createdAt: string }

export const quickTestApi = {
  start: () => send<TestStart>('/english/test/start', json('POST')),
  submit: (seed: number, answers: Record<string, number>, seconds: number) => send<TestResult>('/english/test/submit', json('POST', { seed, answers, seconds, today: localDate() })),
  history: () => send<TestHistory[]>('/english/test/history', {}),
}
