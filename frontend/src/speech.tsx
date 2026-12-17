import { useEffect, useRef, useState } from 'react'

/** Đọc to văn bản bằng giọng có sẵn trong trình duyệt (ưu tiên giọng tiếng Việt). Không cần server. */
export const speechSupported = typeof speechSynthesis !== 'undefined' && typeof SpeechSynthesisUtterance !== 'undefined'

/** Chia văn bản thành các đoạn ngắn: trình duyệt hay tự ngắt giữa chừng khi đọc một đoạn quá dài. */
function chunks(text: string) {
  const out: string[] = []
  for (const para of text.split(/\n+/)) {
    let cur = ''
    for (const sentence of para.split(/(?<=[.!?…:;])\s+/)) {
      if ((cur + sentence).length > 220 && cur) { out.push(cur); cur = '' }
      cur += (cur ? ' ' : '') + sentence
    }
    if (cur.trim()) out.push(cur)
  }
  return out
}

export function useSpeech() {
  const [state, setState] = useState<'idle' | 'playing' | 'paused'>('idle')
  const [progress, setProgress] = useState(0)
  const [rate, setRate] = useState(1)
  const run = useRef(0)   // số lượt đọc, để lượt cũ tự dừng khi bắt đầu lượt mới

  const stop = () => { run.current++; speechSynthesis.cancel(); setState('idle'); setProgress(0) }
  useEffect(() => () => { speechSynthesis.cancel() }, [])   // rời trang thì thôi đọc

  function play(text: string, speed = rate) {
    if (!speechSupported) return
    speechSynthesis.cancel()
    const id = ++run.current
    const parts = chunks(text)
    if (!parts.length) return
    const voices = speechSynthesis.getVoices()
    const voice = voices.find(v => v.lang.toLowerCase().startsWith('vi')) ?? null
    setState('playing')
    const next = (i: number) => {
      if (id !== run.current) return
      if (i >= parts.length) { setState('idle'); setProgress(0); return }
      setProgress(i / parts.length)
      const u = new SpeechSynthesisUtterance(parts[i])
      u.lang = voice?.lang ?? 'vi-VN'
      if (voice) u.voice = voice
      u.rate = speed
      u.onend = () => next(i + 1)
      u.onerror = e => { if (e.error !== 'canceled' && e.error !== 'interrupted') setState('idle') }
      speechSynthesis.speak(u)
    }
    next(0)
  }
  const pause = () => { speechSynthesis.pause(); setState('paused') }
  const resume = () => { speechSynthesis.resume(); setState('playing') }
  const hasVietnamese = () => speechSynthesis.getVoices().some(v => v.lang.toLowerCase().startsWith('vi'))
  return { state, progress, rate, setRate, play, pause, resume, stop, hasVietnamese }
}

/** Văn bản thuần của bài học để đọc: bỏ khối code, giữ tiêu đề và đoạn văn. */
export function readableText(html: string) {
  const doc = new DOMParser().parseFromString(html, 'text/html')
  doc.querySelectorAll('pre, .code, table, script, style').forEach(e => e.remove())
  doc.querySelectorAll('h1,h2,h3,h4').forEach(h => { h.textContent = `${h.textContent}.` })
  doc.querySelectorAll('li, p, h1, h2, h3, h4').forEach(e => e.append('\n'))
  return (doc.body.textContent ?? '').replace(/[ \t]+/g, ' ').replace(/\n\s*\n/g, '\n').trim()
}
