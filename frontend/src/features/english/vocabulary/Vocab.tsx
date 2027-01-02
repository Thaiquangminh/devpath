import { useEffect, useMemo, useRef, useState } from 'react'
import { Link, useSearchParams } from 'react-router-dom'
import { WordSheet } from './WordSheet'
import { aiApi } from '@/api/ai'
import { type Vocab, vocabularyApi } from '@/api/english/vocabulary'
import { Speak } from '@/components/Speak'
import { Empty, Failed, Icon, Loading, Page } from '@/components/ui'
import { useLoad } from '@/hooks/useLoad'
import { useTitle } from '@/hooks/useTitle'
import { toast } from '@/components/effects'
import { localDate } from '@/lib/http'
import { usePrefs } from '@/lib/prefs'
import { Decks } from './Decks'
import { Review } from './Review'
import { Quiz } from './Quiz'

const tabs = [['mine', 'Từ của tôi'], ['decks', 'Bộ từ có sẵn'], ['quiz', 'Kiểm tra']] as const

type Tab = typeof tabs[number][0]

/** Số từ hiện mỗi lượt: danh sách có thể tới 3000 từ, vẽ hết một lần thì máy yếu bị khựng. */
const PAGE = 60

export default function VocabPage() {
  useTitle('Từ vựng')
  const [params, setParams] = useSearchParams()
  const [tab, setTab] = useState<Tab>(() => tabs.find(t => t[0] === params.get('tab'))?.[0] ?? 'mine')
  const { enTrack } = usePrefs()
  const [adding, setAdding] = useState(false)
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
  /** Lấy 10 từ chưa học từ bộ đang dở (ưu tiên đúng lộ trình TOEIC hay IELTS) rồi ôn ngay. */
  async function learnNew() {
    setAdding(true)
    try {
      const decks = (await vocabularyApi.decks()).filter(d => d.added < d.words)
      const mine = decks.filter(d => enTrack === 'ielts' ? d.group.includes('IELTS') : d.group.startsWith('TOEIC'))
      const pool = mine.length ? mine : decks
      const deck = pool.find(d => d.added > 0) ?? pool[0]
      if (!deck) { toast('Bạn đã thêm hết mọi bộ từ', 'Tự thêm từ mới khi đọc bài nhé.', '🎉'); return }
      const words = (await vocabularyApi.deck(deck.id)).words.filter(w => !w.added).slice(0, 10)
      for (const w of words) await vocabularyApi.add({ word: w.word, pos: w.pos, meaning: w.meaning, example: w.example, source: 'deck' })
      const added = new Set(words.map(w => w.word.toLowerCase()))
      const fresh = (await vocabularyApi.list()).words.filter(w => added.has(w.word.toLowerCase()))
      toast(`Đã thêm ${words.length} từ`, deck.title, '📚')
      setSession(fresh)
    } catch (e) { toast('Chưa lấy được từ mới', (e as Error).message, '⚠️') }
    finally { setAdding(false) }
  }
  return (
    <Page>
      <p className="back"><Link to="/en">Tiếng Anh</Link></p>
      <h1>Từ vựng</h1>
      <div className="summary">
        <span><b>{data.words.length}</b> từ, <b>{due.length}</b> từ đến hạn ôn hôm nay</span>
        {due.length > 0 && <button className="btn" onClick={() => setSession(due)}>Ôn {due.length} từ</button>}
        <button className={`btn ${due.length ? 'ghost' : ''}`} disabled={adding} onClick={learnNew}>{adding ? 'Đang chọn từ…' : 'Học 10 từ mới'}</button>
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
            <small className="muted">{w.box === null ? 'Từ mới' : w.box >= 3 ? 'Đã thuộc' : `Đang học, đúng ${w.box + 1} lần liền`}, {w.due <= today ? 'đến hạn ôn' : `ôn lại ngày ${w.due}`}</small>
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
