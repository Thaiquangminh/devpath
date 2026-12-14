import { Link } from 'react-router-dom'
import { api, nodePath, urls } from '../api'
import { Bar, Failed, Loading, nodeTitle, Page, Ring, useLoad } from '../ui'

export default function Home() {
  const { data, error } = useLoad(api.topics, [], urls.topics)
  if (error) return <Failed error={error} />
  if (!data) return <Loading />
  // Đang học dở chủ đề nào thì đưa lên đầu; chưa học gì thì gợi ý chủ đề đầu tiên
  const current = data.find(t => t.done > 0 && t.next) ?? data.find(t => t.next)

  return (
    <Page>
      {current?.next && (
        <section className="next">
          <Ring value={current.total ? current.done / current.total : 0} />
          <div className="grow">
            <p className="kicker">{current.done ? 'Học tiếp' : 'Bắt đầu'}</p>
            <h1>{nodeTitle(current.next)}</h1>
            <p>{current.title}</p>
          </div>
          <Link className="btn" to={nodePath(current.id, current.next)}>Vào học</Link>
        </section>
      )}

      <h2 className="label">Tất cả chủ đề</h2>
      <ul className="cards">
        {data.map((t, i) => {
          const inner = (
            <>
              <i className="avatar" aria-hidden>{t.title[0]}</i>
              <span className="grow"><b>{t.title}</b><small>{t.description}</small></span>
              {t.status === 'ready' ? <span className="progress"><Bar value={t.total ? t.done / t.total : 0} /><small>{t.done}/{t.total}</small></span> : <small>Sắp mở</small>}
            </>
          )
          return <li key={t.id} className={t.status === 'ready' ? '' : 'locked'} style={{ '--i': i } as React.CSSProperties}>{t.status === 'ready' ? <Link to={`/t/${t.id}`}>{inner}</Link> : <div>{inner}</div>}</li>
        })}
      </ul>
    </Page>
  )
}
