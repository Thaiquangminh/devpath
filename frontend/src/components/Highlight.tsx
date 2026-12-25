import { fold } from '@/utils/text'

/** Tô đậm các từ khớp (không phân biệt dấu). */
export function Highlight({ text, query }: { text: string; query: string }) {
  const terms = fold(query).split(/\s+/).filter(t => t.length > 0)
  if (!terms.length) return <>{text}</>
  const folded = fold(text)
  const marks = new Array<boolean>(text.length).fill(false)
  // Chỉ tô chỗ bắt đầu một từ, giống cách server tìm
  for (const t of terms) for (let i = folded.indexOf(t); i >= 0; i = folded.indexOf(t, i + 1))
    if (i === 0 || !/[\p{L}\p{N}]/u.test(folded[i - 1])) marks.fill(true, i, i + t.length)
  const parts: React.ReactNode[] = []
  for (let i = 0; i < text.length;) {
    let j = i
    while (j < text.length && marks[j] === marks[i]) j++
    parts.push(marks[i] ? <mark key={i}>{text.slice(i, j)}</mark> : text.slice(i, j))
    i = j
  }
  return <>{parts}</>
}
