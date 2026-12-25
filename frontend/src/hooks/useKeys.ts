import { useEffect, useRef } from 'react'

/** Phím đang gõ vào ô nhập liệu thì không coi là phím tắt. */
export const isTyping = (e: KeyboardEvent) => {
  const t = e.target as HTMLElement
  return t.isContentEditable || /^(INPUT|TEXTAREA|SELECT)$/.test(t.tagName)
}

/** Phím tắt của một trang; tự bỏ qua khi đang gõ chữ, đang giữ Ctrl/Alt hoặc đang mở hộp thoại. */
export function useKeys(handler: (e: KeyboardEvent) => void) {
  const latest = useRef(handler)
  latest.current = handler
  useEffect(() => {
    const onKey = (e: KeyboardEvent) => {
      if (e.ctrlKey || e.metaKey || e.altKey || isTyping(e) || document.querySelector('dialog[open]')) return
      latest.current(e)
    }
    addEventListener('keydown', onKey)
    return () => removeEventListener('keydown', onKey)
  }, [])
}
