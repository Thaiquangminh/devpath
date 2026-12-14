export type Status = 'locked' | 'open' | 'done'
export interface Node { id: string; type: 'day' | 'week' | 'big' | 'final'; week: number; day: number | null; title: string; status: Status; theoryDone: boolean; practiceDone: boolean }
export interface TopicSummary { id: string; title: string; description: string; status: 'ready' | 'soon'; total: number; done: number; weeks: number; next: Node | null }
export interface Week { number: number; title: string; focus: string; nodes: Node[] }
export interface TopicDetail { id: string; title: string; description: string; weeks: Week[]; best: Record<string, number> }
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
export interface LibraryTopic { id: string; title: string; status: string; weeks: number; days: number; single: boolean }
export interface UploadResult { topicId: string; title: string; added: number; updated: number; unchanged: number; weeks: number; days: number; existed: boolean }

export class ApiError extends Error {
  constructor(public status: number, message: string) { super(message) }
}

async function send<T>(url: string, init: RequestInit): Promise<T> {
  const res = await fetch('/api' + url, init)
  if (!res.ok) {
    const problem = await res.json().catch(() => null)
    throw new ApiError(res.status, problem?.detail ?? (res.status === 413 ? 'File quá lớn (tối đa 20 MB).' : `Lỗi máy chủ (${res.status})`))
  }
  return res.status === 204 ? (undefined as T) : res.json()
}

// Nhớ dữ liệu đã tải để chuyển trang không phải chờ.
const cache = new Map<string, { text: string; data: unknown }>()
const pending = new Map<string, Promise<unknown>>()
export const peek = <T>(key: string) => cache.get(key)?.data as T | undefined

/** Nhiều nơi cùng hỏi một địa chỉ thì chỉ gọi một lần; dữ liệu không đổi thì giữ nguyên đối tượng cũ để React khỏi vẽ lại. */
function get<T>(url: string): Promise<T> {
  let request = pending.get(url) as Promise<T> | undefined
  if (request) return request
  request = send<T>(url, {}).then(data => {
    const text = JSON.stringify(data)
    const old = cache.get(url)
    if (old?.text === text) return old.data as T
    cache.set(url, { text, data })
    return data
  }).finally(() => { if (pending.get(url) === request) pending.delete(url) })
  pending.set(url, request)
  return request
}

const fetched = new Map<string, number>()
/** Tải trước khi người dùng rê chuột vào link. */
export function prefetch(url: string) {
  if (Date.now() - (fetched.get(url) ?? 0) < 10000) return
  fetched.set(url, Date.now())
  get(url).catch(() => {})
}

async function write<T>(url: string, init: RequestInit, stale?: string): Promise<T> {
  // stale: chỉ một mục bị cũ (ví dụ sửa ghi chú); không truyền thì xóa hết
  const clear = () => { if (stale) cache.delete(stale); else cache.clear(); pending.clear(); fetched.clear() }
  clear()
  try { return await send<T>(url, init) } finally { clear() }
}

const json = (method: string, body: unknown): RequestInit =>
  ({ method, keepalive: method === 'PUT', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(body) })
const appHeader = { 'X-DevPath': '1' }

export const urls = {
  topics: '/topics',
  topic: (t: string) => `/topics/${t}`,
  day: (t: string, d: string) => `/topics/${t}/days/${d}`,
  library: '/library',
}

export const api = {
  topics: () => get<TopicSummary[]>(urls.topics),
  topic: (t: string) => get<TopicDetail>(urls.topic(t)),
  day: (t: string, d: string) => get<DayResponse>(urls.day(t, d)),
  saveProgress: (t: string, d: number, body: { theory?: boolean; practice?: boolean; note?: string }) =>
    write<void>(`/topics/${t}/days/${d}/progress`, json('PUT', body), body.theory === undefined && body.practice === undefined ? urls.day(t, String(d)) : undefined),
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
}

export const nodePath = (topic: string, n: Node) => n.type === 'day' ? `/t/${topic}/day/${n.day}` : `/t/${topic}/quiz/${n.id}`
