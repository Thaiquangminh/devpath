import { collapse, mapChunks, segments } from './highlight'
import type { HighlightMark } from '@/api/highlights'

/** Các nút chữ của bài, bỏ qua nút "Chép" của khối code. */
function textNodes(root: HTMLElement) {
  const walker = document.createTreeWalker(root, NodeFilter.SHOW_TEXT, {
    acceptNode: n => (n.parentElement?.closest('button') ? NodeFilter.FILTER_REJECT : NodeFilter.FILTER_ACCEPT),
  })
  const nodes: Text[] = []
  for (let n = walker.nextNode() as Text | null; n; n = walker.nextNode() as Text | null) nodes.push(n)
  return nodes
}

function clearMarks(root: HTMLElement) {
  root.querySelectorAll('mark.hl').forEach(m => {
    const parent = m.parentNode
    if (!parent) return
    while (m.firstChild) parent.insertBefore(m.firstChild, m)
    parent.removeChild(m)
    parent.normalize()
  })
}

/** Vẽ lại mọi highlight lên bài đang hiển thị. */
export function applyHighlights(root: HTMLElement, marks: HighlightMark[]) {
  clearMarks(root)
  const nodes = textNodes(root)
  const color = new Map(marks.map(m => [m.id, m.color]))
  // Tô từ cuối lên đầu: cắt một nút chữ không làm lệch vị trí phần đứng trước nó
  for (const seg of segments(nodes.map(n => n.data), marks).reverse()) {
    const range = document.createRange()
    range.setStart(nodes[seg.chunk], seg.from)
    range.setEnd(nodes[seg.chunk], seg.to)
    const mark = document.createElement('mark')
    mark.className = `hl hl-${color.get(seg.id)}`
    mark.dataset.id = String(seg.id)
    range.surroundContents(mark)
  }
}

/** Đoạn đang bôi đen trong `root`: chữ (đã gộp khoảng trắng), thứ tự lần xuất hiện, và vị trí hiển thị. */
export function readSelection(root: HTMLElement) {
  const sel = getSelection()
  if (!sel || sel.rangeCount === 0 || sel.isCollapsed) return null
  const range = sel.getRangeAt(0)
  if (!root.contains(range.commonAncestorContainer)) return null
  const quote = collapse(sel.toString())
  if (quote.length < 2) return null
  const nodes = textNodes(root)
  const map = mapChunks(nodes.map(n => n.data))
  let first = -1
  for (let i = 0; i < map.chunk.length; i++) {
    if (range.comparePoint(nodes[map.chunk[i]], map.offset[i]) === 0) { first = i; break }
  }
  let occurrence = -1
  if (first >= 0) {
    const at = map.text.indexOf(quote, first)
    if (at >= 0) { occurrence = 0; for (let p = map.text.indexOf(quote); p >= 0 && p < at; p = map.text.indexOf(quote, p + 1)) occurrence++ }
  }
  const rect = range.getBoundingClientRect()
  return { quote, occurrence, rect }
}
