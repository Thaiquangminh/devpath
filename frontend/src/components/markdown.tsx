import { useMemo } from 'react'
import DOMPurify from 'dompurify'
import hljs from 'highlight.js/lib/core'
import bash from 'highlight.js/lib/languages/bash'
import csharp from 'highlight.js/lib/languages/csharp'
import dockerfile from 'highlight.js/lib/languages/dockerfile'
import javascript from 'highlight.js/lib/languages/javascript'
import json from 'highlight.js/lib/languages/json'
import sql from 'highlight.js/lib/languages/sql'
import yaml from 'highlight.js/lib/languages/yaml'
import { marked } from 'marked'
import { calmHeading } from '@/utils/text'

for (const [name, language] of Object.entries({ bash, csharp, dockerfile, javascript, json, sql, yaml }))
  hljs.registerLanguage(name, language)

export interface Heading { id: string; level: number; text: string }

/** Gom mục "Tóm tắt nhanh" (tới đường kẻ hoặc tiêu đề lớn kế tiếp) vào một khung riêng cho dễ đọc. */
function boxSummary(root: DocumentFragment) {
  root.querySelectorAll('h3').forEach(title => {
    if (title.textContent?.trim() !== 'Tóm tắt nhanh') return
    const box = document.createElement('div')
    box.className = 'recap'
    title.before(box)
    let node: ChildNode | null = title
    while (node && !(node instanceof Element && node.matches('hr,h1,h2'))) {
      const next: ChildNode | null = node.nextSibling
      box.append(node)
      node = next
    }
  })
}

/** Markdown → HTML đã làm sạch, tô màu code và gắn id cho tiêu đề để làm mục lục. */
export function render(text: string) {
  const holder = document.createElement('template')
  holder.innerHTML = DOMPurify.sanitize(marked.parse(text, { async: false, breaks: true }) as string)
  const headings: Heading[] = []
  holder.content.querySelectorAll('h2,h3,h4').forEach((h, i) => {
    h.id = `muc-${i}`
    headings.push({ id: h.id, level: Number(h.tagName[1]), text: calmHeading(h.textContent ?? '') })
  })
  boxSummary(holder.content)
  holder.content.querySelectorAll<HTMLElement>('pre code[class*=language-]').forEach(code => {
    const lang = /language-([\w#-]+)/.exec(code.className)?.[1] ?? ''
    if (hljs.getLanguage(lang)) code.innerHTML = hljs.highlight(code.textContent ?? '', { language: lang }).value
  })
  // Khối code có nút chép (bấm được nhờ Html bên dưới bắt sự kiện)
  holder.content.querySelectorAll('pre').forEach(pre => {
    const wrap = document.createElement('div')
    wrap.className = 'code'
    const button = document.createElement('button')
    button.className = 'copy'
    button.type = 'button'
    button.textContent = 'Chép'
    pre.replaceWith(wrap)
    wrap.append(button, pre)
  })
  // Link ra ngoài mở tab mới
  holder.content.querySelectorAll<HTMLAnchorElement>('a[href^="http"]').forEach(a => { a.target = '_blank'; a.rel = 'noopener noreferrer' })
  holder.content.querySelectorAll('table').forEach(table => {
    const wrap = document.createElement('div')
    wrap.className = 'table'
    table.replaceWith(wrap)
    wrap.append(table)
  })
  return { html: holder.innerHTML, headings }
}

function copyCode(e: React.MouseEvent) {
  const button = (e.target as Element).closest('button.copy')
  const code = button?.parentElement?.querySelector('pre')?.textContent
  if (!button || code == null) return
  navigator.clipboard.writeText(code).then(() => {
    button.textContent = 'Đã chép ✓'
    setTimeout(() => { button.textContent = 'Chép' }, 1500)
  }, () => { button.textContent = 'Không chép được' })
}

export const Html = ({ html }: { html: string }) => <div className="prose" onClick={copyCode} dangerouslySetInnerHTML={{ __html: html }} />

export const Markdown = ({ text }: { text: string }) => <Html html={useMemo(() => render(text).html, [text])} />

export const Sql = ({ code }: { code: string }) => {
  const html = useMemo(() => hljs.highlight(code, { language: 'sql' }).value, [code])
  return <pre className="sql"><code dangerouslySetInnerHTML={{ __html: html }} /></pre>
}
