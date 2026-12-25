import { useCallback, useEffect, useRef, useState } from 'react'
import { api, type AiGrade, type AskMode, type HighlightColor, type HighlightMark } from '../../lib/api'
import { toast } from '../../components/effects'
import { Html, render } from '../../components/markdown'
import { collapse, mapChunks, segments } from '../../lib/highlight'
import { readOwn, removeOwn, writeOwn } from '../../lib/own'

/* ===== Tô sáng đoạn chữ trong bài ===== */

export const colors: { id: HighlightColor; name: string }[] = [
  { id: 'yellow', name: 'Vàng' }, { id: 'green', name: 'Xanh lá' }, { id: 'blue', name: 'Xanh dương' }, { id: 'pink', name: 'Hồng' },
]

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
function readSelection(root: HTMLElement) {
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

type Panel = { kind: 'ask' | 'card'; quote: string } | null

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
      const added = await api.addHighlight(topic, day, sel.quote, sel.occurrence, color)
      onMarks([...marks.filter(m => m.id !== added.id), added])
      getSelection()?.removeAllRanges()
      setSel(null)
    } catch (e) { toast('Chưa tô được', (e as Error).message, '⚠️') }
  }

  async function remove(id: number) {
    setEditing(null)
    try { await api.deleteHighlight(id); onMarks(marks.filter(m => m.id !== id)) }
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

/** Khung trượt (dưới màn hình trên điện thoại, bên phải trên máy tính) để hỏi Claude hoặc soạn thẻ. */
function StudyPanel({ panel, topic, day, aiEnabled, onClose }: { panel: NonNullable<Panel>; topic: string; day: number; aiEnabled: boolean; onClose: () => void }) {
  return (
    <div className="sheet" role="dialog" aria-label={panel.kind === 'ask' ? 'Hỏi Claude' : 'Tạo thẻ ghi nhớ'}>
      <div className="sheet-head">
        <b>{panel.kind === 'ask' ? 'Hỏi Claude về đoạn này' : 'Tạo thẻ ghi nhớ'}</b>
        <button className="icon-btn" onClick={onClose} aria-label="Đóng">✕</button>
      </div>
      <blockquote className="sheet-quote">{panel.quote.length > 280 ? `${panel.quote.slice(0, 280)}…` : panel.quote}</blockquote>
      {panel.kind === 'ask' ? <AskBox topic={topic} day={day} quote={panel.quote} enabled={aiEnabled} /> : <CardBox topic={topic} day={day} quote={panel.quote} enabled={aiEnabled} onDone={onClose} />}
    </div>
  )
}

const presets: [AskMode, string][] = [['simpler', 'Giải thích đơn giản hơn'], ['example', 'Cho ví dụ khác'], ['explain', 'Nghĩa là gì?']]

function AskBox({ topic, day, quote, enabled }: { topic: string; day: number; quote: string; enabled: boolean }) {
  const [answer, setAnswer] = useState('')
  const [busy, setBusy] = useState(false)
  const [error, setError] = useState('')
  const [question, setQuestion] = useState('')
  if (!enabled) return <NoAi />

  async function ask(mode: AskMode) {
    if (busy) return
    if (mode === 'custom' && !question.trim()) return
    setBusy(true); setError('')
    try { setAnswer((await api.ask(topic, day, quote, mode, question)).answer) }
    catch (e) { setError((e as Error).message) }
    finally { setBusy(false) }
  }
  return (
    <>
      <div className="chips">{presets.map(([mode, name]) => <button key={mode} className="chip" disabled={busy} onClick={() => ask(mode)}>{name}</button>)}</div>
      <form className="ask-form" onSubmit={e => { e.preventDefault(); ask('custom') }}>
        <input className="input" value={question} maxLength={500} onChange={e => setQuestion(e.target.value)} placeholder="Hoặc hỏi điều khác về đoạn này…" aria-label="Câu hỏi của bạn" />
        <button className="btn" disabled={busy || !question.trim()}>Hỏi</button>
      </form>
      {busy && <p className="muted" role="status">Claude đang trả lời…</p>}
      {error && <p className="callout bad" role="alert">{error}</p>}
      {answer && !busy && <div className="answer-box fade"><Html html={render(answer).html} /></div>}
    </>
  )
}

function CardBox({ topic, day, quote, enabled, onDone }: { topic: string; day: number; quote: string; enabled: boolean; onDone: () => void }) {
  const [front, setFront] = useState('')
  const [back, setBack] = useState(quote.slice(0, 2000))
  const [busy, setBusy] = useState(false)
  const [error, setError] = useState('')

  async function draft() {
    setBusy(true); setError('')
    try { const d = await api.draftCard(topic, day, quote); setFront(d.front); setBack(d.back) }
    catch (e) { setError((e as Error).message) }
    finally { setBusy(false) }
  }
  async function save(e: React.FormEvent) {
    e.preventDefault()
    setBusy(true); setError('')
    try { await api.addCard(topic, day, front.trim(), back.trim()); toast('Đã thêm thẻ', 'Thẻ có mặt trong mục Thẻ ghi nhớ.', '🗂️'); onDone() }
    catch (err) { setError((err as Error).message); setBusy(false) }
  }
  return (
    <form className="card-form" onSubmit={save}>
      {enabled && <button type="button" className="chip" disabled={busy} onClick={draft}>✨ Để Claude soạn giúp</button>}
      <label>Mặt trước (câu hỏi)<textarea className="input" rows={2} maxLength={500} value={front} onChange={e => setFront(e.target.value)} placeholder="Ví dụ: Trust policy của role trả lời câu hỏi gì?" required /></label>
      <label>Mặt sau (câu trả lời)<textarea className="input" rows={4} maxLength={2000} value={back} onChange={e => setBack(e.target.value)} required /></label>
      {error && <p className="callout bad" role="alert">{error}</p>}
      <div className="actions"><button className="btn" disabled={busy || !front.trim() || !back.trim()}>Lưu thẻ</button></div>
    </form>
  )
}

const NoAi = () => (
  <p className="callout">Trợ lý AI chưa được bật. Quản trị viên cần đặt khóa API ở server (biến môi trường <code>Gemini__ApiKey</code> hoặc <code>Anthropic__ApiKey</code>). Bạn vẫn tô sáng và tạo thẻ thủ công được.</p>
)

/* ===== Chấm bài tự luận ===== */

export function Grader({ topic, day, enabled }: { topic: string; day: number; enabled: boolean }) {
  const key = `essay:${topic}/${day}`
  const [answer, setAnswer] = useState(() => readOwn<string>(key) ?? '')
  const [busy, setBusy] = useState(false)
  const [error, setError] = useState('')
  const [result, setResult] = useState<AiGrade>()

  const change = (v: string) => { setAnswer(v); if (v) writeOwn(key, v); else removeOwn(key) }
  async function grade() {
    setBusy(true); setError(''); setResult(undefined)
    try { setResult(await api.grade(topic, day, answer)) }
    catch (e) { setError((e as Error).message) }
    finally { setBusy(false) }
  }
  return (
    <section className="card grader">
      <h2>Chấm bài làm bằng Claude</h2>
      {!enabled ? <NoAi /> : <>
        <p className="muted">Dán bài làm của bạn. Claude so với đáp án mẫu và nói bạn còn thiếu gì, không chép lại đáp án.</p>
        <textarea className="input" rows={8} maxLength={6000} value={answer} onChange={e => change(e.target.value)} placeholder="Dán hoặc gõ bài làm ở đây…" aria-label="Bài làm của bạn" />
        <div className="actions">
          <button className="btn" disabled={busy || !answer.trim()} onClick={grade}>{busy ? 'Đang chấm…' : 'Chấm bài'}</button>
          <small className="muted">{answer.length}/6000</small>
        </div>
        {error && <p className="callout bad" role="alert">{error}</p>}
        {result && <GradeView r={result} />}
      </>}
    </section>
  )
}

function GradeView({ r }: { r: AiGrade }) {
  const tone = r.score === null ? '' : r.score >= 80 ? 'pass' : r.score >= 50 ? 'mid' : 'fail'
  return (
    <div className={`grade fade ${tone}`}>
      {r.score !== null && <div className="grade-head"><b>{r.score}</b><span>/100</span>{r.verdict && <em>{r.verdict}</em>}</div>}
      {r.good.length > 0 && <><h3>Làm tốt</h3><ul>{r.good.map((g, i) => <li key={i}>{g}</li>)}</ul></>}
      {r.missing.length > 0 && <><h3>Còn thiếu hoặc sai</h3><ul className="missing">{r.missing.map((g, i) => <li key={i}>{g}</li>)}</ul></>}
      {r.advice && <p className="callout">{r.advice}</p>}
    </div>
  )
}
