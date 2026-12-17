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
export interface AuthState { user: User | null; hasUsers: boolean }
export interface Badge { id: string; icon: string; title: string; description: string; earned: boolean; progress: number; target: number }
export interface LeaderEntry { rank: number; displayName: string; week: number; streak: number; activeDays: number; isMe: boolean }
export interface UploadResult { topicId: string; title: string; added: number; updated: number; unchanged: number; weeks: number; days: number; existed: boolean }

export class ApiError extends Error {
  constructor(public status: number, message: string) { super(message) }
}

/** Gọi khi server trả 401 (phiên hết hạn, bị đăng xuất ở nơi khác): giao diện quay về màn đăng nhập. */
let onUnauthorized = () => {}
export const setUnauthorizedHandler = (fn: () => void) => { onUnauthorized = fn }

/** Ngày hôm nay theo giờ máy người dùng, dạng yyyy-MM-dd. */
export const localDate = (d = new Date()) => `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}-${String(d.getDate()).padStart(2, '0')}`

const messages: Record<number, string> = {
  403: 'Bạn không có quyền làm việc này.',
  413: 'File quá lớn (tối đa 20 MB).',
  429: 'Thử quá nhiều lần. Hãy đợi một phút rồi thử lại.',
}

async function send<T>(url: string, init: RequestInit): Promise<T> {
  const res = await fetch('/api' + url, init)
  if (!res.ok) {
    if (res.status === 401 && !url.startsWith('/auth/')) onUnauthorized()
    const problem = await res.json().catch(() => null)
    throw new ApiError(res.status, problem?.detail ?? messages[res.status] ?? (problem?.errors ? 'Dữ liệu gửi lên không hợp lệ.' : `Lỗi máy chủ (${res.status})`))
  }
  return res.status === 204 ? (undefined as T) : res.json()
}

// Nhớ dữ liệu đã tải để chuyển trang không phải chờ.
const cache = new Map<string, { text: string; data: unknown }>()
const pending = new Map<string, Promise<unknown>>()
// Vừa tải xong thì dùng lại kết quả trong vài giây: vào Thống kê không phải hỏi lại /stats mà thanh huy hiệu vừa hỏi
const recent = new Map<string, { at: number; request: Promise<unknown> }>()
const FRESH_MS = 2000
export const peek = <T>(key: string) => cache.get(key)?.data as T | undefined

/** Nhiều nơi cùng hỏi một địa chỉ thì chỉ gọi một lần; dữ liệu không đổi thì giữ nguyên đối tượng cũ để React khỏi vẽ lại. */
function get<T>(url: string): Promise<T> {
  const fresh = recent.get(url)
  if (fresh && Date.now() - fresh.at < FRESH_MS) return fresh.request as Promise<T>
  let request = pending.get(url) as Promise<T> | undefined
  if (request) return request
  request = send<T>(url, {}).then(data => {
    recent.set(url, { at: Date.now(), request: Promise.resolve(data) })
    const text = JSON.stringify(data)
    const old = cache.get(url)
    if (old?.text === text) { recent.set(url, { at: Date.now(), request: Promise.resolve(old.data) }); return old.data as T }
    cache.set(url, { text, data })
    recent.set(url, { at: Date.now(), request: Promise.resolve(data) })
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

/** Xóa mọi dữ liệu đã nhớ (đổi tài khoản). */
export function resetCache() { cache.clear(); pending.clear(); fetched.clear(); recent.clear() }

async function write<T>(url: string, init: RequestInit, stale?: string): Promise<T> {
  // stale: chỉ một mục bị cũ (ví dụ sửa ghi chú); không truyền thì xóa hết
  const clear = () => { if (stale) { cache.delete(stale); recent.delete(stale) } else resetCache() }
  clear()
  try { return await send<T>(url, init) }
  finally {
    clear()
    // Báo cho các phần luôn hiện (thanh bên) tải lại tiến độ
    if (!stale) dispatchEvent(new Event('devpath:changed'))
  }
}

// Mọi lệnh ghi đều gửi header này; server từ chối lệnh ghi thiếu nó (chống CSRF)
const appHeader = { 'X-DevPath': '1' }
const json = (method: string, body?: unknown): RequestInit =>
  ({ method, keepalive: method === 'PUT', headers: { ...appHeader, 'Content-Type': 'application/json' }, body: body === undefined ? undefined : JSON.stringify(body) })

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
      .finally(() => { for (const u of [urls.notes, urls.stats()]) { cache.delete(u); recent.delete(u) } }),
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
