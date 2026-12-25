import assert from 'node:assert/strict'
import { test } from 'node:test'
import { markRead, mergeMessages, startsDay } from '../src/features/shared/social/messages.ts'
import { connectLive, type LiveEvent, onLive, retryDelay } from '../src/lib/live.ts'

const msg = (id: number, from = 1, readAt: string | null = null) => ({ id, from, to: 3 - from, body: `tin ${id}`, createdAt: '2026-12-25T08:00:00Z', readAt })

test('gộp tin: không trùng, đúng thứ tự, không mất dấu đã xem', () => {
  const out = mergeMessages([msg(1), msg(3, 1, 'x')], [msg(3), msg(2)])
  assert.deepEqual(out.map(m => [m.id, m.readAt]), [[1, null], [2, null], [3, 'x']])
})

test('đã xem chỉ tính tin của người gửi đó, tới đúng mốc', () => {
  const out = markRead([msg(1), msg(2, 2), msg(3), msg(4)], 1, 3, 'nay')
  assert.deepEqual(out.map(m => m.readAt), ['nay', null, 'nay', null])
})

test('vạch ngày', () => {
  assert.equal(startsDay(msg(1)), true)
  assert.equal(startsDay(msg(2), msg(1)), false)
  assert.equal(startsDay({ ...msg(2), createdAt: '2026-12-27T08:00:00Z' }, msg(1)), true)
})

test('chờ lâu dần trước khi nối lại, tối đa khoảng 30 giây', () => {
  assert.equal(retryDelay(0, .5), 1000)
  assert.equal(retryDelay(3, .5), 8000)
  assert.ok(retryDelay(50, 1) <= 37_500)
})

test('đứt thì tự nối lại; đóng rồi thì thôi', t => {
  t.mock.timers.enable({ apis: ['setTimeout', 'setInterval', 'Date'] })
  const sockets: { onopen?: () => void; onmessage?: (e: { data: string }) => void; onclose?: () => void; close: () => void }[] = []
  Object.assign(globalThis, {
    location: { protocol: 'https:', host: 'miu.test' },
    document: { visibilityState: 'visible', addEventListener() {}, removeEventListener() {} },
    addEventListener() {}, removeEventListener() {},
    WebSocket: class { constructor(url: string) { assert.equal(url, 'wss://miu.test/api/live'); sockets.push(this as never) } close() {} },
  })
  const got: LiveEvent['type'][] = []
  let refused = 0
  const off = onLive(e => got.push(e.type))
  const stop = connectLive(() => refused++)
  sockets[0].onopen!()
  sockets[0].onmessage!({ data: '{"type":"ping","data":null}' })
  sockets[0].onmessage!({ data: '{"type":"typing","data":{"id":2}}' })
  assert.deepEqual(got, ['open', 'typing'])
  sockets[0].onclose!()
  assert.equal(refused, 0)
  t.mock.timers.tick(1300)
  assert.equal(sockets.length, 2)
  sockets[1].onclose!()   // chưa mở được đã đóng
  assert.equal(refused, 1)
  t.mock.timers.tick(2600)
  assert.equal(sockets.length, 3)
  sockets[2].onopen!()
  t.mock.timers.tick(80_000)   // im lặng quá lâu
  assert.equal(sockets.length, 4)
  stop(); off()
  t.mock.timers.tick(200_000)
  assert.equal(sockets.length, 4)
})
