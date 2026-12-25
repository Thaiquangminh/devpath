import { useEffect, useRef, useState } from 'react'
import { database, hold, reset } from './client.ts'
import type { SqlResult } from './engine.ts'
import { splitSql, type Statement, statementAt } from './sqlText.ts'
import { readOwn, removeOwn, writeOwn } from '@/lib/own'

interface Output extends SqlResult { key: number; sql: string }

const tables = [
  ['region', 'r_regionkey, r_name'], ['nation', 'n_nationkey, n_name, n_regionkey'],
  ['customer', 'c_custkey, c_name, c_nationkey, c_phone, c_acctbal, c_mktsegment'],
  ['orders', 'o_orderkey, o_custkey, o_orderstatus, o_totalprice, o_orderdate, o_orderpriority, o_clerk'],
  ['lineitem', 'l_orderkey, l_linenumber, l_partkey, l_suppkey, l_quantity, l_extendedprice, l_discount, l_tax, l_returnflag, l_linestatus, l_shipdate, l_shipmode'],
  ['part', 'p_partkey, p_name, p_brand, p_type, p_size, p_container, p_retailprice'],
  ['partsupp', 'ps_partkey, ps_suppkey, ps_availqty, ps_supplycost'], ['supplier', 's_suppkey, s_name, s_nationkey, s_phone, s_acctbal'],
]

/** Khung viết và chạy SQL trên PostgreSQL trong trình duyệt. `storage`: khóa lưu nháp; `start`: nội dung ban đầu. */
export default function SqlBox({ storage, start }: { storage: string; start: string }) {
  const [text, setText] = useState(() => { const d = readOwn<unknown>(storage); return typeof d === 'string' ? d : start })
  const [ready, setReady] = useState(false)
  const [busy, setBusy] = useState(false)
  const [error, setError] = useState('')
  const [outputs, setOutputs] = useState<Output[]>([])
  const area = useRef<HTMLTextAreaElement>(null)
  const live = useRef(true)
  const count = useRef(0)

  useEffect(() => {
    live.current = true
    const release = hold()
    database().ready.then(() => { if (live.current) setReady(true) }, e => { if (live.current) setError((e as Error).message) })
    return () => { live.current = false; release() }
  }, [])

  const change = (v: string) => { setText(v); if (v === start) removeOwn(storage); else writeOwn(storage, v) }

  async function run(list: Statement[]) {
    if (busy) return
    if (!list.length) { setError('Chưa có câu lệnh nào để chạy.'); return }
    setBusy(true); setError(''); setOutputs([])
    try {
      const db = database()
      for (const s of list) {
        const r = await db.run(s.text)
        if (!live.current) return
        setReady(true)
        setOutputs(all => [...all, { ...r, key: ++count.current, sql: s.text }])
        if (r.error) break   // giống psql với ON_ERROR_STOP: câu sau thường phụ thuộc câu trước
      }
    } catch (e) { if (live.current) { setReady(false); setError((e as Error).message) } }
    if (live.current) setBusy(false)
  }
  function runHere() {
    const el = area.current!
    const { selectionStart: a, selectionEnd: b } = el
    const one = statementAt(text, a)
    run(a !== b ? splitSql(text.slice(a, b)) : one ? [one] : [])
  }

  return (
    <div className="sql-box">
      <p className="muted small">PostgreSQL chạy ngay trong trình duyệt, lần đầu tải khoảng 6 MB. Dữ liệu là bộ TPC-H thu nhỏ (15.000 đơn hàng), nên <b>số dòng và thời gian chạy khác với “Kết quả đúng” ghi trong đề</b>.
        Bảng bạn tạo mất khi rời bài. Chỉ có một kết nối: phần cần mở hai phiên cùng lúc thì làm trên PostgreSQL cài trên máy.</p>
      <details className="sql-tables"><summary>Các bảng có sẵn</summary><ul>{tables.map(([name, columns]) => <li key={name}><b>{name}</b> <span className="muted">{columns}</span></li>)}</ul></details>
      <textarea ref={area} className="input sql-input" rows={12} value={text} onChange={e => change(e.target.value)} spellCheck={false} autoCapitalize="off" autoCorrect="off" wrap="off" aria-label="Câu lệnh SQL"
        onKeyDown={e => { if (e.key === 'Enter' && (e.ctrlKey || e.metaKey)) { e.preventDefault(); runHere() } }} />
      <div className="actions">
        <button className="btn" disabled={busy} onClick={runHere} title="Ctrl Enter">Chạy câu tại con trỏ</button>
        <button className="btn ghost" disabled={busy} onClick={() => run(splitSql(text))}>Chạy tất cả</button>
        {busy ? <button className="btn ghost" onClick={() => reset()}>Dừng</button>
          : <button className="btn ghost" disabled={!ready} onClick={() => { reset(); setOutputs([]); setError(''); setReady(false); database().ready.then(() => { if (live.current) setReady(true) }, e => { if (live.current) setError((e as Error).message) }) }}>Tạo lại dữ liệu</button>}
        {text !== start && !busy && <button className="link small-link" onClick={() => { if (confirm('Bỏ những gì bạn đã viết và lấy lại nội dung ban đầu?')) change(start) }}>Lấy lại nội dung ban đầu</button>}
        <small className="muted" role="status">{busy ? ready ? 'Đang chạy…' : 'Đang mở PostgreSQL…' : ready ? 'Sẵn sàng. Bôi đen để chạy riêng phần đó.' : error ? '' : 'Đang mở PostgreSQL…'}</small>
      </div>
      {error && <p className="callout bad" role="alert">{error}</p>}
      <div className="sql-results" aria-live="polite">{outputs.map(o => <ResultView key={o.key} o={o} />)}</div>
    </div>
  )
}

function ResultView({ o }: { o: Output }) {
  const title = o.sql.replace(/\s+/g, ' ')
  return (
    <section className={`sql-result ${o.error ? 'bad' : ''}`}>
      <header><code title={o.sql}>{title.length > 90 ? `${title.slice(0, 90)}…` : title}</code>
        {!o.error && <small className="muted">{o.columns.length ? `${o.total.toLocaleString('vi')} dòng` : o.affected ? `${o.affected.toLocaleString('vi')} dòng bị tác động` : 'Xong'}, {o.ms} ms</small>}</header>
      {o.notices.map((n, i) => <p key={i} className="muted small">NOTICE: {n}</p>)}
      {o.error && <p className="sql-error"><b>Lỗi:</b> {o.error.message}{o.error.position && <span className="muted"> (gần “{o.sql.slice(o.error.position - 1).split(/[\s;,()]/)[0]}”)</span>}{o.error.hint && <><br /><small>Gợi ý: {o.error.hint}</small></>}</p>}
      {o.columns.length > 0 && (
        <div className="sql-scroll" tabIndex={0} role="region" aria-label="Bảng kết quả">
          <table><thead><tr>{o.columns.map((c, i) => <th key={i} scope="col">{c}</th>)}</tr></thead>
            <tbody>{o.rows.map((row, i) => <tr key={i}>{row.map((v, k) => <td key={k}>{v === null ? <i className="muted">NULL</i> : v}</td>)}</tr>)}</tbody></table>
        </div>
      )}
      {o.total > o.rows.length && <p className="muted small">Chỉ hiện {o.rows.length} dòng đầu.</p>}
    </section>
  )
}
