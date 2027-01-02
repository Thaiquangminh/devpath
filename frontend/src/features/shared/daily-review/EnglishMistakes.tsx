import { useState } from 'react'
import { Link } from 'react-router-dom'
import { Drill, type DrillItem } from './Drill'
import { useFromMistake } from './items'
import { type EnglishMistake, englishMistakesApi } from '@/api/english/mistakes'
import { Empty, Failed, Loading, Page } from '@/components/ui'
import { useLoad } from '@/hooks/useLoad'
import { useTitle } from '@/hooks/useTitle'
import { localDate } from '@/lib/http'

const answerOf = (m: EnglishMistake) => m.type === 'gap' ? m.answers?.[0] : m.options?.[m.correct ?? -1]

export default function EnMistakes() {
  useTitle('Câu tiếng Anh từng sai')
  const toItem = useFromMistake()
  const { data, error, reload } = useLoad(englishMistakesApi.list, [])
  const [session, setSession] = useState<DrillItem[]>()
  if (error) return <Failed error={error} back="/en" />
  if (session) return <Page><Drill items={session} onExit={() => { setSession(undefined); reload() }} exitLabel="Về danh sách câu sai" /></Page>
  if (!data) return <Loading />
  const today = localDate()
  const due = data.items.filter(m => m.due <= today)
  return (
    <Page>
      <p className="back"><Link to="/en">Tiếng Anh</Link></p>
      <h1>Câu từng sai</h1>
      <p className="muted">Câu bạn trả lời sai ở ngữ pháp, bài đọc, kiểm tra nhanh và các đề thi được gom về đây và xếp lịch ôn như từ vựng. Câu bỏ trống thì không tính.</p>
      {data.total === 0
        ? <Empty mood="happy" title="Chưa có câu sai nào"><p className="muted">Làm một bài ngữ pháp hoặc một Part TOEIC, câu nào sai sẽ hiện ở đây.</p>
            <div className="actions"><Link className="btn" to="/en/grammar">Luyện ngữ pháp</Link><Link className="btn ghost" to="/en/toeic">Luyện đề thi</Link></div></Empty>
        : <>
          <div className="summary">
            <span><b>{data.due}</b> câu đến hạn hôm nay, <b>{data.total}</b> câu tất cả</span>
            <button className="btn" disabled={!due.length} onClick={() => setSession(due.map(toItem))}>Ôn {due.length} câu đến hạn</button>
            <button className="btn ghost" onClick={() => setSession(data.items.map(toItem))}>Ôn {data.items.length < data.total ? `${data.items.length} câu đầu` : 'tất cả'}</button>
          </div>
          {data.items.map(m => (
            <article key={`${m.source}/${m.ref}`} className="card mistake">
              <small className="muted">{m.title}, sai {m.wrongCount} lần, {m.due <= today ? 'đến hạn ôn' : `ôn lại ngày ${m.due}`}</small>
              <h3>{m.text || (m.toeic?.scene ?? 'Điền vào chỗ trống trong đoạn văn')}</h3>
              <p className="good-text">✓ {answerOf(m)}</p>
              {m.explain && <p className="muted">{m.explain}</p>}
            </article>
          ))}
          {data.items.length < data.total && <p className="muted">Đang hiện {data.items.length} câu cần ôn sớm nhất.</p>}
        </>}
    </Page>
  )
}
