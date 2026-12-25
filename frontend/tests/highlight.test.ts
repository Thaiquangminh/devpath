import assert from 'node:assert/strict'
import { test } from 'node:test'
import { collapse, mapChunks, nthIndex, segments } from '../src/features/tech/lessons/highlight.ts'

/** Chữ được tô, theo từng đoạn. */
const painted = (chunks: string[], marks: { id: number; quote: string; occurrence: number }[]) =>
  segments(chunks, marks).map(s => [s.id, chunks[s.chunk].slice(s.from, s.to)])

test('gộp khoảng trắng qua nhiều nút chữ', () => {
  assert.equal(collapse('  a \n\t b  '), 'a b')
  assert.equal(mapChunks(['  Xin ', ' chào\n\n', 'bạn']).text, 'Xin chào bạn')
})

test('nthIndex đếm cả chỗ chồng nhau, thiếu thì -1', () => {
  assert.equal(nthIndex('aaaa', 'aa', 2), 2)
  assert.equal(nthIndex('aaaa', 'aa', 3), -1)
  assert.equal(nthIndex('abc', '', 0), -1)
})

test('tô trong một nút và qua nhiều nút (chữ đậm ở giữa)', () => {
  assert.deepEqual(painted(['Lệnh git commit lưu lại'], [{ id: 1, quote: 'git commit', occurrence: 0 }]), [[1, 'git commit']])
  assert.deepEqual(painted(['Lệnh ', 'git', ' commit lưu'], [{ id: 1, quote: 'git commit', occurrence: 0 }]), [[1, 'git'], [1, ' commit']])
})

test('chọn đúng lần xuất hiện', () => {
  const s = segments(['role A, role B, role C'], [{ id: 5, quote: 'role', occurrence: 2 }])
  assert.deepEqual(s, [{ chunk: 0, from: 16, to: 20, id: 5 }])
})

test('nhiều khoảng trắng hoặc xuống dòng bên trong vẫn là một đoạn liền', () =>
  assert.deepEqual(painted(['a   git\n  commit b'], [{ id: 1, quote: 'git commit', occurrence: 0 }]), [[1, 'git\n  commit']]))

test('hai chỗ tô chồng nhau: chỗ sau nằm trên, không đoạn nào đè đoạn nào', () => {
  const chunks = ['một hai ba bốn']
  const s = segments(chunks, [{ id: 1, quote: 'một hai ba', occurrence: 0 }, { id: 2, quote: 'hai', occurrence: 0 }])
  assert.deepEqual(s.map(x => [x.id, chunks[0].slice(x.from, x.to)]), [[1, 'một '], [2, 'hai'], [1, ' ba']])
  for (let i = 1; i < s.length; i++) assert.ok(s[i].from >= s[i - 1].to)
})

test('hai chỗ tô liền nhau không bị nhập làm một', () =>
  assert.deepEqual(painted(['abcd'], [{ id: 1, quote: 'ab', occurrence: 0 }, { id: 2, quote: 'cd', occurrence: 0 }]), [[1, 'ab'], [2, 'cd']]))

test('bài đã sửa, không còn câu cũ: bỏ qua, các chỗ khác vẫn tô', () =>
  assert.deepEqual(painted(['nội dung mới'], [{ id: 1, quote: 'câu cũ', occurrence: 0 }, { id: 2, quote: 'mới', occurrence: 0 }]), [[2, 'mới']]))

test('bài dài với nhiều chỗ tô vẫn nhanh', () => {
  const chunks = Array.from({ length: 4000 }, (_, i) => `đoạn số ${i} có vài chữ để tô sáng. `)
  const marks = Array.from({ length: 200 }, (_, i) => ({ id: i, quote: `đoạn số ${i * 20} có`, occurrence: 0 }))
  const start = performance.now()
  assert.equal(segments(chunks, marks).length, 200)
  assert.ok(performance.now() - start < 1500)
})
