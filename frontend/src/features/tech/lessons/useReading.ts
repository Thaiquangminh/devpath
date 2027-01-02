import { useEffect, useRef, useState } from 'react'
import { toast } from '@/components/effects'
import { readOwn, removeOwn, writeOwn } from '@/lib/own'

// Mục đang đọc trong mục lục
export function useActiveHeading(deps: unknown) {
  const [active, setActive] = useState('')
  useEffect(() => {
    const seen = new IntersectionObserver(entries => {
      const hit = entries.find(e => e.isIntersecting)
      if (hit) setActive(hit.target.id)
    }, { rootMargin: '-80px 0px -65% 0px' })
    document.querySelectorAll('.prose [id^=muc-]').forEach(h => seen.observe(h))
    return () => seen.disconnect()
  }, [deps])
  return active
}

/** Nhớ chỗ đang đọc: lần sau mở lại bài thì cuộn về đó (chỉ khi đã đọc xuống đủ xa). */
export function useResume(key: string, deps: unknown[]) {
  const storage = `scroll:${key}`
  const first = useRef(true)
  useEffect(() => {
    if (!first.current) { window.scrollTo(0, 0); return }   // đổi tab Lý thuyết/Thực hành thì về đầu
    first.current = false
    const saved = readOwn<number>(storage) ?? 0
    if (saved > 600) {
      requestAnimationFrame(() => {
        window.scrollTo({ top: saved })
        toast('Đã về chỗ bạn đang đọc', undefined, '📖')
      })
    }
  }, deps) // eslint-disable-line
  useEffect(() => {
    let timer = 0
    const onScroll = () => {
      clearTimeout(timer)
      timer = window.setTimeout(() => {
        // Gần cuối trang thì coi như đã đọc xong, lần sau bắt đầu từ đầu
        const atEnd = scrollY + innerHeight > document.documentElement.scrollHeight - 300
        if (atEnd || scrollY < 600) removeOwn(storage)
        else writeOwn(storage, Math.round(scrollY))
      }, 400)
    }
    addEventListener('scroll', onScroll, { passive: true })
    return () => { clearTimeout(timer); removeEventListener('scroll', onScroll) }
  }, [storage])
}
