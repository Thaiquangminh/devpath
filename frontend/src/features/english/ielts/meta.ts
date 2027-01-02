import { ownNames, readOwn, removeOwn, writeOwn } from '../../../lib/own.ts'

const SHORT: Record<string, string> = { tfng: 'True/False/Not Given', matching: 'nối thông tin', choice: 'trắc nghiệm', gap: 'điền từ' }

export function modeName(mode: string): string {
  if (mode === 'listening') return 'Listening'
  if (mode === 'reading') return 'Reading'
  const [part, kind] = mode.split('-')
  const name = part.startsWith('l') ? `Listening Part ${part.slice(1)}` : `Reading Passage ${part.slice(1)}`
  return kind ? `${name}, ${SHORT[kind] ?? kind}` : name
}

export const bandText = (band: number) => band.toFixed(1)

/* ===== Bài làm dở lưu trong trình duyệt ===== */

export interface IeltsDraft { token: string; answers: Record<number, string>; played: string[]; elapsed: number; at: number; unsure?: number[] }

/* Câu người học đánh dấu "đang đoán" của một lần làm: chỉ dùng để xem lại trên máy này. */
export const saveUnsure = (attempt: number, unsure: number[]) => writeOwn(`ielts-unsure:${attempt}`, unsure)
export const loadUnsure = (attempt: number) => { const u = readOwn<unknown>(`ielts-unsure:${attempt}`); return Array.isArray(u) ? u as number[] : null }

const nameOf = (id: string, mode: string) => `ielts:${id}:${mode}`

export const loadDraft = (id: string, mode: string) => {
  const d = readOwn<IeltsDraft>(nameOf(id, mode))
  return d && typeof d.token === 'string' && d.answers && typeof d.answers === 'object' && Array.isArray(d.played) ? d : null
}

export const saveDraft = (id: string, mode: string, d: IeltsDraft) => writeOwn(nameOf(id, mode), d)

export const clearDraft = (id: string, mode: string) => removeOwn(nameOf(id, mode))

/** Các bài đang làm dở của người đang đăng nhập, mới nhất trước. */
export function allDrafts(): { id: string; mode: string; draft: IeltsDraft }[] {
  return ownNames('ielts:').flatMap(name => {
    const [, id, mode] = name.split(':')
    const draft = loadDraft(id, mode)
    return draft ? [{ id, mode, draft }] : []
  }).sort((a, b) => b.draft.at - a.draft.at)
}
