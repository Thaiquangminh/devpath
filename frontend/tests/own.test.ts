import assert from 'node:assert/strict'
import { beforeEach, test } from 'node:test'
import { ownNames, readOwn, removeOwn, setOwner, validAnswers, writeOwn } from '../src/lib/own.ts'
import { MemoryStorage, useMemoryStorage } from './helpers.ts'

let store: MemoryStorage
beforeEach(() => { store = useMemoryStorage(); setOwner(null) })

test('hai tài khoản trên một máy không thấy nháp của nhau', () => {
  setOwner(1); writeOwn('quiz:git:week-1', { a: 1 })
  setOwner(2)
  assert.equal(readOwn('quiz:git:week-1'), null)
  writeOwn('quiz:git:week-1', { a: 2 })
  setOwner(1)
  assert.deepEqual(readOwn('quiz:git:week-1'), { a: 1 })
})

test('tài khoản 1 không đọc nhầm khóa của tài khoản 12', () => {
  setOwner(12); writeOwn('toeic:t:full', 'x')
  setOwner(1)
  assert.deepEqual(ownNames('toeic:'), [])
})

test('chưa đăng nhập thì không đọc, không ghi gì', () => {
  writeOwn('essay:git/1', 'bí mật')
  assert.equal(store.length, 0)
  assert.equal(readOwn('essay:git/1'), null)
  assert.deepEqual(ownNames(''), [])
})

test('xóa và liệt kê theo đầu tên', () => {
  setOwner(1)
  writeOwn('toeic:a:full', 1); writeOwn('toeic:b:part5', 2); writeOwn('mock:git', 3)
  assert.deepEqual(ownNames('toeic:').sort(), ['toeic:a:full', 'toeic:b:part5'])
  removeOwn('toeic:a:full')
  assert.deepEqual(ownNames('toeic:'), ['toeic:b:part5'])
})

test('nháp cũ chưa có chủ: người đăng nhập đầu tiên nhận, người sau không thấy', () => {
  store.setItem('devpath:toeic:test-01:full', '{"token":"t"}')
  store.setItem('devpath:essay:git/3', 'bài làm "có ngoặc kép"')
  store.setItem('devpath:scroll:git/3', '900')
  store.setItem('quiz:git:week-1:2', '{"w1-1":0}')
  store.setItem('devpath:prefs', '{"theme":"dark"}')
  setOwner(1)
  assert.deepEqual(readOwn('toeic:test-01:full'), { token: 't' })
  assert.equal(readOwn('essay:git/3'), 'bài làm "có ngoặc kép"')
  assert.equal(readOwn('scroll:git/3'), 900)
  assert.equal(store.getItem('devpath:toeic:test-01:full'), null)
  assert.equal(store.getItem('quiz:git:week-1:2'), null, 'id câu đã đổi nên bỏ nháp test cũ')
  assert.equal(store.getItem('devpath:prefs'), '{"theme":"dark"}', 'tùy chọn theo máy giữ nguyên')
  setOwner(2)
  assert.equal(readOwn('essay:git/3'), null)
})

test('nháp cũ không đè lên nháp mới đã có', () => {
  setOwner(1); writeOwn('essay:git/3', 'mới')
  store.setItem('devpath:essay:git/3', 'cũ')
  setOwner(1)
  assert.equal(readOwn('essay:git/3'), 'mới')
})

test('dữ liệu hỏng hoặc bộ nhớ bị chặn thì coi như chưa có, không văng lỗi', () => {
  setOwner(1)
  store.setItem('devpath:u1:mock:git', '{hỏng')
  assert.equal(readOwn('mock:git'), null)
  const boom = () => { throw new Error('SecurityError') }
  Object.defineProperty(globalThis, 'localStorage', { value: { get length() { return boom() }, getItem: boom, setItem: boom, removeItem: boom, key: boom }, configurable: true, writable: true })
  assert.doesNotThrow(() => { setOwner(1); writeOwn('a', 1); removeOwn('a') })
  assert.equal(readOwn('a'), null)
  assert.deepEqual(ownNames(''), [])
})

test('validAnswers bỏ câu không còn trong đề và lựa chọn sai phạm vi', () => {
  const questions = [{ id: 'a', options: ['x', 'y'] }, { id: 'b', options: ['x', 'y'] }, { id: 'c', options: ['x', 'y'] }]
  assert.deepEqual(validAnswers({ a: 1, b: 2, c: '0', d: 0 }, questions), { a: 1 })
  assert.deepEqual(validAnswers({ a: -1, b: 0.5, c: 0 }, questions), { c: 0 })
  for (const bad of [null, undefined, 'x', 3, []]) assert.deepEqual(validAnswers(bad, questions), {})
})
