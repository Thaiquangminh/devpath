export type Status = 'locked' | 'open' | 'done'
export interface Node { id: string; type: 'day' | 'week' | 'big' | 'final'; week: number; day: number | null; title: string; status: Status; theoryDone: boolean; practiceDone: boolean }
export interface TopicSummary { id: string; title: string; description: string; status: 'ready' | 'soon'; total: number; done: number; weeks: number }
export interface TopicDetail { id: string; title: string; description: string; weeks: { number: number; title: string; focus: string; nodes: Node[] }[]; best: Record<string, number> }
export interface Lab { id: string; title: string; task: string; answer: string }
export interface DayResponse {
  day: { number: number; title: string; goal: string; output: string; theory: string; exercise: string; answer: string; labs: Lab[] }
  progress: { theory: boolean; practice: boolean; note: string }
  node: Node
  next: Node | null
}
export interface Quiz {
  title: string; attemptNo: number; testOut: boolean; passPercent: number; done: boolean
  exam: { exercise: string; answer: string } | null
  questions: { id: string; text: string; options: string[] }[]
  history: { score: number; total: number; passed: boolean; createdAt: string }[]
}
export interface QuizResult { score: number; total: number; passed: boolean; results: { id: string; chosen: number; correct: number; explain: string }[] }

export class ApiError extends Error {
  constructor(public status: number, message: string) { super(message) }
}

async function call<T>(url: string, method = 'GET', body?: unknown): Promise<T> {
  const res = await fetch('/api' + url, { method, keepalive: method === 'PUT', headers: body ? { 'Content-Type': 'application/json' } : undefined, body: body ? JSON.stringify(body) : undefined })
  if (!res.ok) {
    const problem = await res.json().catch(() => null)
    throw new ApiError(res.status, problem?.detail ?? `Lỗi máy chủ (${res.status})`)
  }
  return res.status === 204 ? (undefined as T) : res.json()
}

export const api = {
  topics: () => call<TopicSummary[]>('/topics'),
  topic: (t: string) => call<TopicDetail>(`/topics/${t}`),
  day: (t: string, d: string) => call<DayResponse>(`/topics/${t}/days/${d}`),
  saveProgress: (t: string, d: number, body: { theory?: boolean; practice?: boolean; note?: string }) => call<void>(`/topics/${t}/days/${d}/progress`, 'PUT', body),
  quiz: (t: string, q: string) => call<Quiz>(`/topics/${t}/quizzes/${q}`),
  submit: (t: string, q: string, attemptNo: number, answers: Record<string, number>) => call<QuizResult>(`/topics/${t}/quizzes/${q}`, 'POST', { attemptNo, answers }),
}

export const nodePath = (topic: string, n: Node) => n.type === 'day' ? `/t/${topic}/day/${n.day}` : `/t/${topic}/quiz/${n.id}`
