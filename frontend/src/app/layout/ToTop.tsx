import { useEffect, useState } from 'react'

/** Nút lên đầu trang, hiện khi đã cuộn xuống xa. */
export function ToTop() {
  const [show, setShow] = useState(false)
  useEffect(() => {
    const onScroll = () => setShow(scrollY > 900)
    addEventListener('scroll', onScroll, { passive: true })
    return () => removeEventListener('scroll', onScroll)
  }, [])
  return <button className={`to-top ${show ? 'on' : ''}`} tabIndex={show ? 0 : -1} aria-hidden={!show} onClick={() => scrollTo({ top: 0, behavior: 'smooth' })} aria-label="Lên đầu trang">↑</button>
}
