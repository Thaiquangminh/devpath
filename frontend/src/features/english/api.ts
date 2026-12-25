import { get, json, localDate, send } from '../../lib/http'

/* API phần Tiếng Anh (`/api/english`). */

export interface Vocab { id: number; word: string; pos: string; meaning: string; example: string; source: string; box: number | null; due: string; createdAt: string }
export interface DeckSummary { id: string; title: string; level: string; description: string; group: string; words: number; added: number }
export interface Deck { id: string; title: string; level: string; description: string; group: string; words: { word: string; pos: string; meaning: string; example: string; added: boolean }[] }
export interface PassageSummary { id: string; title: string; level: string; words: number; questions: number; bestReading: number | null; bestQuiz: number | null }
export interface Passage { id: string; title: string; level: string; text: string; questions: { id: string; text: string; options: string[] }[] }
export interface PassageResult { score: number; total: number; results: { id: string; chosen: number; correct: number; explain: string }[] }
export interface EnglishSummary { words: number; due: number; streak: number; todayActions: number; last30: Record<string, number>; averageReading: number }
export interface Define { word: string; pos: string; meaning: string; example: string }
export interface Scenario { id: string; title: string; description: string }
export interface Correction { said: string; better: string; why: string }
export interface ChatReply { reply: string; vi: string; corrections: Correction[]; tip: string }

export interface GrammarUnitSummary { id: string; title: string; level: string; summary: string; exercises: number; best: number | null; attempts: number }
export interface GrammarExercise { id: string; type: 'choice' | 'gap'; text: string; options: string[] | null }
export interface GrammarUnit { id: string; title: string; level: string; summary: string; rules: { title: string; text: string; examples: string[] }[]; exercises: GrammarExercise[] }
export interface GrammarResult { score: number; total: number; results: { id: string; correct: boolean; given: string; expected: string; explain: string }[] }
export interface DictationSummary { id: string; title: string; level: string; sentences: number; bestDictation: number | null; bestShadowing: number | null }
export interface DictationSet { id: string; title: string; level: string; sentences: string[] }
export interface TestQuestion { id: string; text: string; options: string[]; audio: string | null }
export interface TestPart { kind: 'vocab' | 'grammar' | 'reading' | 'listening'; title: string; passage: string | null; questions: TestQuestion[] }
export interface TestStart { seed: number; minutes: number; parts: TestPart[] }
export interface TestPartResult { kind: string; title: string; score: number; total: number }
export interface TestResult { score: number; total: number; percent: number; parts: TestPartResult[]; results: { id: string; chosen: number; correct: number; explain: string }[] }
export interface TestHistory { id: number; percent: number; score: number; total: number; parts: TestPartResult[]; seconds: number; createdAt: string }
export interface Skill { id: string; name: string; score: number | null; count: number }
export interface Progress {
  streak: number; longestStreak: number; activeDays: number; days: Record<string, number>; skills: Skill[]
  words: { total: number; new: number; learning: number; known: number; addedByWeek: number[] }
  tests: { at: string; percent: number; vocab: number; grammar: number; reading: number; listening: number }[]
  counts: Record<string, number>
}
export interface TalkReport { fluency: number; grammar: number; vocabulary: number; summary: string; strengths: string[]; improve: string[]; words: { word: string; meaning: string }[] }

export const en = {
  summary: () => send<EnglishSummary>(`/english/summary?today=${localDate()}&offset=${new Date().getTimezoneOffset()}`, {}),
  vocab: () => send<{ words: Vocab[]; due: number }>(`/english/vocab?today=${localDate()}`, {}),
  addWord: (w: { word: string; pos?: string; meaning: string; example?: string; source?: string }) => send<Vocab | undefined>('/english/vocab', json('POST', { ...w, today: localDate() })),
  reviewWord: (id: number, correct: boolean) => send<{ box: number; due: string }>(`/english/vocab/${id}/review`, json('POST', { correct, today: localDate() })),
  deleteWord: (id: number) => send<void>(`/english/vocab/${id}`, json('DELETE')),
  decks: () => send<DeckSummary[]>('/english/decks', {}),
  deck: (id: string) => send<Deck>(`/english/decks/${id}`, {}),
  addDeck: (id: string) => send<{ added: number }>(`/english/decks/${id}/add`, json('POST', { today: localDate() })),
  passages: () => send<PassageSummary[]>('/english/passages', {}),
  passage: (id: string) => get<Passage>(`/english/passages/${id}`),
  answerPassage: (id: string, answers: Record<string, number>) => send<PassageResult>(`/english/passages/${id}/answers`, json('POST', { answers })),
  logReading: (id: string, accuracy: number, seconds: number) => send<void>(`/english/passages/${id}/read`, json('POST', { accuracy, seconds })),
  log: (kind: 'vocab-quiz', score: number) => send<void>('/english/log', json('POST', { kind, score })),
  scenarios: () => get<Scenario[]>('/english/scenarios'),
  define: (word: string, context = '') => send<Define>('/english/define', json('POST', { word, context })),
  chat: (scenario: string, history: { role: 'ai' | 'user'; text: string }[]) => send<ChatReply>('/english/chat', json('POST', { scenario, history })),
  grammar: () => send<GrammarUnitSummary[]>('/english/grammar', {}),
  grammarUnit: (id: string) => get<GrammarUnit>(`/english/grammar/${id}`),
  answerGrammar: (id: string, answers: Record<string, string>) => send<GrammarResult>(`/english/grammar/${id}/answers`, json('POST', { answers })),
  dictation: () => send<DictationSummary[]>('/english/dictation', {}),
  dictationSet: (id: string) => get<DictationSet>(`/english/dictation/${id}`),
  logListening: (id: string, mode: 'dictation' | 'shadowing', score: number) => send<void>(`/english/dictation/${id}/log`, json('POST', { mode, score })),
  startTest: () => send<TestStart>('/english/test/start', json('POST')),
  submitTest: (seed: number, answers: Record<string, number>, seconds: number) => send<TestResult>('/english/test/submit', json('POST', { seed, answers, seconds })),
  testHistory: () => send<TestHistory[]>('/english/test/history', {}),
  progress: () => send<Progress>(`/english/progress?today=${localDate()}&offset=${new Date().getTimezoneOffset()}`, {}),
  report: (scenario: string, history: { role: 'ai' | 'user'; text: string }[]) => send<TalkReport>('/english/chat/report', json('POST', { scenario, history })),
}
