import { useState } from 'react'
import { Link } from 'react-router-dom'
import { aiApi } from '@/api/ai'
import { progressApi } from '@/api/english/progress'
import { toeicApi } from '@/api/english/toeic'
import { type Deck, vocabularyApi } from '@/api/english/vocabulary'
import { Speak } from '@/components/Speak'
import { TrackSwitch } from '@/components/TrackSwitch'
import { toast } from '@/components/effects'
import { Hello, Miu } from '@/components/miu'
import { Failed, Icon, Loading, Page, Tile } from '@/components/ui'
import { ieltsApi } from '@/api/english/ielts'
import { allDrafts as ieltsDrafts } from '@/features/english/ielts'
import { allDrafts } from '@/features/english/toeic'
import { TodayCard } from '@/features/shared/daily-review'
import { useLoad } from '@/hooks/useLoad'
import { useTitle } from '@/hooks/useTitle'
import { localDate } from '@/lib/http'
import { usePrefs } from '@/lib/prefs'
import { useSession } from '@/lib/session'
import { canListen } from '@/lib/voice'

const practice = [
  ['/en/vocab', 'Aa', 'Từ vựng', 'Bộ từ TOEIC và IELTS theo chủ đề, ôn theo lịch, kiểm tra'],
  ['/en/grammar', '✎', 'Bài học', 'Ngữ pháp, kiến thức thi TOEIC và IELTS, có bài tập'],
  ['/en/mistakes', '↺', 'Câu từng sai', 'Ôn lại câu sai ở ngữ pháp, bài đọc, đề thi theo lịch'],
  ['/en/read', '📖', 'Đọc to', 'Đọc đoạn văn, tự gạch chân từ đọc sai'],
  ['/en/dictation', '🎧', 'Nghe chép và nói theo', 'Nghe câu rồi gõ lại hoặc nói lại'],
  ['/en/talk', '💬', 'Nói chuyện với AI', 'Phỏng vấn, họp, quán cà phê, du lịch…'],
  ['/en/write', '✉', 'Luyện viết', 'Email, tin nhắn, đoạn văn ngắn, AI sửa lỗi'],
  ['/en/test', '⏱', 'Kiểm tra nhanh', '20 phút: từ vựng, ngữ pháp, đọc, nghe'],
] as const

const WEEKDAY = ['CN', 'T2', 'T3', 'T4', 'T5', 'T6', 'T7']

export default function EnHome() {
  useTitle('Tiếng Anh')
  const { user } = useSession()
  const { enGoal, enTrack } = usePrefs()
  const { data, error } = useLoad(progressApi.summary, [])
  const { data: ai } = useLoad(aiApi.status, [])
  if (error) return <Failed error={error} />
  if (!data) return <Loading />
  const days = Array.from({ length: 14 }, (_, i) => { const d = new Date(); d.setDate(d.getDate() - 13 + i); const k = localDate(d); return { k, date: d, n: data.last30[k] ?? 0 } })
  return (
    <Page wide>
      <Hello name={user.displayName} done={data.todayActions} goal={enGoal} streak={data.streak} hint={data.due ? `ôn ${data.due} từ đến hạn` : 'học một bộ từ mới'} />

      <div className="tiles">
        <Tile label="Chuỗi ngày học" tone={data.streak ? 'warm' : ''} value={<><Icon name="flame" /> {data.streak} ngày</>}
          sub={`Hôm nay ${Math.min(data.todayActions, enGoal)}/${enGoal} lượt luyện`} />
        <Tile label="Từ vựng" value={data.words} sub={data.due ? `${data.due} từ cần ôn hôm nay` : 'Không có từ đến hạn'} />
        <Tile label="Phát âm" value={data.averageReading ? `${data.averageReading}%` : '–'} sub="Tỉ lệ từ đọc đúng, 10 lần gần nhất" />
      </div>
      <section className="card streak-card" aria-label="14 ngày gần đây">
        <p className="row"><b className="grow">14 ngày gần đây</b><small className="muted">{days.filter(d => d.n).length} ngày có luyện</small></p>
        <ol className="strip">
          {days.map((d, i) => (
            <li key={d.k} className={`${d.n ? 'on' : ''} ${i === 13 ? 'today' : ''}`} title={`${d.date.toLocaleDateString('vi-VN')}: ${d.n} lượt luyện`}>
              <small>{WEEKDAY[d.date.getDay()]}</small><b>{d.date.getDate()}</b><span className="sr">{d.n} lượt luyện</span>
            </li>
          ))}
        </ol>
      </section>

      <TodayCard />

      <div className="row en-track">
        <span className="muted small">Lộ trình ôn thi</span>
        <TrackSwitch />
      </div>
      {enTrack === 'ielts' ? <IeltsCard /> : <ToeicCard />}

      <WordOfDay />

      <div className="row section-head"><h2 className="grow">Luyện hôm nay</h2><Link className="more" to="/en/progress">Xem tiến bộ</Link></div>
      <ul className="cards compact">
        {practice.map(([to, mark, name, sub]) => (
          <li key={to}><Link to={to}>
            <i className="avatar" aria-hidden>{mark}</i>
            <span className="grow"><b>{name}</b><small>{(to === '/en/talk' || to === '/en/write') && ai && !ai.enabled ? 'Cần bật trợ lý Claude ở server' : to === '/en/read' && !canListen ? `${sub} (cần Chrome, Edge hoặc Safari)` : sub}</small></span>
          </Link></li>
        ))}
      </ul>
    </Page>
  )
}

/** Từ của ngày: chọn theo ngày từ các bộ từ có sẵn, ai cũng thấy cùng một từ trong ngày. */
function WordOfDay() {
  const { data: decks } = useLoad(vocabularyApi.decks, [])
  const day = Math.floor(Date.now() / 864e5 - new Date().getTimezoneOffset() / 1440)
  const deckId = decks?.length ? decks[day % decks.length].id : ''
  const { data: deck } = useLoad<Deck | undefined>(() => deckId ? vocabularyApi.deck(deckId) : Promise.resolve(undefined), [deckId])
  const [saved, setSaved] = useState(false)
  const w = deck?.words.length ? deck.words[Math.floor(day / Math.max(1, decks!.length)) % deck.words.length] : undefined
  if (!w) return null
  const save = async () => {
    try { await vocabularyApi.add({ word: w.word, pos: w.pos, meaning: w.meaning, example: w.example, source: 'deck' }); setSaved(true); toast('Đã lưu từ', `${w.word} có trong Từ vựng của bạn.`, '📚') }
    catch (e) { toast('Chưa lưu được', (e as Error).message, '⚠️') }
  }
  return (
    <section className="card wotd" aria-label="Từ của ngày">
      <i className="avatar" aria-hidden>☀</i>
      <div className="grow">
        <small className="muted">Từ của ngày</small>
        <h3>{w.word} <small className="muted">({w.pos})</small></h3>
        <p>{w.meaning}</p>
        <p className="muted small">“{w.example}”</p>
      </div>
      <Speak text={w.word} />
      {w.added || saved ? <small className="good-text">Đã lưu ✓</small> : <button className="btn ghost" onClick={save}>Lưu từ</button>}
    </section>
  )
}

/** Lối vào phần luyện thi TOEIC: số đề, điểm cao nhất, bài đang làm dở. */
function ToeicCard() {
  const { data } = useLoad(toeicApi.list, [])
  const best = data?.reduce((m, t) => Math.max(m, t.bestTotal ?? 0), 0) ?? 0
  const draft = allDrafts()[0]
  return (
    <section className="card toeic-promo" aria-label="Luyện thi TOEIC">
      <Miu mood="cheer" size={72} gear="headphones" />
      <div className="grow">
        <h3>Luyện thi TOEIC</h3>
        <p className="muted small">{data ? `${data.length} đề` : 'Các đề'} 200 câu như thi thật: bấm giờ, chấm điểm thang 990, xem lại lời thoại và giải thích.{best ? ` Điểm cao nhất của bạn: ${best}.` : ''}</p>
      </div>
      <Link className="btn" to={draft ? `/en/toeic/${draft.id}/${draft.mode}` : '/en/toeic'}>{draft ? 'Làm tiếp bài dở' : 'Vào luyện thi'}</Link>
    </section>
  )
}

/** Lối vào phần luyện thi IELTS: số đề, band cao nhất, bài đang làm dở. */
function IeltsCard() {
  const { data } = useLoad(ieltsApi.list, [])
  const { ieltsGoal } = usePrefs()
  const best = data?.reduce((m, t) => Math.max(m, t.bestListening ?? 0, t.bestReading ?? 0), 0) ?? 0
  const draft = ieltsDrafts()[0]
  return (
    <section className="card toeic-promo" aria-label="Luyện thi IELTS">
      <Miu mood="cheer" size={72} gear="headphones" />
      <div className="grow">
        <h3>Luyện thi IELTS</h3>
        <p className="muted small">{data ? `${data.length} đề` : 'Các đề'} đủ bốn kỹ năng: Listening và Reading chấm band ngay, Writing có AI chấm, Speaking có đề và đồng hồ.{best ? ` Band cao nhất: ${best.toFixed(1)}.` : ''}{ieltsGoal ? ` Mục tiêu: ${ieltsGoal.toFixed(1)}.` : ''}</p>
      </div>
      <Link className="btn" to={draft ? `/en/ielts/${draft.id}/${draft.mode}` : '/en/ielts'}>{draft ? 'Làm tiếp bài dở' : 'Vào luyện thi'}</Link>
    </section>
  )
}
