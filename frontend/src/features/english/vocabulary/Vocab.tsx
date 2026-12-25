import { useEffect, useMemo, useRef, useState } from 'react'
import { Link, useSearchParams } from 'react-router-dom'
import { WordSheet } from './WordSheet'
import { aiApi } from '@/api/ai'
import { type Deck, type DeckSummary, type Vocab, vocabularyApi } from '@/api/english/vocabulary'
import { Speak } from '@/components/Speak'
import { toast } from '@/components/effects'
import { Bar, Empty, Failed, Icon, Loading, Page, Result, toneOf } from '@/components/ui'
import { useKeys } from '@/hooks/useKeys'
import { useLoad } from '@/hooks/useLoad'
import { useTitle } from '@/hooks/useTitle'
import { answered } from '@/lib/feedback'
import { localDate } from '@/lib/http'
import { speak } from '@/lib/voice'
import { shuffle } from '@/utils/random'

const tabs = [['mine', 'Từ của tôi'], ['decks', 'Bộ từ có sẵn'], ['quiz', 'Kiểm tra']] as const

type Tab = typeof tabs[number][0]

/** Số từ hiện mỗi lượt: danh sách có thể tới 3000 từ, vẽ hết một lần thì máy yếu bị khựng. */
const PAGE = 60

export default function VocabPage() {
  useTitle('Từ vựng')
  const [params, setParams] = useSearchParams()
  const [tab, setTab] = useState<Tab>('mine')
  const { data, error, reload } = useLoad(vocabularyApi.list, [])
  const { data: ai } = useLoad(aiApi.status, [])
  const [session, setSession] = useState<Vocab[]>()
  // Thêm bộ từ hay làm kiểm tra xong thì danh sách cũ đi; tải lại khi chuyển tab để khỏi nháy trang
  const dirty = useRef(false)
  const markDirty = () => { dirty.current = true }
  const pick = (t: Tab) => { setTab(t); if (dirty.current) { dirty.current = false; reload() } }
  useEffect(() => { if (params.get('review') && data) { const due = data.words.filter(w => w.due <= localDate()); if (due.length) setSession(due); setParams({}, { replace: true }) } }, [params, data, setParams])
  if (error) return <Failed error={error} back="/en" />
  if (!data) return <Loading />
  if (session) return <Page><Review words={session} onExit={() => { setSession(undefined); reload() }} /></Page>
  const due = data.words.filter(w => w.due <= localDate())
  return (
    <Page>
      <p className="back"><Link to="/en">Tiếng Anh</Link></p>
      <h1>Từ vựng</h1>
      <div className="summary">
        <span><b>{data.words.length}</b> từ, <b>{due.length}</b> từ đến hạn ôn hôm nay</span>
        <button className="btn" disabled={!due.length} onClick={() => setSession(due)}>Ôn {due.length} từ</button>
      </div>
      <div className="seg" role="tablist">{tabs.map(([id, name]) => <button key={id} role="tab" aria-selected={tab === id} onClick={() => pick(id)}>{name}</button>)}</div>
      {tab === 'mine' && <Mine words={data.words} reload={reload} aiEnabled={!!ai?.enabled} onDecks={() => pick('decks')} />}
      {tab === 'decks' && <Decks onAdded={markDirty} />}
      {tab === 'quiz' && <Quiz words={data.words} onDone={markDirty} />}
    </Page>
  )
}

function Mine({ words, reload, aiEnabled, onDecks }: { words: Vocab[]; reload: () => void; aiEnabled: boolean; onDecks: () => void }) {
  const [adding, setAdding] = useState(false)
  const [q, setQ] = useState('')
  const [problem, setProblem] = useState('')
  const today = localDate()
  const [limit, setLimit] = useState(PAGE)
  const list = useMemo(() => {
    const find = q.trim().toLowerCase()
    return find ? words.filter(w => `${w.word} ${w.meaning}`.toLowerCase().includes(find)) : words
  }, [words, q])
  async function remove(w: Vocab) { try { await vocabularyApi.remove(w.id); setProblem(''); reload() } catch (e) { setProblem((e as Error).message) } }
  if (words.length === 0 && !adding) return (
    <Empty title="Chưa có từ nào">
      <p className="muted">Thêm một bộ từ có sẵn để bắt đầu, hoặc chạm vào một từ khi đọc bài để lưu.</p>
      <div className="actions"><button className="btn" onClick={onDecks}>Xem bộ từ có sẵn</button><button className="btn ghost" onClick={() => setAdding(true)}>Tự thêm từ</button></div>
    </Empty>
  )
  return (
    <>
      <div className="toolbar">
        <input className="input grow" type="search" value={q} onChange={e => { setQ(e.target.value); setLimit(PAGE) }} placeholder="Lọc từ…" aria-label="Lọc từ" />
        <button className="btn ghost" onClick={() => setAdding(true)}>Thêm từ</button>
      </div>
      {problem && <p className="callout bad" role="alert">{problem}</p>}
      {q.trim() && !list.length && <p className="muted">Không có từ nào chứa “{q.trim()}”.</p>}
      {list.slice(0, limit).map(w => (
        <article key={w.id} className="card word-row">
          <div className="grow">
            <h3>{w.word} {w.pos && <small className="muted">({w.pos})</small>}</h3>
            <p>{w.meaning}</p>
            {w.example && <p className="muted small">“{w.example}”</p>}
            <small className="muted">{w.box === null ? 'Từ mới' : w.box >= 3 ? 'Đã thuộc' : `Đang học, hộp ${w.box + 1}/7`}, {w.due <= today ? 'đến hạn ôn' : `ôn lại ngày ${w.due}`}</small>
          </div>
          <Speak text={w.word} />
          <button className="icon-btn" onClick={() => remove(w)} title="Xóa từ" aria-label={`Xóa từ ${w.word}`}><Icon name="trash" /></button>
        </article>
      ))}
      {list.length > limit && <div className="actions"><button className="btn ghost" onClick={() => setLimit(n => n + PAGE)}>Xem thêm ({list.length - limit} từ)</button></div>}
      {adding && <WordSheet word="" aiEnabled={aiEnabled} onClose={() => { setAdding(false); reload() }} />}
    </>
  )
}

const groupLabel = (g: string) => g.replace(/^TOEIC: /, '')

function Decks({ onAdded }: { onAdded: () => void }) {
  const { data, error, reload } = useLoad(vocabularyApi.decks, [])
  const [open, setOpen] = useState('')
  const [deck, setDeck] = useState<Deck>()
  const openRef = useRef('')
  const [busy, setBusy] = useState('')
  const [group, setGroup] = useState(() => { try { return sessionStorage.getItem('devpath:deck-group') ?? '' } catch { return '' } })
  if (error) return <p className="callout bad">{error.message}</p>
  if (!data) return <Loading />
  // Các nhóm theo thứ tự trong file; mặc định mở nhóm TOEIC đầu tiên
  const groups = [...new Set(data.map(d => d.group))]
  const current = groups.includes(group) ? group : groups.find(g => g.startsWith('TOEIC')) ?? groups[0]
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
  return (
    <>
      <div className="deck-groups">
        <p className="muted small">{toeicWords ? `${toeicWords} từ TOEIC chia theo ${data.filter(d => d.group.startsWith('TOEIC')).length} chủ đề quen thuộc của đề thi, cùng các bộ từ giao tiếp. ` : ''}Chọn nhóm, thêm cả bộ hoặc từng từ để ôn theo lịch.</p>
        <div className="chips scroll" role="tablist" aria-label="Nhóm bộ từ">
          {groups.map(g => {
            const ds = data.filter(d => d.group === g)
            return <button key={g} role="tab" aria-selected={g === current} className={`chip ${g === current ? 'on' : ''}`} onClick={() => choose(g)}>
              {groupLabel(g)}<small>{ds.reduce((n, d) => n + d.added, 0)}/{ds.reduce((n, d) => n + d.words, 0)}</small></button>
          })}
        </div>
      </div>
      {shown.map(d => (
        <article key={d.id} className="card">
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
    </>
  )
}

/** Ôn thẻ từ: hiện từ, đoán nghĩa, tự đánh giá. Nhớ thì lần sau gặp muộn hơn, chưa nhớ thì gặp lại hôm nay. */
function Review({ words, onExit }: { words: Vocab[]; onExit: () => void }) {
  const [order] = useState(() => shuffle(words))
  const [at, setAt] = useState(0)
  const [shown, setShown] = useState(false)
  const [right, setRight] = useState(0)
  const done = at >= order.length
  const w = order[at]
  useEffect(() => { if (w) speak(w.word) }, [w])
  function answer(correct: boolean) {
    vocabularyApi.review(w.id, correct).catch(() => {})
    if (correct) setRight(r => r + 1)
    answered(correct)
    setShown(false); setAt(a => a + 1)
  }
  useKeys(e => {
    if (done) return
    if (!shown && (e.key === ' ' || e.key === 'Enter')) { e.preventDefault(); setShown(true) }
    else if (shown && e.key === '1') answer(false)
    else if (shown && e.key === '2') answer(true)
  })
  if (done) return (
    <Result tone={toneOf(right, order.length)}>
      <h2>{right === order.length ? 'Nhớ hết!' : 'Xong lượt ôn'}</h2>
      <p>Nhớ {right}/{order.length} từ. Từ chưa nhớ sẽ gặp lại hôm nay.</p>
      <div className="actions"><button className="btn" onClick={onExit}>Về danh sách từ</button></div>
    </Result>
  )
  return (
    <>
      <div className="step"><small>Từ {at + 1}/{order.length}, nhớ {right}</small><Bar value={at / order.length} /></div>
      <div className="flash word-flash card" key={at}>
        <h2 className="flash-word">{w.word} <Speak text={w.word} /><Speak text={w.word} slow /></h2>
        {w.pos && <small className="muted">{w.pos}</small>}
        {shown ? <div className="flash-answer fade"><b>{w.meaning}</b>{w.example && <p className="muted">“{w.example}” <Speak text={w.example} /></p>}</div>
          : <button className="btn ghost" onClick={() => setShown(true)}>Hiện nghĩa (Space)</button>}
      </div>
      {shown && <div className="submit-bar"><button className="btn ghost" onClick={() => answer(false)}>Chưa nhớ (1)</button><span>Tự đánh giá thật lòng nhé</span><button className="btn good" onClick={() => answer(true)}>Đã nhớ (2)</button></div>}
      <p><button className="link small-link" onClick={onExit}>Dừng ôn</button></p>
    </>
  )
}

interface Q { word: Vocab; kind: 'meaning' | 'listen' | 'spell'; options: string[]; correct: string }

/** Kiểm tra 10 từ, xoay vòng 3 kiểu: nhìn từ chọn nghĩa, nghe chọn từ, nghe và xem nghĩa rồi gõ đúng chính tả. */
function Quiz({ words, onDone }: { words: Vocab[]; onDone: () => void }) {
  const [qs, setQs] = useState<Q[]>()
  const [at, setAt] = useState(0)
  const [picked, setPicked] = useState<string>()
  const [typed, setTyped] = useState('')
  const [score, setScore] = useState(0)
  const [finished, setFinished] = useState(false)
  const start = () => {
    const pool = shuffle(words).slice(0, 10)
    setQs(pool.map((w, i) => {
      const others = shuffle(words.filter(x => x.id !== w.id && x.meaning !== w.meaning))
      const kind = (['meaning', 'listen', 'spell'] as const)[i % 3]
      return kind === 'meaning'
        ? { word: w, kind, correct: w.meaning, options: shuffle([w.meaning, ...others.slice(0, 3).map(x => x.meaning)]) }
        : { word: w, kind, correct: w.word, options: kind === 'listen' ? shuffle([w.word, ...others.slice(0, 3).map(x => x.word)]) : [] }
    }))
    setAt(0); setPicked(undefined); setTyped(''); setScore(0); setFinished(false)
  }
  const q = qs?.[at]
  useEffect(() => { if (q && q.kind !== 'meaning') speak(q.word.word) }, [q])
  const missed = useMemo(() => new Set<number>(), [qs])
  function choose(o: string) {
    if (picked !== undefined || !q) return
    setPicked(o)
    const ok = q.kind === 'spell' ? o.trim().toLowerCase() === q.correct.toLowerCase() : o === q.correct
    answered(ok)
    if (ok) setScore(s => s + 1)
    else { missed.add(q.word.id); vocabularyApi.review(q.word.id, false).catch(() => {}) }
  }
  function next() {
    if (at + 1 >= qs!.length) { setFinished(true); vocabularyApi.log('vocab-quiz', Math.round(score * 100 / qs!.length)).catch(() => {}); onDone() }
    else { setAt(at + 1); setPicked(undefined); setTyped('') }
  }
  // Phím tắt: 1–4 chọn đáp án, Enter sang câu tiếp
  useKeys(e => {
    if (!qs || finished || !q) return
    if (picked === undefined && q.kind !== 'spell' && /^[1-4]$/.test(e.key) && q.options[Number(e.key) - 1]) choose(q.options[Number(e.key) - 1])
    else if (picked !== undefined && e.key === 'Enter') { e.preventDefault(); next() }
  })
  if (words.length < 4) return <Empty title="Cần ít nhất 4 từ"><p className="muted">Thêm một bộ từ có sẵn trước rồi quay lại kiểm tra.</p></Empty>
  if (!qs) return (
    <Empty mood="wave" title="Kiểm tra 10 từ">
      <p className="muted">Xoay vòng ba kiểu câu: chọn nghĩa, nghe rồi chọn từ, nghe rồi gõ đúng chính tả. Từ làm sai được xếp lịch ôn lại ngay hôm nay.</p>
      <button className="btn" onClick={start}>Bắt đầu</button>
    </Empty>
  )
  if (finished) return (
    <Result tone={toneOf(score, qs.length)}>
      <h2 className="big">{Math.round(score * 100 / qs.length)}%</h2>
      <p>Đúng {score}/{qs.length} câu.{missed.size > 0 && ` ${missed.size} từ sai đã được xếp ôn lại hôm nay.`}</p>
      <div className="actions"><button className="btn" onClick={start}>Làm lại với từ khác</button></div>
    </Result>
  )
  const ok = picked !== undefined && (q!.kind === 'spell' ? picked.trim().toLowerCase() === q!.correct.toLowerCase() : picked === q!.correct)
  return (
    <>
      <div className="step"><small>Câu {at + 1}/{qs.length}, đúng {score}</small><Bar value={at / qs.length} /></div>
      <fieldset className="question" key={at}>
        <legend className="sr">Câu {at + 1}</legend>
        {q!.kind === 'meaning' && <h3>“{q!.word.word}” nghĩa là gì? <Speak text={q!.word.word} /></h3>}
        {q!.kind === 'listen' && <h3>Nghe và chọn từ bạn nghe được <Speak text={q!.word.word} /><Speak text={q!.word.word} slow /></h3>}
        {q!.kind === 'spell' && <>
          <h3>Nghe rồi gõ từ có nghĩa “{q!.word.meaning}” <Speak text={q!.word.word} /><Speak text={q!.word.word} slow /></h3>
          <form className="spell" onSubmit={e => { e.preventDefault(); if (typed.trim()) choose(typed) }}>
            <input className={`input ${picked === undefined ? '' : ok ? 'right' : 'wrong'}`} value={typed} onChange={e => setTyped(e.target.value)} disabled={picked !== undefined}
              autoFocus autoCapitalize="off" autoCorrect="off" spellCheck={false} aria-label="Gõ từ bạn nghe được" />
            {picked === undefined && <button className="btn" disabled={!typed.trim()}>Kiểm tra</button>}
          </form>
          {picked !== undefined && <p className={ok ? 'good-text' : 'bad-text'}><b>{ok ? 'Đúng rồi!' : `Đáp án: ${q!.correct}`}</b></p>}
        </>}
        {q!.options.map(o => {
          const state = picked === undefined ? '' : o === q!.correct ? 'right' : o === picked ? 'wrong' : ''
          return <label key={o} className={`option ${state}`}><input type="radio" name="vq" disabled={picked !== undefined} checked={picked === o} onChange={() => choose(o)} /><kbd>{q!.options.indexOf(o) + 1}</kbd><span>{o}</span></label>
        })}
      </fieldset>
      <div className="submit-bar"><span /><button className="btn" disabled={picked === undefined} onClick={next}>{at + 1 === qs.length ? 'Xem kết quả' : 'Câu tiếp'}</button></div>
    </>
  )
}
