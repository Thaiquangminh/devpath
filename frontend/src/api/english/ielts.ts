import { get, json, localDate, send } from '@/lib/http'
import type { ToeicGraphic, ToeicLine } from '@/api/english/toeic'
import type { WritingFix } from '@/api/english/writing'

/* API đề IELTS (`/api/english/ielts`). */

export interface IeltsQuestion { num: number; text: string; options: string[] | null }

export interface IeltsGroup { instruction: string; title: string | null; options: string[] | null; questions: IeltsQuestion[] }

/** Một phần nghe (`lines`) hoặc một bài đọc (`paragraphs`). */
export interface IeltsSection { id: string; title: string; intro: string | null; lines: ToeicLine[] | null; paragraphs: string[] | null; groups: IeltsGroup[] }

export interface IeltsExam { id: string; title: string; mode: string; minutes: number | null; sections: IeltsSection[] }

export interface IeltsSummary { id: string; title: string; description: string; attempts: number; bestListening: number | null; bestReading: number | null
  /** Các lượt luyện theo dạng câu; `mode` như "r1-tfng". */
  drills: { mode: string; title: string; kind: string; questions: number }[]
}

export interface IeltsAnswer { num: number; text: string; chosen: string; correct: string; right: boolean; explain: string }

export interface IeltsHistory { id: number; testId: string; title: string; mode: string; score: number; total: number; band: number | null; seconds: number; createdAt: string }

export interface IeltsResult extends IeltsHistory { answers: IeltsAnswer[]; sections: IeltsSection[] }

export interface IeltsWritingTask { task: number; title: string; prompt: string; table: ToeicGraphic | null; minWords: number; minutes: number; sample: string | null }

export interface IeltsPapers { id: string; title: string; writing: IeltsWritingTask[]; speaking: { part1: string[]; part2: { topic: string; points: string[] }; part3: string[] } }

export interface IeltsFeedback {
  band: number; words: number; criteria: { id: string; name: string; band: number; comment: string }[]
  summary: string; fixes: WritingFix[]; improved: string
}

const at = (id: string) => `/english/ielts/${encodeURIComponent(id)}`

export const ieltsApi = {
  list: () => send<IeltsSummary[]>('/english/ielts', {}),
  exam: (id: string, mode: string) => get<IeltsExam>(`${at(id)}?mode=${mode}`),
  papers: (id: string) => get<IeltsPapers>(`${at(id)}/papers`),
  submit: (id: string, body: { mode: string; token: string; answers: Record<string, string>; seconds: number }) =>
    send<IeltsResult>(`${at(id)}/submit`, json('POST', { ...body, today: localDate() })),
  history: () => send<IeltsHistory[]>('/english/ielts/history', {}),
  attempt: (id: number) => send<IeltsResult>(`/english/ielts/attempts/${id}`, {}),
  grade: (id: string, task: number, text: string) => send<IeltsFeedback>(`${at(id)}/writing/${task}`, json('POST', { text })),
  speak: (id: string, part: number, index: number, text: string) => send<IeltsFeedback>(`${at(id)}/speaking`, json('POST', { part, index, text })),
}
