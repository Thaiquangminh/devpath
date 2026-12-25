import { useEffect, useRef, useState } from 'react'
import { useLocation } from 'react-router-dom'
import { ANSWER_EVENT, type AnswerDetail } from '../lib/feedback'
import { usePrefs } from '../lib/prefs'
import { sfx } from '../lib/sound'
import { Miu, type Mood } from './Miu'

const rights = ['Đúng rồi!', 'Chuẩn luôn!', 'Giỏi quá!', 'Chính xác!', 'Tuyệt vời!']
const wrongs = ['Không sao, lần sau nhớ nhé', 'Suýt đúng rồi!', 'Sai một lần, nhớ lâu hơn', 'Cố lên, câu sau nhé']
const pick = (list: string[]) => list[Math.floor(Math.random() * list.length)]

/**
 * Miu ló ra ở mép phải màn hình sau mỗi câu trả lời: vui khi đúng, buồn khi sai,
 * nhảy mừng khi đúng liền 3, 5, 10, 20… câu. Đếm chuỗi lại khi sai, khi sang trang khác hoặc nghỉ quá 10 phút.
 * Tắt được trong Cài đặt ("Miu cổ vũ").
 */
export function MiuCheer() {
  const { cheer } = usePrefs()
  const { pathname } = useLocation()
  const [shown, setShown] = useState<{ id: number; mood: Mood; text: string; combo: boolean }>()
  const streak = useRef(0)
  const lastAt = useRef(0)
  useEffect(() => { streak.current = 0 }, [pathname])
  useEffect(() => {
    const onAnswer = (e: Event) => {
      const { correct } = (e as CustomEvent<AnswerDetail>).detail
      if (Date.now() - lastAt.current > 10 * 60_000) streak.current = 0
      lastAt.current = Date.now()
      streak.current = correct ? streak.current + 1 : 0
      if (!cheer) return
      const n = streak.current
      const combo = correct && (n === 3 || n === 5 || n % 10 === 0)
      if (combo) sfx.combo()
      setShown({ id: Date.now(), mood: combo ? 'cheer' : correct ? 'happy' : 'sad', text: combo ? `${n} câu đúng liền! 🔥` : pick(correct ? rights : wrongs), combo })
    }
    addEventListener(ANSWER_EVENT, onAnswer)
    return () => removeEventListener(ANSWER_EVENT, onAnswer)
  }, [cheer])
  useEffect(() => {
    if (!shown) return
    const t = setTimeout(() => setShown(undefined), shown.combo ? 2600 : 1700)
    return () => clearTimeout(t)
  }, [shown])
  if (!shown) return null
  return (
    <div key={shown.id} className={`cheer-pop ${shown.combo ? "combo" : ""}`} aria-hidden>
      <div className="bubble-say">{shown.text}</div>
      <Miu mood={shown.mood} size={shown.combo ? 96 : 80} />
    </div>
  )
}
