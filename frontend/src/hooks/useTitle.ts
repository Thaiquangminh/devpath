import { useEffect } from 'react'

/** Tiêu đề tab trình duyệt. */
export function useTitle(title?: string) {
  useEffect(() => { document.title = title ? `${title} · Miu` : 'Miu · Học lập trình và tiếng Anh' }, [title])
}
