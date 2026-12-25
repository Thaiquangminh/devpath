import { openDatabase, type SqlResult } from './engine.ts'

export type FromWorker = { id: 0; ready: true } | { id: 0; failed: string } | { id: number; result: SqlResult }

const post = (m: FromWorker) => self.postMessage(m)

const opening = openDatabase()

opening.then(() => post({ id: 0, ready: true }), e => post({ id: 0, failed: (e as Error).message }))

self.onmessage = async (e: MessageEvent<{ id: number; sql: string }>) => {
  const db = await opening
  post({ id: e.data.id, result: await db.run(e.data.sql) })
}
