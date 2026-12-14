import { motion } from 'framer-motion'
import { Link } from 'react-router-dom'
import { api } from '../api'
import { Failed, Loading, Page, Ring, useLoad } from '../ui'

export default function Home() {
  const { data, error } = useLoad(api.topics, [])
  if (error) return <Failed error={error} />
  if (!data) return <Loading />
  return (
    <Page>
      <section className="hero">
        <h1>Hôm nay bạn muốn <em>học gì?</em></h1>
        <p>Chọn một chủ đề. Mỗi ngày gồm lý thuyết và thực hành có đáp án, mỗi tuần một bài test.</p>
      </section>
      <div className="topics">
        {data.map((t, i) => {
          const body = (
            <>
              <div className="topic-head">
                <span className="pill">{t.status === 'ready' ? `${t.weeks} tuần` : 'Sắp mở'}</span>
                {t.status === 'ready' && <Ring value={t.total ? t.done / t.total : 0} />}
              </div>
              <h2>{t.title}</h2>
              <p>{t.description}</p>
              {t.status === 'ready' && <span className="go">{t.done ? 'Học tiếp' : 'Bắt đầu'} <b>→</b></span>}
            </>
          )
          return (
            <motion.div key={t.id} initial={{ opacity: 0, y: 24 }} animate={{ opacity: 1, y: 0 }} transition={{ delay: .1 + i * .1 }} whileHover={t.status === 'ready' ? { y: -4 } : undefined}>
              {t.status === 'ready' ? <Link to={`/t/${t.id}`} className="card topic">{body}</Link> : <div className="card topic soon">{body}</div>}
            </motion.div>
          )
        })}
      </div>
    </Page>
  )
}
