import assert from 'node:assert/strict'
import { test } from 'node:test'
import { clampCrop, cropSource } from '../src/utils/crop.ts'
import { initials } from '../src/utils/text.ts'

test('chưa kéo thì lấy ô vuông giữa ảnh', () => {
  assert.deepEqual(cropSource({ zoom: 1, x: 0, y: 0 }, 400, 200, 100), { x: 100, y: 0, size: 200 })
})

test('kéo quá tay vẫn không hở mép', () => {
  for (const [w, h] of [[400, 200], [200, 400], [300, 300], [3000, 17]])
    for (const zoom of [0.1, 1, 2.5, 99])
      for (const d of [-9999, 0, 9999]) {
        const s = cropSource(clampCrop({ zoom, x: d, y: -d }, w, h, 260), w, h, 260)
        assert.ok(s.x >= -1e-6 && s.y >= -1e-6 && s.x + s.size <= w + 1e-6 && s.y + s.size <= h + 1e-6, `${w}x${h} zoom ${zoom} kéo ${d}`)
      }
})

test('kéo ảnh sang phải thì thấy phần bên trái', () => {
  assert.ok(cropSource(clampCrop({ zoom: 1, x: 50, y: 0 }, 400, 200, 100), 400, 200, 100).x < 100)
})

test('chữ cái đầu của tên', () => {
  assert.equal(initials('Trần Văn An'), 'VA')
  assert.equal(initials('  miu '), 'M')
  assert.equal(initials('😀 vui'), '😀V')
  assert.equal(initials(''), '')
})
