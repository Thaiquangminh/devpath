import { PGlite } from '@electric-sql/pglite'
import { btree_gist } from '@electric-sql/pglite/contrib/btree_gist'
import { pageinspect } from '@electric-sql/pglite/contrib/pageinspect'
import { pg_stat_statements } from '@electric-sql/pglite/contrib/pg_stat_statements'
import { pg_trgm } from '@electric-sql/pglite/contrib/pg_trgm'
import { unaccent } from '@electric-sql/pglite/contrib/unaccent'
import { sampleData } from './sampleData.ts'

export interface SqlResult { columns: string[]; rows: (string | null)[][]; total: number; affected: number; notices: string[]; ms: number; error?: { message: string; hint?: string; position?: number } }

/** Chỉ gửi về màn hình chừng này dòng; `total` vẫn là số dòng thật. */
const MAX_ROWS = 200

/** PostgreSQL chạy bằng WebAssembly, dữ liệu nằm trong bộ nhớ. Chạy trong worker (`worker.ts`); test gọi thẳng. */
export async function openDatabase() {
  const db = await PGlite.create({ extensions: { btree_gist, pageinspect, pg_stat_statements, pg_trgm, unaccent } })
  await db.exec(sampleData)
  // Giữ nguyên chữ PostgreSQL trả về (numeric, ngày, mảng) thay vì đổi sang kiểu của JavaScript
  const parsers = Object.fromEntries(Object.keys(db.parsers).map(oid => [oid, (v: string) => v]))
  return {
    async run(sql: string): Promise<SqlResult> {
      const notices: string[] = [], from = performance.now()
      const ms = () => Math.round(performance.now() - from)
      try {
        const results = await db.exec(sql, { rowMode: 'array', parsers, onNotice: n => notices.push(n.message ?? '') })
        const last = results[results.length - 1]
        const rows = (last?.rows ?? []) as unknown as (string | null)[][]
        return { columns: last?.fields.map(f => f.name) ?? [], rows: rows.slice(0, MAX_ROWS), total: rows.length, affected: last?.affectedRows ?? 0, notices, ms: ms() }
      } catch (e) {
        const { message, hint, position } = e as { message: string; hint?: string; position?: string }
        return { columns: [], rows: [], total: 0, affected: 0, notices, ms: ms(), error: { message, hint, position: position ? Number(position) : undefined } }
      }
    },
    close: () => db.close(),
  }
}
