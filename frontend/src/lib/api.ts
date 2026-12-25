import { appHeader, forget, get, json, localDate, send, write } from './http'

export { ApiError, localDate, peek, prefetch, resetCache, setUnauthorizedHandler } from './http'

export type Status = 'locked' | 'open' | 'done'
export interface Node { id: string; type: 'day' | 'week' | 'big' | 'final'; week: number; day: number | null; title: string; status: Status; theoryDone: boolean; practiceDone: boolean }
export interface TopicSummary { id: string; title: string; description: string; status: 'ready' | 'soon'; total: number; done: number; weeks: number; next: Node | null }
export interface Week { number: number; title: string; focus: string; nodes: Node[] }
export interface TopicDetail { id: string; title: string; description: string; weeks: Week[]; best: Record<string, number> }
export interface Lab { id: string; title: string; task: string; answer: string }
export interface DayResponse {
  day: { number: number; title: string; goal: string; output: string; theory: string; exercise: string; answer: string; labs: Lab[] }
  progress: { theory: boolean; practice: boolean; note: string; bookmarked: boolean }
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
export interface LibraryTopic { id: string; title: string; status: string; weeks: number; days: number; single: boolean }
export interface SearchHit { topicId: string; topicTitle: string; week: number; day: number; title: string; snippet: string; locked: boolean }
export interface Recent { topicId: string; topicTitle: string; kind: 'theory' | 'practice' | 'quiz'; ref: string; title: string; at: string }
export interface TopicStats { id: string; title: string; done: number; total: number; lessonsDone: number; lessons: number; averageScore: number; next: Node | null; lastActive: string | null; perWeek: number; finish: string | null }
export interface Stats {
  streak: number; longestStreak: number; today: number; activeDays: number; days: Record<string, number>
  lessonsDone: number; lessons: number; quizzesTaken: number; quizzesPassed: number; averageScore: number
  topics: TopicStats[]; recent: Recent[]; badges: Badge[]
}
export interface NoteItem { topicId: string; topicTitle: string; week: number; day: number; title: string; note: string; bookmarked: boolean; updatedAt: string }
export interface ReviewQuestion { id: string; week: number; text: string; options: string[]; correct: number; explain: string; wrong: number; stillWrong: boolean; box: number | null; due: string | null }
export interface ReviewSummary { topicId: string; title: string; due: number; fresh: number }
export interface Comment { id: number; author: string; body: string; createdAt: string; mine: boolean; canDelete: boolean }
export interface User { id: number; username: string; displayName: string; isAdmin: boolean; createdAt: string }
export interface AuthState { user: User | null; hasUsers: boolean; canRegister: boolean }
export interface Badge { id: string; icon: string; title: string; description: string; earned: boolean; progress: number; target: number }
export interface LeaderEntry { rank: number; displayName: string; week: number; streak: number; activeDays: number; isMe: boolean }
export interface UploadResult { topicId: string; title: string; added: number; updated: number; unchanged: number; weeks: number; days: number; existed: boolean }

export interface CardItem { id: number; topicId: string; topicTitle: string; day: number; front: string; back: string; box: number | null; due: string; createdAt: string }
export interface CardList { cards: CardItem[]; due: number }
export type HighlightColor = 'yellow' | 'green' | 'blue' | 'pink'
export interface HighlightMark { id: number; quote: string; occurrence: number; color: HighlightColor }
export interface HighlightItem { id: number; topicId: string; topicTitle: string; week: number; day: number; dayTitle: string; quote: string; color: HighlightColor; createdAt: string }
export interface MockOptions { weeks: { number: number; title: string; questions: number }[]; history: { id: number; score: number; total: number; seconds: number; createdAt: string }[] }
export interface MockStart { seed: number; minutes: number; questions: { id: string; text: string; options: string[] }[] }
export interface MockResult { score: number; total: number; percent: number; timedOut: boolean; byWeek: { week: number; title: string; correct: number; total: number }[]; results: { id: string; chosen: number; correct: number; explain: string }[] }
export interface Mistake { topicId: string; topicTitle: string; question: ReviewQuestion }
export interface AiStatus { enabled: boolean; model: string }
export interface AiGrade { score: number | null; verdict: string; good: string[]; missing: string[]; advice: string }
export type AskMode = 'simpler' | 'example' | 'explain' | 'custom'

export const urls = {
  topics: '/topics',
  topic: (t: string) => `/topics/${t}`,
  day: (t: string, d: string) => `/topics/${t}/days/${d}`,
  library: '/library',
  stats: () => `/stats?offset=${new Date().getTimezoneOffset()}`,
  notes: '/notes',
}

export const api = {
  topics: () => get<TopicSummary[]>(urls.topics),
  topic: (t: string) => get<TopicDetail>(urls.topic(t)),
  day: (t: string, d: string) => get<DayResponse>(urls.day(t, d)),
  saveProgress: (t: string, d: number, body: { theory?: boolean; practice?: boolean; note?: string; bookmarked?: boolean }) =>
    write<void>(`/topics/${t}/days/${d}/progress`, json('PUT', body), body.theory === undefined && body.practice === undefined ? urls.day(t, String(d)) : undefined)
      .finally(() => forget(urls.notes, urls.stats())),
  quiz: (t: string, q: string) => send<Quiz>(`/topics/${t}/quizzes/${q}`, {}),
  submit: (t: string, q: string, attemptNo: number, answers: Record<string, number>) => write<QuizResult>(`/topics/${t}/quizzes/${q}`, json('POST', { attemptNo, answers })),
  library: () => get<LibraryTopic[]>(urls.library),
  upload: (files: File[], topicId = '') => {
    const form = new FormData()
    files.forEach(f => form.append('files', f))
    if (topicId) form.append('topicId', topicId)
    return write<UploadResult>('/library/upload', { method: 'POST', headers: appHeader, body: form })
  },
  removeTopic: (t: string) => write<void>(`/library/${t}`, { method: 'DELETE', headers: appHeader }),
  search: (q: string, signal?: AbortSignal) => send<SearchHit[]>(`/search?q=${encodeURIComponent(q)}`, { signal }),
  stats: () => get<Stats>(urls.stats()),
  notes: () => get<NoteItem[]>(urls.notes),
  review: (t: string) => send<ReviewQuestion[]>(`/topics/${t}/review`, {}),
  /** Ghi kết quả ôn một câu (ôn tập ngắt quãng). Không xóa bộ nhớ đệm: không ảnh hưởng tiến độ. */
  answerReview: (t: string, q: string, correct: boolean) => send<{ box: number; due: string }>(`/topics/${t}/review/${q}`, json('POST', { correct, today: localDate() })),
  reviewSummary: () => send<ReviewSummary[]>(`/review/summary?today=${localDate()}`, {}),
  comments: (t: string, d: number) => send<Comment[]>(`/topics/${t}/days/${d}/comments`, {}),
  addComment: (t: string, d: number, body: string) => send<Comment>(`/topics/${t}/days/${d}/comments`, json('POST', { body })),
  deleteComment: (id: number) => send<void>(`/comments/${id}`, json('DELETE')),
  aiStatus: () => get<AiStatus>('/ai/status'),
  ask: (topicId: string, day: number, selection: string, mode: AskMode, question = '') =>
    send<{ answer: string }>('/ai/ask', json('POST', { topicId, day, selection, mode, question })),
  grade: (topicId: string, day: number, answer: string) => send<AiGrade>('/ai/grade', json('POST', { topicId, day, answer })),
  draftCard: (topicId: string, day: number, selection: string) => send<{ front: string; back: string }>('/ai/card', json('POST', { topicId, day, selection })),

  cards: () => send<CardList>(`/cards?today=${localDate()}`, {}),
  cardSummary: () => send<{ due: number; total: number }>(`/cards/summary?today=${localDate()}`, {}),
  addCard: (topicId: string, day: number, front: string, back: string) => send<CardItem>('/cards', json('POST', { topicId, day, front, back, today: localDate() })),
  reviewCard: (id: number, correct: boolean) => send<{ box: number; due: string }>(`/cards/${id}/review`, json('POST', { correct, today: localDate() })),
  deleteCard: (id: number) => send<void>(`/cards/${id}`, json('DELETE')),

  highlights: (t: string, d: number) => send<HighlightMark[]>(`/topics/${t}/days/${d}/highlights`, {}),
  addHighlight: (t: string, d: number, quote: string, occurrence: number, color: HighlightColor) => send<HighlightMark>(`/topics/${t}/days/${d}/highlights`, json('POST', { quote, occurrence, color })),
  deleteHighlight: (id: number) => send<void>(`/highlights/${id}`, json('DELETE')),
  allHighlights: () => send<HighlightItem[]>('/highlights', {}),

  mockOptions: (t: string) => send<MockOptions>(`/topics/${t}/mock`, {}),
  mockStart: (t: string, weeks: number[], count: number) => send<MockStart>(`/topics/${t}/mock/start`, json('POST', { weeks, count })),
  mockSubmit: (t: string, body: { seed: number; weeks: number[]; count: number; answers: Record<string, number>; seconds: number }) =>
    send<MockResult>(`/topics/${t}/mock/submit`, json('POST', { ...body, today: localDate() })),
  mistakes: () => send<Mistake[]>('/mistakes', {}),

  backupUrl: '/api/backup',
  restore: (data: unknown) => write<{ rows: number }>('/backup', json('POST', data)),
  resetTopic: (t: string) => write<void>(`/topics/${t}/progress`, { method: 'DELETE', headers: appHeader }),
  leaderboard: () => send<LeaderEntry[]>(`/leaderboard?offset=${new Date().getTimezoneOffset()}`, {}),

  me: () => send<AuthState>('/auth/me', {}),
  login: (username: string, password: string, remember: boolean) => send<User>('/auth/login', json('POST', { username, password, remember })),
  register: (username: string, displayName: string, password: string) => send<User>('/auth/register', json('POST', { username, displayName, password })),
  logout: () => send<void>('/auth/logout', json('POST')),
  updateProfile: (displayName: string) => send<User>('/auth/profile', json('PUT', { displayName })),
  changePassword: (current: string, next: string) => send<User>('/auth/password', json('PUT', { current, next })),
  deleteAccount: (password: string) => send<void>('/auth/account', json('DELETE', { password })),
}

export const nodePath = (topic: string, n: Node) => n.type === 'day' ? `/t/${topic}/day/${n.day}` : `/t/${topic}/quiz/${n.id}`
/** Đường dẫn theo id chặng (day-3, week-1...). */
export const refPath = (topic: string, ref: string) => ref.startsWith('day-') ? `/t/${topic}/day/${ref.slice(4)}` : `/t/${topic}/quiz/${ref}`
