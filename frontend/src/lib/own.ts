/*
 * Dữ liệu nháp lưu trong trình duyệt, tách riêng theo từng tài khoản: hai người dùng chung một máy
 * không thấy bài làm dở của nhau. Tùy chọn hiển thị (prefs) và đồng hồ thì dùng chung theo máy.
 */

let owner = 0

const prefixOf = (id: number) => `devpath:u${id}:`

/** Nháp lưu trước khi tách theo tài khoản: tên khóa cũ → tên mới. */
function legacyName(key: string) {
  if (key.startsWith('devpath:toeic:') || key.startsWith('devpath:essay:') || key.startsWith('devpath:scroll:')) return key.slice('devpath:'.length)
  return null
}

/** Gọi khi biết ai đang đăng nhập (trước khi hiện app). Lần đầu thì nhận luôn các nháp cũ chưa có chủ. */
export function setOwner(id: number | null | undefined) {
  owner = id ?? 0
  if (!owner) return
  try {
    const keys = Array.from({ length: localStorage.length }, (_, i) => localStorage.key(i) ?? '')
    for (const key of keys) {
      // Id câu hỏi đã đổi cách đặt nên nháp test cũ không khớp đề nữa
      if (/^quiz:.+:\d+$/.test(key)) { localStorage.removeItem(key); continue }
      const name = legacyName(key)
      if (!name) continue
      const raw = localStorage.getItem(key)
      if (raw !== null && readOwn(name) === null) writeOwn(name, name.startsWith('essay:') ? raw : parse(raw))
      localStorage.removeItem(key)
    }
  } catch { /* trình duyệt chặn lưu trữ thì thôi */ }
}

function parse(raw: string | null): unknown {
  try { return JSON.parse(raw ?? 'null') } catch { return null }
}

/** null khi chưa có, dữ liệu hỏng, hoặc trình duyệt chặn lưu trữ. */
export function readOwn<T>(name: string): T | null {
  if (!owner) return null
  try { return parse(localStorage.getItem(prefixOf(owner) + name)) as T | null } catch { return null }
}

export function writeOwn(name: string, value: unknown) {
  if (!owner) return
  try { localStorage.setItem(prefixOf(owner) + name, JSON.stringify(value)) } catch { /* bộ nhớ đầy hoặc bị chặn: chỉ mất phần tự lưu */ }
}

export function removeOwn(name: string) {
  if (!owner) return
  try { localStorage.removeItem(prefixOf(owner) + name) } catch { /* bỏ qua */ }
}

/** Tên các mục của người đang đăng nhập bắt đầu bằng `start`. */
export function ownNames(start: string): string[] {
  if (!owner) return []
  const prefix = prefixOf(owner)
  const names: string[] = []
  try {
    for (let i = 0; i < localStorage.length; i++) {
      const key = localStorage.key(i)
      if (key?.startsWith(prefix + start)) names.push(key.slice(prefix.length))
    }
  } catch { /* bỏ qua */ }
  return names
}

/** Đáp án nháp còn dùng được với đề hiện tại: bỏ câu không còn trong đề và lựa chọn ngoài phạm vi. */
export function validAnswers(saved: unknown, questions: { id: string; options: readonly unknown[] }[]): Record<string, number> {
  const out: Record<string, number> = {}
  if (!saved || typeof saved !== 'object') return out
  for (const q of questions) {
    const v = (saved as Record<string, unknown>)[q.id]
    if (typeof v === 'number' && Number.isInteger(v) && v >= 0 && v < q.options.length) out[q.id] = v
  }
  return out
}
