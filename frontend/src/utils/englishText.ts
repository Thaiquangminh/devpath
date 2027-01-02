/** Chuẩn hóa chữ người học gõ để so đáp án điền. Phải cho cùng kết quả với EnglishText.Normalize ở server. */
export const normalizeAnswer = (text: string) =>
  text.trim().toLowerCase().replace(/[\u2019\u2018`]/g, "'").replace(/\s+/g, ' ').replace(/[.!?,; ]+$/, '')

export function isAccepted(typed: string, answers: readonly string[]) {
  const t = normalizeAnswer(typed)
  return t.length > 0 && answers.some(a => normalizeAnswer(a) === t)
}

/** Số từ của một đoạn người học gõ. */
export const countWords = (s: string) => s.trim() ? s.trim().split(/\s+/).length : 0
