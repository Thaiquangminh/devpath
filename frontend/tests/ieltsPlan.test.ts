import assert from 'node:assert/strict'
import { test } from 'node:test'
import { daysLeft, nextUp, planFor, weakestKind } from '../src/features/english/ielts/plan.ts'
import { reminderIcs } from '../src/utils/reminder.ts'

const tests = [{ id: 't1', title: 'Đề 1', drills: [{ mode: 'r1-gap', kind: 'gap', questions: 5 }, { mode: 'r1-tfng', kind: 'tfng', questions: 5 }] }]
const done = (mode: string, score: number, createdAt = '2027-01-01T08:00:00') => ({ testId: 't1', mode, score, total: 5, createdAt })

test('số ngày còn lại: qua ngày thi hoặc chưa đặt thì null', () => {
  const today = new Date(2027, 0, 2)
  assert.equal(daysLeft('2027-01-12', today), 10)
  assert.equal(daysLeft('2027-01-02', today), 0)
  assert.equal(daysLeft('2027-01-01', today), null)
  assert.equal(daysLeft('', today), null)
})

test('dạng yếu nhất và lượt tiếp theo dựa vào lịch sử', () => {
  assert.equal(weakestKind([done('r1-gap', 4), done('r1-tfng', 1)]), 'tfng')
  assert.equal(weakestKind([done('listening', 1)]), null)
  assert.equal(nextUp([{ testId: 't1', mode: 'r1' }, { testId: 't1', mode: 'r2' }], [done('r1', 5)])?.mode, 'r2')
})

test('mỗi ngày một việc chính và phần ôn; ngày thi chỉ ôn nhẹ', () => {
  const friday = new Date(2027, 0, 1)
  const tasks = planFor(friday, '2027-03-01', tests, [done('r1-tfng', 1, '2026-12-20T08:00:00')])
  assert.deepEqual(tasks.map(t => t.to), ['/en/ielts/t1/r1-tfng', '/today'])
  assert.equal(planFor(friday, '2027-01-01', tests, []).length, 1)
  assert.deepEqual(planFor(friday, '', tests, []), [])
})

test('lịch nhắc lặp mỗi ngày đến ngày thi, giờ đã qua thì bắt đầu từ mai', () => {
  const ics = reminderIcs('Học IELTS, sau bữa tối', '20:00', 20, '2027-03-01', new Date(2027, 0, 2, 21, 0))
  assert.match(ics, /DTSTART:20270103T200000\r\n/)
  assert.match(ics, /DTEND:20270103T202000\r\n/)
  assert.match(ics, /RRULE:FREQ=DAILY;UNTIL=20270301T235959\r\n/)
  assert.match(ics, /SUMMARY:Học IELTS\\, sau bữa tối\r\n/)
})
