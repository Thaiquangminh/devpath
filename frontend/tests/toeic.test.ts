import assert from 'node:assert/strict'
import { readdirSync, readFileSync } from 'node:fs'
import { beforeEach, test } from 'node:test'
import type { ToeicExam, ToeicGroup } from '../src/features/english/toeic/api.ts'
import { allDrafts, clearDraft, loadDraft, modeName, newToken, questionCount, readingPages, saveDraft, script, type Draft } from '../src/features/english/toeic/meta.ts'
import { setOwner } from '../src/lib/own.ts'
import { MemoryStorage, useMemoryStorage } from './helpers.ts'

let store: MemoryStorage
beforeEach(() => { store = useMemoryStorage(); setOwner(1) })
const draft = (at: number): Draft => ({ token: 't' + at, answers: { 1: 0 }, flags: [3], section: 0, group: 2, page: 0, left: null, elapsed: 10, at })
const group = (part: number, id: string, n = 1): ToeicGroup => ({ id, part, questions: Array.from({ length: n }, (_, i) => ({ num: i + 1, text: 'Q', options: ['a', 'b', 'c'] })) }) as unknown as ToeicGroup

test('bài làm dở: lưu, mở lại, xóa; mới nhất đứng đầu; người khác không thấy', () => {
  saveDraft('test-01', 'full', draft(1)); saveDraft('test-02', 'part5', draft(2))
  assert.deepEqual(loadDraft('test-01', 'full'), draft(1))
  assert.deepEqual(allDrafts().map(d => [d.id, d.mode]), [['test-02', 'part5'], ['test-01', 'full']])
  clearDraft('test-02', 'part5')
  assert.equal(allDrafts().length, 1)
  setOwner(2)
  assert.deepEqual(allDrafts(), [])
})

test('nháp hỏng thì coi như chưa làm', () => {
  for (const bad of ['{', 'null', '{}', '{"token":"a"}', '{"token":"a","answers":{}}']) {
    store.setItem('devpath:u1:toeic:x:full', bad)
    assert.equal(loadDraft('x', 'full'), null)
  }
  assert.deepEqual(allDrafts(), [])
})

test('phần đọc: Part 5 mỗi trang 5 câu, Part 6–7 mỗi đoạn một trang, không mất câu', () => {
  const groups = [...Array.from({ length: 7 }, (_, i) => group(5, `a${i}`)), group(6, 'b', 4), group(7, 'c', 2)]
  const pages = readingPages(groups)
  assert.deepEqual(pages.map(p => p.length), [5, 2, 1, 1])
  assert.deepEqual(pages.flat(), groups)
  assert.deepEqual(readingPages([]), [])
})

test('mỗi lần làm có token riêng', () => assert.notEqual(newToken(), newToken()))
test('tên chế độ', () => {
  assert.equal(modeName('full'), 'Thi đầy đủ')
  assert.equal(modeName('part5'), 'Part 5: Hoàn thành câu')
})

test('đề thật: phần nghe nhóm nào cũng có lời đọc', () => {
  const dir = new URL('../../content/english/toeic/', import.meta.url)
  const files = readdirSync(dir).filter(f => f.endsWith('.json'))
  assert.ok(files.length > 0)
  for (const f of files) {
    const raw = JSON.parse(readFileSync(new URL(f, dir), 'utf8'))
    const groups: ToeicGroup[] = raw.groups ?? raw.sections?.flatMap((s: { groups: ToeicGroup[] }) => s.groups) ?? raw.parts?.flatMap((p: { groups: ToeicGroup[] }) => p.groups)
    assert.ok(groups?.length, `${f}: không đọc được các nhóm câu`)
    for (const g of groups.filter(g => g.part <= 4)) {
      const lines = script(g)
      assert.ok(lines.length > 0 && lines.every(l => typeof l.t === 'string' && l.t.trim()), `${f} ${g.id}: lời đọc trống`)
    }
    assert.equal(questionCount({ sections: [{ groups }] } as unknown as ToeicExam), 200, f)
  }
})
