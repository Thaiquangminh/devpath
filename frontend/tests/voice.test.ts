// Chạy: cd frontend && node --test tests/*.test.ts   (Node 22.18 trở lên, không cần cài thêm gì)
import assert from 'node:assert/strict'
import { test } from 'node:test'
import { accuracy, alignReading, normalize } from '../src/lib/voice.ts'

const words = (s: string) => s.split(' ')
const states = (expected: string, spoken: string, opts = {}) => alignReading(words(expected), spoken, opts).map(w => w.state).join(' ')

test('đọc đúng cả câu, không tính hoa thường và dấu câu', () => {
  const r = alignReading(words("I don't like Mondays."), 'i dont like mondays')
  assert.equal(accuracy(r), 100)
})

test('từ đọc sai có kèm từ nghe được', () => {
  const r = alignReading(words('the cat sat down'), 'the dog sat down')
  assert.deepEqual(r[1], { text: 'cat', state: 'wrong', heard: 'dog' })
  assert.equal(accuracy(r), 75)
})

test('từ bỏ sót ở giữa là missed, phần chưa đọc tới là pending và không tính lỗi', () => {
  assert.equal(states('one big red apple', 'one red apple'), 'ok missed ok ok')
  assert.equal(states('one big red apple', 'one big'), 'ok ok pending pending')
  assert.equal(accuracy(alignReading(words('one big red apple'), 'one big')), 100)
})

test('complete: phần thiếu ở cuối tính là bỏ sót', () =>
  assert.equal(states('one big red apple', 'one big', { complete: true }), 'ok ok missed missed'))

test('đọc to bỏ qua lệch một chữ ở từ dài; strict (nghe chép) thì không', () => {
  assert.equal(states('important meeting', 'importent meeting'), 'ok ok')
  assert.equal(states('important meeting', 'importent meeting', { strict: true, complete: true }), 'wrong ok')
})

test('số viết bằng chữ và bằng số là một', () => {
  assert.equal(normalize('7'), normalize('seven'))
  assert.equal(states('seven days', '7 days'), 'ok ok')
})

test('chưa nói gì thì 0%', () => assert.equal(accuracy(alignReading(words('hello there'), '')), 0))

test('nghe chép: từ gõ thừa hiện đúng chỗ và bị trừ điểm như một từ sai', () => {
  const r = alignReading(words('the cat sat'), 'the big fat cat sat', { strict: true, complete: true })
  assert.deepEqual(r.map(w => [w.text, w.state]), [['the', 'ok'], ['big', 'extra'], ['fat', 'extra'], ['cat', 'ok'], ['sat', 'ok']])
  assert.equal(accuracy(r), 60)
})

test('nghe chép: gõ thừa ở đầu và cuối câu', () => {
  assert.equal(states('cat sat', 'a cat sat down now', { strict: true, complete: true }), 'extra ok ok extra extra')
  assert.equal(states('cat sat', 'cat sat', { strict: true, complete: true }), 'ok ok')
})

test('gõ lặp cả câu nhiều lần không ăn gian được điểm', () =>
  assert.ok(accuracy(alignReading(words('the cat sat'), 'the cat sat the cat sat the cat sat', { strict: true, complete: true })) <= 34))

test('đọc to: từ nói thừa bỏ qua, mỗi từ trong bài vẫn đúng một kết quả', () => {
  const r = alignReading(words('the cat sat'), 'um the uh cat sat okay')
  assert.equal(r.length, 3)
  assert.equal(accuracy(r), 100)
})

test('từ ghép có gạch nối gõ hoặc nhận thành hai từ vẫn đúng', () => {
  assert.equal(states('a well-known self-made man', 'a well known self made man'), 'ok ok ok ok')
  assert.equal(states('a well-known man', 'a well known man', { strict: true, complete: true }), 'ok ok ok')
  assert.equal(states('state-of-the-art lab', 'state of the art lab', { strict: true, complete: true }), 'ok ok')
  assert.equal(states('a well-known man', 'a well man', { complete: true }), 'ok wrong ok')
})

test('dấu câu đứng riêng không bị tính là đọc sai', () => {
  assert.equal(states('yes — of course', 'yes of course', { complete: true }), 'ok ok ok ok')
  assert.equal(states('yes — of course', 'yes'), 'ok pending pending pending')
})

test('bỏ trống: mọi từ là bỏ sót, 0%', () => {
  const r = alignReading(words('the cat sat'), '  ', { strict: true, complete: true })
  assert.ok(r.every(w => w.state === 'missed'))
  assert.equal(accuracy(r), 0)
  assert.equal(accuracy([]), 0)
})
