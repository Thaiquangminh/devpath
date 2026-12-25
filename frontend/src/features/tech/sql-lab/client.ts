import type { SqlResult } from './engine.ts'
import type { FromWorker } from './worker.ts'

/** Một câu chạy quá lâu thì tắt cả database: WebAssembly không dừng giữa chừng được. */
const LIMIT = 30_000

interface Database { ready: Promise<void>; run: (sql: string) => Promise<SqlResult>; kill: (why: string) => void }

let current: Database | undefined

let users = 0

function start(): Database {
  const worker = new Worker(new URL('./worker.ts', import.meta.url), { type: 'module' })
  const waiting = new Map<number, { done: (r: SqlResult) => void; fail: (e: Error) => void }>()
  let next = 1, dead: Error | undefined
  let opened!: () => void, broken!: (e: Error) => void
  const ready = new Promise<void>((resolve, reject) => { opened = resolve; broken = reject })
  ready.catch(() => {})
  const me: Database = {
    ready,
    run: async sql => {
      await ready
      if (dead) throw dead
      const id = next++
      return new Promise<SqlResult>((resolve, reject) => {
        const timer = setTimeout(() => me.kill('Câu lệnh chạy quá 30 giây nên đã dừng. Dữ liệu trở về như ban đầu.'), LIMIT)
        waiting.set(id, { done: r => { clearTimeout(timer); resolve(r) }, fail: e => { clearTimeout(timer); reject(e) } })
        worker.postMessage({ id, sql })
      })
    },
    kill: why => {
      if (dead) return
      dead = new Error(why)
      worker.terminate()
      if (current === me) current = undefined
      broken(dead)
      waiting.forEach(w => w.fail(dead!)); waiting.clear()
    },
  }
  worker.onmessage = (e: MessageEvent<FromWorker>) => {
    const m = e.data
    if ('ready' in m) opened()
    else if ('failed' in m) me.kill(`Không mở được PostgreSQL trong trình duyệt: ${m.failed}`)
    else { waiting.get(m.id)?.done(m.result); waiting.delete(m.id) }
  }
  worker.onerror = () => me.kill('Không mở được PostgreSQL trong trình duyệt. Hãy kiểm tra mạng rồi thử lại.')
  return me
}

/** Các khung SQL đang mở dùng chung một database; đóng khung cuối cùng thì tắt để trả bộ nhớ. */
export const database = () => current ??= start()

export function reset(why = 'Đã dừng. Dữ liệu trở về như ban đầu.') { current?.kill(why) }

export function hold() {
  users++
  // Chờ một nhịp: chuyển giữa hai khung thì đừng tắt rồi mở lại
  return () => { users--; setTimeout(() => { if (!users) reset() }, 0) }
}
