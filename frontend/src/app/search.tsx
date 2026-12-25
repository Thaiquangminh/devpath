import { useEffect, useRef, useState } from 'react'
import { useNavigate } from 'react-router-dom'
import { api, type SearchHit } from '../lib/api'
import { nextTheme, setPrefs, usePrefs } from '../lib/prefs'

/** Bỏ dấu từng ký tự, giữ nguyên độ dài (để tô chỗ khớp trên chuỗi gốc). Giống TextSearch.Fold ở server. */
export const fold = (s: string) => s.split('').map(c => c === 'đ' || c === 'Đ' ? 'd' : (c.normalize('NFD')[0] ?? c).toLowerCase()[0] ?? c).join('')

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

/** Kết quả tìm kiếm đã có, theo từ khóa. Xóa khi bài học hoặc tiến độ đổi (kết quả có cờ "chưa mở"). */
const found = new Map<string, SearchHit[]>()
export const clearSearch = () => found.clear()
addEventListener('devpath:changed', clearSearch)

interface Item { key: string; title: React.ReactNode; hint?: string; sub?: React.ReactNode; locked?: boolean; run: () => void }

export function SearchPalette({ open, onClose }: { open: boolean; onClose: () => void }) {
  const ref = useRef<HTMLDialogElement>(null)
  const [q, setQ] = useState('')
  const [hits, setHits] = useState<SearchHit[]>([])
  const [busy, setBusy] = useState(false)
  const [problem, setProblem] = useState('')
  const [at, setAt] = useState(0)
  const navigate = useNavigate()
  const prefs = usePrefs()

  useEffect(() => {
    const d = ref.current!
    if (open && !d.open) { d.showModal(); setQ(''); setHits([]); setAt(0) }
    if (!open && d.open) d.close()
  }, [open])

  // Gõ ngừng 90ms mới tìm; gõ tiếp thì hủy lượt tìm cũ
  useEffect(() => {
    setProblem('')
    if (q.trim().length < 2) { setHits([]); setBusy(false); return }
    const stop = new AbortController()
    setBusy(true)
    const key = q.trim()
    const cached = found.get(key)
    if (cached) { setHits(cached); setAt(0); setBusy(false); return }   // gõ lại từ đã tìm thì có ngay
    const timer = setTimeout(() => api.search(key, stop.signal)
      .then(h => { found.set(key, h); setHits(h); setAt(0) }).catch(e => { if (!stop.signal.aborted) { setHits([]); setProblem((e as Error).message) } }).finally(() => !stop.signal.aborted && setBusy(false)), 90)
    return () => { clearTimeout(timer); stop.abort() }
  }, [q])

  const go = (path: string) => () => { onClose(); navigate(path) }
  const commands: Item[] = [
    { key: 'home', title: 'Trang chủ: học tiếp', hint: 'g h', run: go('/') },
    { key: 'stats', title: 'Thống kê và chuỗi ngày học', hint: 'g s', run: go('/stats') },
    { key: 'notes', title: 'Ghi chú và bài đã đánh dấu', hint: 'g n', run: go('/notes') },
    { key: 'library', title: 'Thêm bài học', hint: 'g l', run: go('/library') },
    { key: 'settings', title: 'Cài đặt, sao lưu dữ liệu', run: go('/settings') },
    { key: 'theme', title: 'Đổi giao diện sáng/tối', hint: 'd', run: () => setPrefs({ theme: nextTheme(prefs.theme) }) },
  ]
  const query = q.trim()
  const items: Item[] = query.length < 2
    ? commands.filter(c => !query || fold(c.title as string).includes(fold(query)))
    : hits.map(h => ({
      key: `${h.topicId}/${h.day}`, locked: h.locked,
      title: <><Highlight text={`Ngày ${h.day}. ${h.title}`} query={query} />{h.locked && <small className="tag">Chưa mở</small>}</>,
      sub: <><b>{h.topicTitle}</b> · <Highlight text={h.snippet} query={query} /></>,
      run: h.locked ? () => {} : go(`/t/${h.topicId}/day/${h.day}`),
    }))

  function onKey(e: React.KeyboardEvent) {
    if (e.key === 'ArrowDown') { e.preventDefault(); setAt(a => Math.min(items.length - 1, a + 1)) }
    else if (e.key === 'ArrowUp') { e.preventDefault(); setAt(a => Math.max(0, a - 1)) }
    else if (e.key === 'Enter' && items[at]) { e.preventDefault(); items[at].run() }
  }
  useEffect(() => { document.getElementById(`hit-${at}`)?.scrollIntoView({ block: 'nearest' }) }, [at])

  return (
    <dialog ref={ref} className="palette" onClose={onClose} onClick={e => e.target === ref.current && onClose()} aria-label="Tìm kiếm">
      <div className="palette-in">
        <input autoFocus value={q} onChange={e => setQ(e.target.value)} onKeyDown={onKey} placeholder="Tìm bài học, hoặc gõ lệnh…"
          role="combobox" aria-expanded aria-controls="palette-list" aria-activedescendant={items[at] ? `hit-${at}` : undefined} spellCheck={false} />
        <ul id="palette-list" role="listbox">
          {items.map((it, i) => (
            <li key={it.key} id={`hit-${i}`} role="option" aria-selected={i === at} aria-disabled={it.locked}
              className={it.locked ? 'locked' : ''} onMouseMove={() => setAt(i)} onClick={it.run}>
              <span className="grow"><span className="t">{it.title}</span>{it.sub && <small>{it.sub}</small>}</span>
              {it.hint && <kbd>{it.hint}</kbd>}
            </li>
          ))}
          {problem && <li className="none" role="alert">Chưa tìm được: {problem}</li>}
          {query.length >= 2 && !busy && !problem && !hits.length && <li className="none">Không thấy bài nào có “{query}”.</li>}
        </ul>
        <p className="palette-foot"><span><kbd>↑</kbd><kbd>↓</kbd> chọn</span><span><kbd>Enter</kbd> mở</span><span><kbd>Esc</kbd> đóng</span>{busy && <span>Đang tìm…</span>}</p>
      </div>
    </dialog>
  )
}

export const shortcuts: [string, string][] = [
  ['Ctrl K  hoặc  /', 'Tìm kiếm, bảng lệnh'],
  ['?', 'Xem bảng phím tắt này'],
  ['g h · g s · g n · g l', 'Về trang chủ · Thống kê · Ghi chú · Thêm bài học'],
  ['d', 'Đổi giao diện sáng/tối'],
  ['←  →', 'Bài trước · bài tiếp theo (trong trang bài học)'],
  ['t', 'Chuyển Lý thuyết / Thực hành'],
  ['x', 'Tick xong phần đang xem'],
  ['b', 'Đánh dấu bài để xem lại'],
  ['1 – 4', 'Chọn đáp án khi làm test'],
  ['Enter', 'Câu tiếp theo / nộp bài khi làm test'],
]

export function ShortcutHelp({ open, onClose }: { open: boolean; onClose: () => void }) {
  const ref = useRef<HTMLDialogElement>(null)
  useEffect(() => {
    const d = ref.current!
    if (open && !d.open) d.showModal()
    if (!open && d.open) d.close()
  }, [open])
  return (
    <dialog ref={ref} className="sheet" onClose={onClose} onClick={e => e.target === ref.current && onClose()}>
      <h2>Phím tắt</h2>
      <table className="keys"><tbody>{shortcuts.map(([k, v]) => <tr key={k}><th><kbd>{k}</kbd></th><td>{v}</td></tr>)}</tbody></table>
      <button className="btn" onClick={onClose}>Đóng</button>
    </dialog>
  )
}
