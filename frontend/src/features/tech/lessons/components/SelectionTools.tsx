import { useCallback, useEffect, useRef, useState } from 'react'
import { type Panel, StudyPanel } from './StudyPanel'
import { type HighlightColor, type HighlightMark, highlightsApi } from '@/api/highlights'
import { toast } from '@/components/effects'
import { colors } from '@/features/tech/lessons/highlightColors'
import { applyHighlights, readSelection } from '@/features/tech/lessons/highlightDom'

/**
 * Công cụ khi bôi đen chữ trong bài: tô sáng, hỏi Claude, tạo thẻ ghi nhớ.
 * `root` là khung chứa chữ bài (.prose của tab Lý thuyết).
 */
export function SelectionTools({ topic, day, rootRef, contentKey, aiEnabled, marks, onMarks }: {
  topic: string; day: number; contentKey: string; rootRef: React.RefObject<HTMLElement | null>; aiEnabled: boolean
  marks: HighlightMark[]; onMarks: (m: HighlightMark[]) => void
}) {
  const [sel, setSel] = useState<{ quote: string; occurrence: number; top: number; left: number } | null>(null)
  const [panel, setPanel] = useState<Panel>(null)
  const [editing, setEditing] = useState<{ id: number; top: number; left: number } | null>(null)
  const pointer = useRef(false)

  // Vẽ lại highlight mỗi khi danh sách đổi hoặc bài vẽ lại
  // Chỉ khi danh sách hoặc nội dung đổi: vẽ lại làm mất vùng đang bôi đen
  useEffect(() => {
    const root = rootRef.current
    if (root) applyHighlights(root, marks)
  }, [marks, contentKey, rootRef])

  const check = useCallback(() => {
    const root = rootRef.current
    if (!root || pointer.current) return
    const s = readSelection(root)
    if (!s) { setSel(null); return }
    setSel({ quote: s.quote, occurrence: s.occurrence, top: s.rect.top, left: s.rect.left + s.rect.width / 2 })
  }, [rootRef])

  useEffect(() => {
    let timer = 0
    const onChange = () => { clearTimeout(timer); timer = window.setTimeout(check, 220) }
    const down = () => { pointer.current = true }
    const up = () => { pointer.current = false; onChange() }
    document.addEventListener('selectionchange', onChange)
    document.addEventListener('pointerdown', down)
    document.addEventListener('pointerup', up)
    return () => {
      clearTimeout(timer)
      document.removeEventListener('selectionchange', onChange)
      document.removeEventListener('pointerdown', down)
      document.removeEventListener('pointerup', up)
    }
  }, [check])

  // Bấm vào đoạn đã tô để xóa
  useEffect(() => {
    const root = rootRef.current
    if (!root) return
    const onClick = (e: MouseEvent) => {
      const mark = (e.target as Element).closest?.('mark.hl') as HTMLElement | undefined
      if (!mark || !getSelection()?.isCollapsed) return
      const r = mark.getBoundingClientRect()
      setEditing({ id: Number(mark.dataset.id), top: r.top, left: r.left + r.width / 2 })
    }
    root.addEventListener('click', onClick)
    return () => root.removeEventListener('click', onClick)
  }, [rootRef, marks])

  async function highlight(color: HighlightColor) {
    if (!sel) return
    if (sel.occurrence < 0) { toast('Không tô được đoạn này', 'Hãy chọn đoạn chữ thường, không gồm khối code.', '⚠️'); return }
    try {
      const added = await highlightsApi.add(topic, day, sel.quote, sel.occurrence, color)
      onMarks([...marks.filter(m => m.id !== added.id), added])
      getSelection()?.removeAllRanges()
      setSel(null)
    } catch (e) { toast('Chưa tô được', (e as Error).message, '⚠️') }
  }

  async function remove(id: number) {
    setEditing(null)
    try { await highlightsApi.remove(id); onMarks(marks.filter(m => m.id !== id)) }
    catch (e) { toast('Chưa xóa được', (e as Error).message, '⚠️') }
  }

  const open = (kind: 'ask' | 'card') => {
    if (!sel) return
    setPanel({ kind, quote: sel.quote })
    getSelection()?.removeAllRanges()
    setSel(null)
  }

  const place = (p: { top: number; left: number }) => ({
    top: Math.max(8, p.top - 52), left: Math.min(Math.max(p.left, 150), innerWidth - 150),
  })

  return (
    <>
      {sel && !panel && (
        <div className="sel-tools" role="toolbar" aria-label="Công cụ cho đoạn đã chọn" style={place(sel)} onMouseDown={e => e.preventDefault()} onPointerDown={e => e.stopPropagation()}>
          <span className="sel-colors">
            {colors.map(c => <button key={c.id} className={`dot hl-${c.id}`} onClick={() => highlight(c.id)} title={`Tô ${c.name.toLowerCase()}`} aria-label={`Tô màu ${c.name.toLowerCase()}`} />)}
          </span>
          <button onClick={() => open('ask')}>Hỏi Claude</button>
          <button onClick={() => open('card')}>Tạo thẻ</button>
        </div>
      )}
      {editing && (
        <div className="sel-tools" style={place(editing)} onMouseDown={e => e.preventDefault()}>
          <button onClick={() => remove(editing.id)}>Bỏ tô</button>
          <button onClick={() => setEditing(null)} aria-label="Đóng">✕</button>
        </div>
      )}
      {panel && <StudyPanel panel={panel} topic={topic} day={day} aiEnabled={aiEnabled} onClose={() => setPanel(null)} />}
    </>
  )
}
