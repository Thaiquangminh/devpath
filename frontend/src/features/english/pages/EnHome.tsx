import { Link } from 'react-router-dom'
import { useSession } from '../../../app/auth'
import { Hello } from '../../../components/Hello'
import { Failed, Icon, Loading, Page, Tile, useLoad, useTitle } from '../../../components/ui'
import { api, localDate } from '../../../lib/api'
import { usePrefs } from '../../../lib/prefs'
import { canListen } from '../../../lib/voice'
import { toast } from '../../../components/effects'
import { Speak } from '../components'
import { en, type Deck } from '../api'
import { useState } from 'react'
import { Miu } from '../../../components/Miu'
import { toeic } from '../toeic/api'
import { allDrafts } from '../toeic/meta'

const practice = [
  ['/en/vocab', 'Aa', 'Từ vựng', '1000 từ TOEIC theo 50 chủ đề, ôn theo lịch, kiểm tra'],
  ['/en/grammar', '✎', 'Ngữ pháp', 'Các chủ điểm hay sai, có bài tập chấm ngay'],
  ['/en/read', '📖', 'Đọc to', 'Đọc đoạn văn, tự gạch chân từ đọc sai'],
  ['/en/dictation', '🎧', 'Nghe chép và nói theo', 'Nghe câu rồi gõ lại hoặc nói lại'],
  ['/en/talk', '💬', 'Nói chuyện với AI', 'Phỏng vấn, họp, quán cà phê, du lịch…'],
  ['/en/test', '⏱', 'Kiểm tra nhanh', '20 phút: từ vựng, ngữ pháp, đọc, nghe'],
] as const

export default function EnHome() {
  useTitle('Tiếng Anh')
  const { user } = useSession()
  const { enGoal } = usePrefs()
  const { data, error } = useLoad(en.summary, [])
  const { data: ai } = useLoad(api.aiStatus, [])
  if (error) return <Failed error={error} />
  if (!data) return <Loading />
  const days = Array.from({ length: 14 }, (_, i) => { const d = new Date(); d.setDate(d.getDate() - 13 + i); const k = localDate(d); return { k, n: data.last30[k] ?? 0 } })
  return (
    <Page wide>
      <Hello name={user.displayName} done={data.todayActions} goal={enGoal} streak={data.streak} hint={data.due ? `ôn ${data.due} từ đến hạn` : 'học một bộ từ mới'} />

      <div className="tiles">
        <Tile label="Chuỗi ngày học" tone={data.streak ? 'warm' : ''} value={<><Icon name="flame" /> {data.streak} ngày</>}
          sub={`Hôm nay ${Math.min(data.todayActions, enGoal)}/${enGoal} lượt luyện`} />
        <Tile label="Từ vựng" value={data.words} sub={data.due ? `${data.due} từ cần ôn hôm nay` : 'Không có từ đến hạn'} />
        <Tile label="Phát âm" value={data.averageReading ? `${data.averageReading}%` : '–'} sub="Tỉ lệ từ đọc đúng, 10 lần gần nhất" />
      </div>
      <div className="strip" aria-label="Các ngày đã học trong 14 ngày gần đây">
        {days.map((d, i) => <i key={d.k} className={`${d.n ? 'on' : ''} ${i === 13 ? 'today' : ''}`} title={`${d.k}: ${d.n} lượt`} />)}
      </div>

      {data.due > 0 && (
        <section className="review-banner">
          <span className="review-icon" aria-hidden>🧠</span>
          <span className="grow"><b>Ôn từ vựng hôm nay</b><small>{data.due} từ đến hạn. Ôn đúng lúc sắp quên là nhớ lâu nhất.</small></span>
          <Link className="btn" to="/en/vocab?review=1">Ôn ngay</Link>
        </section>
      )}

      <ToeicCard />

      <WordOfDay />

      <div className="row section-head"><h2 className="grow">Luyện hôm nay</h2><Link className="more" to="/en/progress">Xem tiến bộ</Link></div>
      <ul className="cards compact">
        {practice.map(([to, mark, name, sub]) => (
          <li key={to}><Link to={to}>
            <i className="avatar" aria-hidden>{mark}</i>
            <span className="grow"><b>{name}</b><small>{to === '/en/talk' && !ai?.enabled ? 'Cần bật trợ lý Claude ở server' : to === '/en/read' && !canListen ? `${sub} (cần Chrome, Edge hoặc Safari)` : sub}</small></span>
          </Link></li>
        ))}
      </ul>
    </Page>
  )
}

/** Từ của ngày: chọn theo ngày từ các bộ từ có sẵn, ai cũng thấy cùng một từ trong ngày. */
function WordOfDay() {
  const { data: decks } = useLoad(en.decks, [])
  const day = Math.floor(Date.now() / 864e5 - new Date().getTimezoneOffset() / 1440)
  const deckId = decks?.length ? decks[day % decks.length].id : ''
  const { data: deck } = useLoad<Deck | undefined>(() => deckId ? en.deck(deckId) : Promise.resolve(undefined), [deckId])
  const [saved, setSaved] = useState(false)
  const w = deck?.words.length ? deck.words[Math.floor(day / Math.max(1, decks!.length)) % deck.words.length] : undefined
  if (!w) return null
  const save = async () => {
    try { await en.addWord({ word: w.word, pos: w.pos, meaning: w.meaning, example: w.example, source: 'deck' }); setSaved(true); toast('Đã lưu từ', `${w.word} có trong Từ vựng của bạn.`, '📚') }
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
  const { data } = useLoad(toeic.list, [])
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
