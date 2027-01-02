import { get, json, localDate, send } from '@/lib/http'

export interface GrammarUnitSummary { id: string; title: string; level: string; summary: string; exercises: number; best: number | null; attempts: number
  /** null: ngữ pháp chung; 'TOEIC' | 'IELTS': bài kiến thức thi. */
  group: string | null
}

export interface GrammarExercise { id: string; type: 'choice' | 'gap'; text: string; options: string[] | null }

export interface GrammarUnit { id: string; title: string; level: string; summary: string; rules: { title: string; text: string; examples: string[] }[]; exercises: GrammarExercise[] }

export interface GrammarResult { score: number; total: number; results: { id: string; correct: boolean; given: string; expected: string; explain: string }[] }

export const grammarApi = {
  list: () => send<GrammarUnitSummary[]>('/english/grammar', {}),
  get: (id: string) => get<GrammarUnit>(`/english/grammar/${id}`),
  answer: (id: string, answers: Record<string, string>) => send<GrammarResult>(`/english/grammar/${id}/answers`, json('POST', { answers, today: localDate() })),
}
