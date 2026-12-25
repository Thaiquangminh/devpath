import assert from 'node:assert/strict'
import { beforeEach, test } from 'node:test'
import { ApiError, forget, get, json, localDate, peek, resetCache, send, setUnauthorizedHandler, write } from '../src/lib/http.ts'

let calls: { url: string; init: RequestInit; reply: (body: unknown, status?: number) => void }[]
let events = 0
globalThis.dispatchEvent = () => { events++; return true }
const flush = () => new Promise(r => setTimeout(r, 0))

beforeEach(() => {
  resetCache(); calls = []; events = 0; setUnauthorizedHandler(() => {})
  globalThis.fetch = ((url: string, init: RequestInit) => new Promise(resolve => {
    calls.push({ url, init, reply: (body, status = 200) => resolve(new Response(status === 204 ? null : JSON.stringify(body), { status })) })
  })) as typeof fetch
})

test('nhiều nơi cùng hỏi một địa chỉ thì chỉ gọi server một lần', async () => {
  const a = get('/x'), b = get('/x')
  calls[0].reply({ n: 1 })
  assert.equal(await a, await b)
  await get('/x')   // vừa tải xong: dùng lại
  assert.equal(calls.length, 1)
  assert.deepEqual(peek('/x'), { n: 1 })
})

test('đổi tài khoản lúc đang tải: dữ liệu người cũ không lọt vào bộ nhớ của người mới', async () => {
  const old = get('/topics')
  resetCache()
  calls[0].reply({ owner: 'cũ' })
  assert.deepEqual(await old, { owner: 'cũ' })
  assert.equal(peek('/topics'), undefined)
  const next = get('/topics')
  assert.equal(calls.length, 2)
  calls[1].reply({ owner: 'mới' })
  assert.deepEqual(await next, { owner: 'mới' })
})

test('ghi trong lúc đang đọc: kết quả đọc cũ không được nhớ lại', async () => {
  const before = get('/topics')
  const saving = write('/progress', json('PUT', {}))
  calls[1].reply(null, 204); await saving
  calls[0].reply({ done: 0 }); await before
  assert.equal(peek('/topics'), undefined)
  const after = get('/topics')
  calls[2].reply({ done: 1 })
  assert.deepEqual(await after, { done: 1 })
})

test('kết quả cũ về muộn không đè kết quả mới', async () => {
  const slow = get('/topics')
  resetCache()
  const fresh = get('/topics')
  calls[1].reply({ v: 2 }); await fresh
  calls[0].reply({ v: 1 }); await slow
  assert.deepEqual(peek('/topics'), { v: 2 })
})

test('write với `stale` chỉ quên một địa chỉ và không báo thay đổi', async () => {
  for (const u of ['/a', '/b']) { const p = get(u); calls.at(-1)!.reply({ u }); await p }
  const w = write('/a', json('PUT', {}), '/a')
  calls.at(-1)!.reply(null, 204); await w
  assert.equal(peek('/a'), undefined)
  assert.deepEqual(peek('/b'), { u: '/b' })
  assert.equal(events, 0)
  const all = write('/c', json('POST', {}))
  calls.at(-1)!.reply({}); await all
  assert.equal(peek('/b'), undefined)
  assert.equal(events, 1)
})

test('forget quên cả yêu cầu đang chờ', async () => {
  const p = get('/notes')
  forget('/notes')
  calls[0].reply(['cũ']); await p
  assert.equal(peek('/notes'), undefined)
})

test('lỗi: lấy lời nhắn của server, có mã, không nhớ kết quả lỗi', async () => {
  const p = get('/x')
  calls[0].reply({ detail: 'Bài này chưa mở.' }, 423)
  await assert.rejects(p, (e: ApiError) => e instanceof ApiError && e.status === 423 && e.message === 'Bài này chưa mở.')
  const again = get('/x')
  assert.equal(calls.length, 2)
  calls[1].reply(1)
  assert.equal(await again, 1)
})

test('lỗi không có lời nhắn thì dùng câu tiếng Việt có sẵn', async () => {
  for (const [status, text] of [[429, /quá nhiều/], [413, /quá lớn/], [500, /500/]] as const) {
    const p = send('/x', {})
    calls.at(-1)!.reply({}, status)
    await assert.rejects(p, text)
  }
})

test('401 báo về màn đăng nhập, trừ chính các lệnh đăng nhập', async () => {
  let out = 0
  setUnauthorizedHandler(() => { out++ })
  const login = send('/auth/login', json('POST', {})); calls[0].reply({ detail: 'Sai mật khẩu' }, 401)
  await assert.rejects(login, /Sai mật khẩu/)
  assert.equal(out, 0)
  const p = send('/topics', {}); calls[1].reply({}, 401)
  await assert.rejects(p); await flush()
  assert.equal(out, 1)
})

test('mọi lệnh ghi có header chống CSRF', () => {
  const init = json('POST', { a: 1 })
  assert.equal((init.headers as Record<string, string>)['X-DevPath'], '1')
  assert.equal(init.body, '{"a":1}')
  assert.equal(json('DELETE').body, undefined)
})

test('localDate theo giờ máy, luôn đủ hai chữ số', () => assert.equal(localDate(new Date(2026, 0, 5, 23, 59)), '2026-01-05'))
