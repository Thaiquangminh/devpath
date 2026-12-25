import { get, json, send } from '@/lib/http'

export interface InterviewOptions { tracks: { id: string; title: string; description: string }[]; questions: number }

export interface InterviewBody { track: string; level: string; language: 'vi' | 'en'; history: { role: 'ai' | 'user'; text: string }[] }

export interface InterviewFix { said: string; better: string; why: string }

export interface InterviewReply { reply: string; fixes: InterviewFix[]; done: boolean }

export interface InterviewReport {
  knowledge: number; reasoning: number; communication: number; english: number | null; verdict: string; summary: string
  strengths: string[]; improve: string[]; answers: { question: string; feedback: string; better: string }[]
}

export const interviewApi = {
  options: () => get<InterviewOptions>('/interview'),
  turn: (body: InterviewBody) => send<InterviewReply>('/interview/turn', json('POST', body)),
  report: (body: InterviewBody) => send<InterviewReport>('/interview/report', json('POST', body)),
}
