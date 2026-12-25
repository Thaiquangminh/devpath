/* Tìm chỗ cần tô sáng trong bài. Không đụng tới DOM: nhận các mẩu chữ theo thứ tự, trả về đoạn cần tô trong từng mẩu. */

export const collapse = (s: string) => s.replace(/\s+/g, ' ').trim()

/** Chữ cả bài đã gộp khoảng trắng, kèm mỗi ký tự lấy từ mẩu nào, vị trí nào. */
export interface TextMap { text: string; chunk: number[]; offset: number[] }

export function mapChunks(chunks: string[]): TextMap {
  const chars: string[] = []
  const chunk: number[] = []
  const offset: number[] = []
  let space = true   // đầu bài hoặc vừa có khoảng trắng: bỏ khoảng trắng tiếp theo
  chunks.forEach((value, c) => {
    for (let i = 0; i < value.length; i++) {
      const blank = /\s/.test(value[i])
      if (blank && space) continue
      chars.push(blank ? ' ' : value[i])
      chunk.push(c)
      offset.push(i)
      space = blank
    }
  })
  return { text: chars.join(''), chunk, offset }
}

/** Vị trí của lần xuất hiện thứ `occurrence` (tính từ 0, đếm cả chỗ chồng nhau) của `quote`; không có thì -1. */
export function nthIndex(text: string, quote: string, occurrence: number) {
  if (!quote) return -1
  let at = -1
  for (let k = 0; k <= occurrence; k++) {
    at = text.indexOf(quote, at + 1)
    if (at < 0) return -1
  }
  return at
}

export interface Segment { chunk: number; from: number; to: number; id: number }

/** Các đoạn cần tô, theo thứ tự trong bài, không chồng nhau. Hai chỗ tô đè lên nhau thì chỗ tô sau nằm trên. */
export function segments(chunks: string[], marks: { id: number; quote: string; occurrence: number }[]): Segment[] {
  if (!marks.length) return []
  const map = mapChunks(chunks)
  const owner = new Array<number | undefined>(map.text.length)
  for (const m of marks) {
    const quote = collapse(m.quote)
    const start = nthIndex(map.text, quote, m.occurrence)
    if (start >= 0) owner.fill(m.id, start, start + quote.length)
  }
  const out: Segment[] = []
  for (let i = 0; i < owner.length; i++) {
    const id = owner[i]
    if (id === undefined) continue
    const last = out[out.length - 1]
    if (last && i > 0 && owner[i - 1] === id && last.chunk === map.chunk[i]) last.to = map.offset[i] + 1
    else out.push({ chunk: map.chunk[i], from: map.offset[i], to: map.offset[i] + 1, id })
  }
  return out
}
