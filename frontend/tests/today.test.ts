import assert from 'node:assert/strict'
import { test } from 'node:test'
import { isAccepted, normalizeAnswer } from '../src/utils/englishText.ts'
import { planToday } from '../src/features/shared/daily-review/plan.ts'

const items = (name: string, n: number) => Array.from({ length: n }, (_, i) => `${name}${i + 1}`)

test('chia đều chỗ cho các nguồn, nguồn nào hết thì nguồn khác bù', () => {
  assert.deepEqual(planToday([{ due: items('a', 50) }, { due: items('b', 2) }, { due: items('c', 50) }], 10),
    ['a1', 'a2', 'a3', 'a4', 'b1', 'b2', 'c1', 'c2', 'c3', 'c4'])
})
test('câu mới chỉ dùng khi phần đến hạn không đủ', () => {
  assert.deepEqual(planToday([{ due: items('a', 2), fresh: items('mới', 9) }, { due: items('b', 1) }], 5), ['a1', 'a2', 'mới1', 'mới2', 'b1'])
  assert.deepEqual(planToday([{ due: items('a', 9), fresh: items('mới', 9) }], 5), items('a', 5))
})
test('không có gì, hoặc ít hơn số mục đã chọn', () => {
  assert.deepEqual(planToday([], 10), [])
  assert.deepEqual(planToday([{ due: [] }, { due: items('b', 3), fresh: [] }], 10), items('b', 3))
})
test('so đáp án điền giống EnglishText.Normalize ở server', () => {
  assert.equal(normalizeAnswer('  Hasn’t   Replied. '), "hasn't replied")
  assert.equal(normalizeAnswer('ok ?! '), 'ok')
  assert.ok(isAccepted('HAS NOT replied', ["hasn't replied", 'has not replied']))
  assert.ok(!isAccepted(' . ', ['.']))
  assert.ok(!isAccepted('has replied', ["hasn't replied"]))
})
