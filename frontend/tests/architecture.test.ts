import assert from 'node:assert/strict'
import { readdirSync, readFileSync } from 'node:fs'
import { dirname, join, relative, resolve } from 'node:path'
import { test } from 'node:test'
import { fileURLToPath } from 'node:url'

// Luật phụ thuộc một chiều: phần dùng chung → features → app
const src = fileURLToPath(new URL('../src', import.meta.url))
const files = readdirSync(src, { recursive: true, encoding: 'utf8' }).filter(f => /\.tsx?$/.test(f))

/** Mọi import trong một file, quy về đường dẫn tính từ src/. */
const importsOf = (file: string) =>
  [...readFileSync(join(src, file), 'utf8').matchAll(/(?:from\s+|import\s*\(\s*|import\s+|new URL\(\s*)'([@.][^']*)'/g)]
    .map(([, to]) => ({ to, dynamic: false }))
    .concat([...readFileSync(join(src, file), 'utf8').matchAll(/import\s*\(\s*'([@.][^']*)'/g)].map(([, to]) => ({ to, dynamic: true })))
    .filter(i => i.to.startsWith('@/') || i.to.startsWith('.'))
    .map(i => ({ ...i, to: i.to.startsWith('@/') ? i.to.slice(2) : relative(src, resolve(src, dirname(file), i.to)) }))

/** features/tech/lessons/DayPage.tsx → features/tech/lessons */
const featureOf = (path: string) => /^features\/[^/]+\/[^/]+/.exec(path)?.[0]

test('phần dùng chung không phụ thuộc features hay app', () => {
  const bad = files.filter(f => /^(api|components|hooks|lib|utils)\//.test(f))
    .flatMap(f => importsOf(f).filter(i => /^(features|app)\//.test(i.to)).map(i => `${f} → ${i.to}`))
  assert.deepEqual(bad, [])
})

test('features không phụ thuộc app', () => {
  const bad = files.filter(f => f.startsWith('features/'))
    .flatMap(f => importsOf(f).filter(i => i.to.startsWith('app/')).map(i => `${f} → ${i.to}`))
  assert.deepEqual(bad, [])
})

test('tính năng này chỉ dùng tính năng khác qua index.ts (trừ import() tải lười)', () => {
  const bad = files.filter(f => f.startsWith('features/')).flatMap(f => {
    const lazy = new Set(importsOf(f).filter(i => i.dynamic).map(i => i.to))
    return importsOf(f)
      .filter(i => featureOf(i.to) && featureOf(i.to) !== featureOf(f) && featureOf(i.to) !== i.to && !lazy.has(i.to))
      .map(i => `${f} → ${i.to}`)
  })
  assert.deepEqual(bad, [])
})
