import assert from 'node:assert/strict'
import { test } from 'node:test'
import { levelOf, skillsOf } from '../src/utils/skills.ts'

test('mảng không có khóa thì bỏ, tiến độ gộp theo số bài', () => {
  const skills = skillsOf([{ id: 'mang-may-tinh', done: 3, total: 4 }, { id: 'he-dieu-hanh-linux', done: 0, total: 4 }, { id: 'la', done: 1, total: 1 }])
  assert.deepEqual(skills.map(s => [s.id, s.value]), [['base', 3 / 8]])
})

test('cấp độ tính theo trung bình các mảng', () => {
  assert.equal(levelOf([]).name, 'Tân binh')
  assert.equal(levelOf([1, 0, 0, 0, 0, 0]).name, 'Junior')
  assert.equal(levelOf([0.7, 0.7]).name, 'Senior')
  assert.equal(levelOf([1, 1]).next, undefined)
})
