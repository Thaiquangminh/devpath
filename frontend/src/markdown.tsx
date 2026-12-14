import { useMemo } from 'react'
import { marked } from 'marked'
import DOMPurify from 'dompurify'
import hljs from 'highlight.js/lib/core'
import sql from 'highlight.js/lib/languages/sql'
hljs.registerLanguage('sql', sql)

export const Markdown = ({ text }: { text: string }) => {
  const html = useMemo(() => DOMPurify.sanitize(marked.parse(text, { async: false, breaks: true }) as string), [text])
  return <div className="prose" dangerouslySetInnerHTML={{ __html: html }} />
}

export const Sql = ({ code }: { code: string }) => {
  const html = useMemo(() => hljs.highlight(code, { language: 'sql' }).value, [code])
  return <pre className="sql"><code dangerouslySetInnerHTML={{ __html: html }} /></pre>
}
