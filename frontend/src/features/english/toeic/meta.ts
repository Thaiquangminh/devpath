import { ownNames, readOwn, removeOwn, writeOwn } from '../../../lib/own.ts'
import type { ToeicExam, ToeicGroup } from '@/api/english/toeic'
import type { Line } from '@/lib/voice'

/** Tên và cách làm từng Part. */
export const PARTS: Record<number, { name: string; hint: string }> = {
  1: { name: 'Mô tả tranh', hint: 'Nghe 4 câu mô tả bức ảnh, chọn câu đúng. Các câu chỉ đọc, không in.' },
  2: { name: 'Hỏi và đáp', hint: 'Nghe một câu hỏi và 3 câu đáp, chọn câu đáp phù hợp. Chỉ đọc, không in.' },
  3: { name: 'Hội thoại', hint: 'Nghe hội thoại hai hoặc ba người, trả lời 3 câu hỏi in sẵn.' },
  4: { name: 'Bài nói ngắn', hint: 'Nghe một người nói (thông báo, tin nhắn, giới thiệu…), trả lời 3 câu hỏi.' },
  5: { name: 'Hoàn thành câu', hint: 'Chọn từ hoặc cụm từ điền vào chỗ trống.' },
  6: { name: 'Hoàn thành đoạn văn', hint: 'Điền từ, cụm từ hoặc cả câu vào chỗ trống trong đoạn văn.' },
  7: { name: 'Đọc hiểu', hint: 'Đọc một, hai hoặc ba văn bản rồi trả lời câu hỏi.' },
}

export const LETTERS = 'ABCD'

export const SPEAKER: Record<string, string> = { M: 'Nam', W: 'Nữ', M2: 'Nam 2', W2: 'Nữ 2' }

export const modeName = (mode: string) =>
  mode === 'full' ? 'Thi đầy đủ' : mode === 'listening' ? 'Phần nghe' : mode === 'reading' ? 'Phần đọc' : `Part ${mode.slice(4)}: ${PARTS[+mode.slice(4)]?.name ?? ''}`

/** Giây để đọc trước câu hỏi (trước khi phát) và giây để chọn đáp án (sau khi phát), khi thi như thật. */
export const PREVIEW: Record<number, number> = { 1: 3, 2: 1, 3: 6, 4: 6 }

export const ANSWER: Record<number, number> = { 1: 5, 2: 5, 3: 24, 4: 24 }

/** Lời đọc của một nhóm câu nghe, theo trình tự đề thật: số câu, câu hỏi, rồi các lựa chọn (Part 1–2) hoặc lời thoại (Part 3–4). */
export function script(g: ToeicGroup): Line[] {
  const q = g.questions[0]
  if (g.part === 1) {
    const v = q.num % 2 ? 'W' : 'M'
    return [{ s: 'N', t: `Number ${q.num}.` }, ...q.options.map((o, i) => ({ s: v, t: `${LETTERS[i]}. ${o}` }))]
  }
  if (g.part === 2) {
    const [ask, reply] = q.num % 2 ? ['W', 'M'] : ['M', 'W']
    return [{ s: 'N', t: `Number ${q.num}.` }, { s: ask, t: q.text ?? '' }, ...q.options.map((o, i) => ({ s: reply, t: `${LETTERS[i]}. ${o}` }))]
  }
  return [...(g.intro ? [{ s: 'N', t: g.intro }] : []), ...(g.lines ?? [])]
}

/** Phần đọc chia trang: Part 5 mỗi trang 5 câu, Part 6–7 mỗi đoạn văn (hoặc bộ văn bản) một trang. */
export function readingPages(groups: ToeicGroup[]): ToeicGroup[][] {
  const pages: ToeicGroup[][] = []
  let five: ToeicGroup[] = []
  for (const g of groups) {
    if (g.part === 5) { five.push(g); if (five.length === 5) { pages.push(five); five = [] } }
    else { if (five.length) { pages.push(five); five = [] } pages.push([g]) }
  }
  if (five.length) pages.push(five)
  return pages
}

export const questionCount = (exam: ToeicExam) => exam.sections.reduce((n, s) => n + s.groups.reduce((m, g) => m + g.questions.length, 0), 0)

/* ===== Bài làm dở lưu trong trình duyệt ===== */

export interface Draft {
  token: string; answers: Record<number, number>; flags: number[]
  section: number; group: number; page: number
  /** Giây còn lại của phần đọc khi thi tính giờ; null khi chưa vào phần đọc hoặc luyện từng Part. */
  left: number | null
  elapsed: number; at: number
  /** Đang ở màn nghỉ giữa phần nghe và phần đọc. */
  pause?: boolean
}

const nameOf = (id: string, mode: string) => `toeic:${id}:${mode}`

export const loadDraft = (id: string, mode: string) => {
  const d = readOwn<Draft>(nameOf(id, mode))
  return d && typeof d.token === 'string' && d.answers && typeof d.answers === 'object' && Array.isArray(d.flags) ? d : null
}

export const saveDraft = (id: string, mode: string, d: Draft) => writeOwn(nameOf(id, mode), d)

export const clearDraft = (id: string, mode: string) => removeOwn(nameOf(id, mode))

/** Các bài đang làm dở của người đang đăng nhập, mới nhất trước. */
export function allDrafts(): { id: string; mode: string; draft: Draft }[] {
  return ownNames('toeic:').flatMap(name => {
    const [, id, mode] = name.split(':')
    const draft = loadDraft(id, mode)
    return draft ? [{ id, mode, draft }] : []
  }).sort((a, b) => b.draft.at - a.draft.at)
}

export const newToken = () => globalThis.crypto?.randomUUID?.() ?? `${Date.now().toString(36)}-${Math.random().toString(36).slice(2, 12)}`
