import type { ToeicGroup } from './toeic'
import { json, localDate, send } from '@/lib/http'

/** Câu từng làm sai. `gap`: gõ vào chỗ trống, đúng nếu khớp một trong `answers`. `toeic` chỉ kèm đúng câu này. */
export interface EnglishMistake {
  source: 'grammar' | 'passage' | 'listening' | 'toeic' | 'ielts'; ref: string; type: 'choice' | 'gap'; title: string; text: string
  options: string[] | null; correct: number | null; answers: string[] | null; explain: string; wrongCount: number; lastCorrect: boolean; due: string
  audio: string | null; passage: string | null; toeic: ToeicGroup | null
}

export const englishMistakesApi = {
  list: () => send<{ due: number; total: number; items: EnglishMistake[] }>(`/english/mistakes?today=${localDate()}`, {}),
  review: (source: string, ref: string, correct: boolean) => send<{ box: number; due: string }>('/english/mistakes/review', json('POST', { source, ref, correct, today: localDate() })),
}
