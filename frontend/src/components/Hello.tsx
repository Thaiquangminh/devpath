import { Miu, type Mood } from './Miu'
import { useMiuUnlock } from './miuGear'

const greeting = () => {
  const h = new Date().getHours()
  return h < 11 ? 'Chào buổi sáng' : h < 13 ? 'Chào buổi trưa' : h < 18 ? 'Chào buổi chiều' : 'Chào buổi tối'
}
const lateNight = () => { const h = new Date().getHours(); return h >= 23 || h < 5 }

/**
 * Lời chào đầu trang của Miu. Tâm trạng theo việc học hôm nay:
 * đạt mục tiêu thì mừng, đã học thì vui, khuya chưa học thì buồn ngủ, còn lại thì vẫy tay.
 * Chuỗi ngày học (`streak`, kỷ lục `best`) dùng để mở phụ kiện cho Miu.
 */
export function Hello({ name, done, goal, streak, best, hint }: { name: string; done?: number; goal: number; streak?: number; best?: number; hint?: string }) {
  useMiuUnlock(streak, best)
  let mood: Mood = 'wave'
  let line: string
  if (done === undefined) line = 'Hôm nay mình học gì nào?'
  else if (done >= goal) { mood = 'cheer'; line = 'Hôm nay đạt mục tiêu rồi. Giỏi lắm!' }
  else if (done > 0) { mood = 'happy'; line = `Còn ${goal - done} việc nữa là đạt mục tiêu hôm nay.` }
  else if (lateNight()) { mood = 'sleep'; line = 'Khuya rồi đó. Làm một bài ngắn rồi đi ngủ nhé.' }
  else if (streak) line = `Học một bài để giữ chuỗi ${streak} ngày nhé!`
  else line = hint ? `Bắt đầu nhẹ nhàng: ${hint}.` : 'Bắt đầu nhẹ nhàng với một bài nhỏ thôi.'
  const date = new Date().toLocaleDateString('vi-VN', { weekday: 'long', day: 'numeric', month: 'long' })
  return (
    <header className="hello">
      <Miu mood={mood} size={108} className="miu-enter" label={`Miu đang ${mood === 'cheer' ? 'ăn mừng' : mood === 'sleep' ? 'buồn ngủ' : 'chào bạn'}`} />
      <div className="bubble-say">
        <h1>{greeting()}, {name}!</h1>
        <p>{line}</p>
        <small className="muted date">{date[0].toUpperCase() + date.slice(1)}</small>
      </div>
    </header>
  )
}
