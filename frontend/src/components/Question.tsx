import type { ReactNode } from 'react'
import { Markdown } from '@/components/markdown'
import { inlineParts } from '@/utils/text'

/** Chữ một dòng, hiểu `code` và **đậm**. */
export const Inline = ({ text }: { text: string }) => <>{inlineParts(text).map((p, i) => p.kind === 'code' ? <code key={i}>{p.text}</code> : p.kind === 'bold' ? <strong key={i}>{p.text}</strong> : p.text)}</>

/** Đề của một câu trắc nghiệm: câu hỏi, rồi tới đoạn code hoặc bảng số liệu nếu có. */
export const QuestionText = ({ text, body, before }: { text: string; body?: string; before?: ReactNode }) => (
  <>
    <h3>{before}<Inline text={text} /></h3>
    {body && <div className="question-body"><Markdown text={body} /></div>}
  </>
)
