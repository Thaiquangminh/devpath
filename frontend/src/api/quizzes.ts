import { json, localDate, send, write } from '@/lib/http'

export interface Quiz {
  title: string; attemptNo: number; testOut: boolean; passPercent: number; done: boolean
  exam: { exercise: string; answer: string } | null
  questions: { id: string; text: string; options: string[]; body: string }[]
  history: { score: number; total: number; passed: boolean; createdAt: string }[]
}

export interface QuizResult { score: number; total: number; passed: boolean; results: { id: string; chosen: number; correct: number; explain: string }[] }

export interface ReviewQuestion { id: string; week: number; text: string; options: string[]; correct: number; explain: string; wrong: number; stillWrong: boolean; box: number | null; due: string | null; body: string }

export interface ReviewSummary { topicId: string; title: string; due: number; fresh: number }

export interface Mistake { topicId: string; topicTitle: string; question: ReviewQuestion }

export const quizzesApi = {
  get: (t: string, q: string) => send<Quiz>(`/topics/${t}/quizzes/${q}`, {}),
  submit: (t: string, q: string, attemptNo: number, answers: Record<string, number>) => write<QuizResult>(`/topics/${t}/quizzes/${q}`, json('POST', { attemptNo, answers })),
  review: (t: string) => send<ReviewQuestion[]>(`/topics/${t}/review`, {}),
  /** Ghi kết quả ôn một câu (ôn tập ngắt quãng). Không xóa bộ nhớ đệm: không ảnh hưởng tiến độ. */
  answerReview: (t: string, q: string, correct: boolean) => send<{ box: number; due: string }>(`/topics/${t}/review/${q}`, json('POST', { correct, today: localDate() })),
  reviewSummary: () => send<ReviewSummary[]>(`/review/summary?today=${localDate()}`, {}),
  mistakes: () => send<Mistake[]>('/mistakes', {}),
}
