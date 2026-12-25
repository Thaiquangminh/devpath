/* Gọi API: bộ nhớ đệm, gộp yêu cầu trùng, xử lý lỗi, header chống CSRF. Không chứa kiểu dữ liệu nghiệp vụ. */

export class ApiError extends Error {
  status: number
  constructor(status: number, message: string) { super(message); this.status = status }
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

async function call(url: string, init: RequestInit): Promise<Response> {
  const res = await fetch('/api' + url, init)
  if (res.ok) return res
  if (res.status === 401 && !url.startsWith('/auth/')) onUnauthorized()
  const problem = await res.json().catch(() => null)
  throw new ApiError(res.status, problem?.detail ?? messages[res.status] ?? (problem?.errors ? 'Dữ liệu gửi lên không hợp lệ.' : `Lỗi máy chủ (${res.status})`))
}

export async function send<T>(url: string, init: RequestInit): Promise<T> {
  const res = await call(url, init)
  return res.status === 204 ? (undefined as T) : res.json()
}

/**
 * Nhận câu trả lời gửi dần: mỗi dòng một JSON `{text}`, kết thúc bằng `{done}` hoặc `{error}` (NdjsonExtensions ở server).
 * `onText` được gọi với toàn bộ chữ đã nhận. Đứt giữa chừng thì ném lỗi; phần đã nhận vẫn nằm ở lần gọi `onText` cuối.
 */
export async function sendStream(url: string, init: RequestInit, onText: (all: string) => void): Promise<string> {
  const res = await call(url, init)
  const reader = res.body!.getReader()
  const decoder = new TextDecoder()
  let rest = '', all = '', done = false
  const line = (raw: string) => {
    if (!raw.trim()) return
    const m = JSON.parse(raw) as { text?: string; error?: string; done?: boolean }
    if (m.error) throw new ApiError(502, m.error)
    if (m.text) { all += m.text; onText(all) }
    if (m.done) done = true
  }
  try {
    for (;;) {
      const { value, done: end } = await reader.read()
      const lines = (rest + (end ? decoder.decode() : decoder.decode(value, { stream: true }))).split('\n')
      rest = end ? '' : lines.pop()!
      lines.forEach(line)
      if (end) break
    }
  } catch (e) {
    void reader.cancel().catch(() => {})
    if (e instanceof ApiError || (e as Error).name === 'AbortError') throw e
    throw new ApiError(0, 'Mất kết nối giữa chừng. Hãy thử lại.')
  }
  if (!done) throw new ApiError(0, 'Mất kết nối giữa chừng. Hãy thử lại.')
  return all
}

// Nhớ dữ liệu đã tải để chuyển trang không phải chờ.
const cache = new Map<string, { text: string; data: unknown }>()

const pending = new Map<string, Promise<unknown>>()

// Vừa tải xong thì dùng lại kết quả trong vài giây: vào Thống kê không phải hỏi lại /stats mà thanh huy hiệu vừa hỏi
const recent = new Map<string, { at: number; request: Promise<unknown> }>()

const FRESH_MS = 2000

export const peek = <T>(key: string) => cache.get(key)?.data as T | undefined

/** Nhiều nơi cùng hỏi một địa chỉ thì chỉ gọi một lần; dữ liệu không đổi thì giữ nguyên đối tượng cũ để React khỏi vẽ lại. */
export function get<T>(url: string): Promise<T> {
  const fresh = recent.get(url)
  if (fresh && Date.now() - fresh.at < FRESH_MS) return fresh.request as Promise<T>
  let request = pending.get(url) as Promise<T> | undefined
  if (request) return request
  request = send<T>(url, {}).then(data => {
    // Trong lúc chờ đã có lệnh ghi hoặc đổi tài khoản: kết quả này cũ, trả cho nơi hỏi nhưng đừng nhớ lại
    if (pending.get(url) !== request) return data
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

/** Quên dữ liệu đã nhớ của vài địa chỉ (lần sau tải lại). */
export function forget(...urls: string[]) { for (const u of urls) { cache.delete(u); recent.delete(u); pending.delete(u); fetched.delete(u) } }

/** Xóa mọi dữ liệu đã nhớ (đổi tài khoản). */
export function resetCache() { cache.clear(); pending.clear(); fetched.clear(); recent.clear() }

export async function write<T>(url: string, init: RequestInit, stale?: string): Promise<T> {
  // stale: chỉ một mục bị cũ (ví dụ sửa ghi chú); không truyền thì xóa hết
  const clear = () => { if (stale) forget(stale); else resetCache() }
  clear()
  try { return await send<T>(url, init) }
  finally {
    clear()
    // Báo cho các phần luôn hiện (thanh bên) tải lại tiến độ
    if (!stale) dispatchEvent(new Event('devpath:changed'))
  }
}

// Mọi lệnh ghi đều gửi header này; server từ chối lệnh ghi thiếu nó (chống CSRF)
export const appHeader = { 'X-DevPath': '1' }

export const json = (method: string, body?: unknown): RequestInit =>
  ({ method, keepalive: method === 'PUT', headers: { ...appHeader, 'Content-Type': 'application/json' }, body: body === undefined ? undefined : JSON.stringify(body) })
