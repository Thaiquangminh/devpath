import { usePrefs } from '@/lib/prefs'
import { useEffect, useRef, useState } from 'react'
import { type Deck, type DeckHit, type DeckSummary, vocabularyApi } from '@/api/english/vocabulary'
import { Speak } from '@/components/Speak'
import { toast } from '@/components/effects'
import { Bar, Loading } from '@/components/ui'
import { useLoad } from '@/hooks/useLoad'

const groupLabel = (g: string) => g.replace(/^TOEIC: /, '')

export function Decks({ onAdded }: { onAdded: () => void }) {
  const { data, error, reload } = useLoad(vocabularyApi.decks, [])
  const [open, setOpen] = useState('')
  const [deck, setDeck] = useState<Deck>()
  const openRef = useRef('')
  const [busy, setBusy] = useState('')
  const { enTrack } = usePrefs()
  const [q, setQ] = useState('')
  const [hits, setHits] = useState<DeckHit[]>()
  useEffect(() => {
    const find = q.trim()
    if (find.length < 2) { setHits(undefined); return }
    let stale = false
    const t = setTimeout(() => { vocabularyApi.search(find).then(r => { if (!stale) setHits(r) }, () => { if (!stale) setHits([]) }) }, 250)
    return () => { stale = true; clearTimeout(t) }
  }, [q])
  const [group, setGroup] = useState(() => { try { return sessionStorage.getItem('devpath:deck-group') ?? '' } catch { return '' } })
  if (error) return <p className="callout bad">{error.message}</p>
  if (!data) return <Loading />
  // Các nhóm theo thứ tự trong file; mặc định mở nhóm TOEIC đầu tiên
  const groups = [...new Set(data.map(d => d.group))]
  const current = groups.includes(group) ? group : groups.find(g => enTrack === 'ielts' ? g.includes('IELTS') : g.startsWith('TOEIC')) ?? groups[0]
  const shown = data.filter(d => d.group === current)
  const choose = (g: string) => { setGroup(g); setOpen(''); openRef.current = ''; try { sessionStorage.setItem('devpath:deck-group', g) } catch { /* bỏ qua */ } }
  const toeicWords = data.filter(d => d.group.startsWith('TOEIC')).reduce((n, d) => n + d.words, 0)
  /** Bấm nhanh qua bộ khác thì kết quả của bộ cũ về muộn bị bỏ qua. */
  async function loadDeck(id: string) { if (openRef.current !== id) return; const d = await vocabularyApi.deck(id); if (openRef.current === id) setDeck(d) }
  async function toggle(d: DeckSummary) {
    if (open === d.id) { setOpen(''); openRef.current = ''; return }
    setOpen(d.id); openRef.current = d.id; setDeck(undefined)
    try { await loadDeck(d.id) }
    catch (e) { toast('Chưa mở được bộ từ', (e as Error).message, '⚠️'); if (openRef.current === d.id) { setOpen(''); openRef.current = '' } }
  }
  async function addAll(d: DeckSummary) {
    setBusy(d.id)
    try { const r = await vocabularyApi.addDeck(d.id); toast(`Đã thêm ${r.added} từ`, d.title, '📚'); reload(); onAdded(); await loadDeck(d.id) }
    catch (e) { toast('Chưa thêm được', (e as Error).message, '⚠️') }
    finally { setBusy('') }
  }
  async function addOne(id: string, w: Deck['words'][number]) {
    setBusy(w.word)
    try { await vocabularyApi.add({ word: w.word, pos: w.pos, meaning: w.meaning, example: w.example, source: 'deck' }); reload(); onAdded(); await loadDeck(id) }
    catch (e) { toast('Chưa thêm được', (e as Error).message, '⚠️') }
    finally { setBusy('') }
  }
  async function addHit(h: DeckHit) {
    try {
      await vocabularyApi.add({ word: h.word, pos: h.pos, meaning: h.meaning, example: h.example, source: 'deck' })
      setHits(list => list?.map(x => x.word === h.word ? { ...x, added: true } : x)); reload(); onAdded()
    } catch (e) { toast('Chưa thêm được', (e as Error).message, '⚠️') }
  }
  const search = (
    <div className="toolbar">
      <input className="input grow" type="search" value={q} onChange={e => setQ(e.target.value)} placeholder={`Tìm trong ${data.reduce((n, d) => n + d.words, 0)} từ, tiếng Anh hoặc tiếng Việt…`} aria-label="Tìm trong mọi bộ từ" />
    </div>
  )
  if (q.trim().length >= 2) return (
    <>
      {search}
      {!hits ? <div className="skeleton" /> : !hits.length ? <p className="muted">Không có từ nào khớp “{q.trim()}”.</p> : (
        <section className="card"><ul className="plain deck-words">
          {hits.map(w => (
            <li key={w.word} className="row">
              <span className="grow"><b>{w.word}</b> <small className="muted">({w.pos})</small> {w.meaning}<br /><small className="muted">“{w.example}” · {w.deck}</small></span>
              <Speak text={w.word} />
              {w.added ? <small className="good-text">✓</small> : <button className="chip" onClick={() => addHit(w)}>Thêm</button>}
            </li>
          ))}
        </ul></section>
      )}
    </>
  )
  return (
    <>
      {search}
      <div className="deck-groups">
        <p className="muted small">{enTrack === 'toeic' && toeicWords ? `${toeicWords} từ TOEIC chia theo ${data.filter(d => d.group.startsWith('TOEIC')).length} chủ đề quen thuộc của đề thi, cùng các bộ từ giao tiếp. ` : ''}Chọn nhóm, thêm cả bộ hoặc từng từ để ôn theo lịch.</p>
        <div className="chips scroll" role="tablist" aria-label="Nhóm bộ từ">
          {groups.map(g => {
            const ds = data.filter(d => d.group === g)
            return <button key={g} role="tab" aria-selected={g === current} className={`chip ${g === current ? 'on' : ''}`} onClick={() => choose(g)}>
              {groupLabel(g)}<small>{ds.reduce((n, d) => n + d.added, 0)}/{ds.reduce((n, d) => n + d.words, 0)}</small></button>
          })}
        </div>
      </div>
      <div className="deck-grid">
      {shown.map(d => (
        <article key={d.id} className={`card ${open === d.id ? 'open' : ''}`}>
          <div className="row">
            <div className="grow">
              <h3>{d.title} <small className="muted">{d.level}</small></h3>
              <p className="muted">{d.description}</p>
              <span className="progress wide"><Bar value={d.words ? d.added / d.words : 0} /><small>{d.added}/{d.words} từ</small></span>
            </div>
            <div className="deck-actions">
              <button className="btn" disabled={busy === d.id || d.added === d.words} onClick={() => addAll(d)}>{d.added === d.words ? 'Đã thêm đủ' : 'Thêm cả bộ'}</button>
              <button className="btn ghost" onClick={() => toggle(d)} aria-expanded={open === d.id}>{open === d.id ? 'Ẩn' : 'Xem từ'}</button>
            </div>
          </div>
          {open === d.id && (deck ? (
            <ul className="plain deck-words">
              {deck.words.map(w => (
                <li key={w.word} className="row">
                  <span className="grow"><b>{w.word}</b> <small className="muted">({w.pos})</small> {w.meaning}<br /><small className="muted">“{w.example}”</small></span>
                  <Speak text={w.word} />
                  {w.added ? <small className="good-text">✓</small> : <button className="chip" disabled={busy === w.word} onClick={() => addOne(d.id, w)}>Thêm</button>}
                </li>
              ))}
            </ul>
          ) : <div className="skeleton" />)}
        </article>
      ))}
      </div>
    </>
  )
}
