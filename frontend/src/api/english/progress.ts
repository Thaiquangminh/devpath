import { localDate, send } from '@/lib/http'

export interface EnglishSummary { words: number; due: number; streak: number; todayActions: number; last30: Record<string, number>; averageReading: number; mistakesDue: number }

export interface Skill { id: string; name: string; score: number | null; count: number }

export interface Progress {
  streak: number; longestStreak: number; activeDays: number; days: Record<string, number>; skills: Skill[]
  words: { total: number; new: number; learning: number; known: number; addedByWeek: number[] }
  tests: { at: string; percent: number; vocab: number; grammar: number; reading: number; listening: number }[]
  counts: Record<string, number>
}

export const progressApi = {
  summary: () => send<EnglishSummary>(`/english/summary?today=${localDate()}&offset=${new Date().getTimezoneOffset()}`, {}),
  get: () => send<Progress>(`/english/progress?today=${localDate()}&offset=${new Date().getTimezoneOffset()}`, {}),
}
