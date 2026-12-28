import assert from 'node:assert/strict'
import { test } from 'node:test'
import { clock } from '../src/utils/clock.ts'
import { shuffle } from '../src/utils/random.ts'
import { calmHeading, inlineParts } from '../src/utils/text.ts'

test('clock: phút, giờ, số âm và số lẻ', () => {
  assert.equal(clock(0), '0:00')
  assert.equal(clock(9), '0:09')
  assert.equal(clock(605), '10:05')
  assert.equal(clock(3599), '59:59')
  assert.equal(clock(3600), '1:00:00')
  assert.equal(clock(7265), '2:01:05')
  assert.equal(clock(-3), '0:00')
  assert.equal(clock(59.6), '1:00')
})

test('shuffle giữ đủ phần tử, không sửa mảng gốc', () => {
  const list = Object.freeze([1, 2, 3, 4, 5])
  assert.deepEqual(shuffle(list).sort(), [1, 2, 3, 4, 5])
  assert.deepEqual(shuffle([]), [])
  assert.deepEqual(shuffle([7]), [7])
})

test('shuffle đều: mỗi phần tử đứng đầu với xác suất gần như nhau', () => {
  // Bộ sinh số cố định để test không lúc đậu lúc rớt
  let x = 42
  const random = () => (x = (x * 1664525 + 1013904223) % 2 ** 32) / 2 ** 32
  const first = [0, 0, 0, 0]
  for (let i = 0; i < 20000; i++) first[shuffle([0, 1, 2, 3], random)[0]]++
  for (const n of first) assert.ok(Math.abs(n - 5000) < 400, first.join())
})

test('tiêu đề in hoa toàn bộ được hạ chữ, giữ từ viết tắt và tên riêng', () => {
  assert.equal(calmHeading('HTTP LÀ GÌ'), 'HTTP là gì')
  assert.equal(calmHeading('REQUEST TRONG ASP.NET CORE (ĐỀ BÀI "REQUEST LIFECYCLE")'), 'Request trong ASP.NET Core (đề bài "request lifecycle")')
  assert.equal(calmHeading('VÒNG ĐỜI DbContext (ÔN LẠI NGÀY 020)'), 'Vòng đời DbContext (ôn lại ngày 020)')
  assert.equal(calmHeading('Lý thuyết chi tiết'), 'Lý thuyết chi tiết')
})

test('inlineParts: code và chữ đậm, dấu lẻ giữ nguyên', () => {
  const parts = (text: string) => inlineParts(text).map(p => `${p.kind}:${p.text}`)
  assert.deepEqual(parts('Gọi `Task.Run` **không** nhanh hơn?'), ['text:Gọi ', 'code:Task.Run', 'text: ', 'bold:không', 'text: nhanh hơn?'])
  assert.deepEqual(parts('`a ** b ** c`'), ['code:a ** b ** c'])
  assert.deepEqual(parts('dấu ` lẻ và 2 ** 3'), ['text:dấu ` lẻ và 2 ** 3'])
})
