import { useSyncExternalStore } from 'react'

/** Tùy chọn hiển thị, lưu trong trình duyệt (không cần server). */
export interface Prefs {
  theme: 'system' | 'light' | 'dark'
  fontSize: number      // cỡ chữ bài học, px
  dailyGoal: number     // số việc mỗi ngày (tick lý thuyết, thực hành, nộp test)
  wide: boolean         // bài học dàn rộng, ẩn cột bên
  mode: 'tech' | 'english'   // môn đang học
  enGoal: number        // số lượt luyện tiếng Anh mỗi ngày (ôn một từ, đọc một bài, một lượt nói… mỗi việc tính một lượt)
  sound: boolean        // âm thanh khi trả lời đúng/sai
  cheer: boolean        // Miu ló ra cổ vũ sau mỗi câu trả lời
  miuWear: string       // phụ kiện Miu đang đeo ('' = không đeo)
  miuBest: number       // chuỗi ngày học dài nhất đã thấy (mở khóa phụ kiện)
  toeicGoal: number     // điểm TOEIC mục tiêu (thang 990), 0 = chưa đặt
  toeicRate: number     // tốc độ đọc phần nghe TOEIC (1 = như đề thật)
  enTrack: 'toeic' | 'ielts'   // lộ trình ôn thi tiếng Anh đang chọn
  ieltsGoal: number     // band IELTS mục tiêu, 0 = chưa đặt
  ieltsExam: string     // ngày thi IELTS (yyyy-mm-dd), '' = chưa đặt
  ieltsRate: number     // tốc độ đọc khi luyện nghe IELTS
  studyTime: string     // giờ nhắc học (HH:MM)
  studyCue: string      // việc làm ngay trước giờ học ("ăn tối xong")
}

const defaults: Prefs = { theme: 'system', fontSize: 16, dailyGoal: 2, wide: false, mode: 'tech', enGoal: 20, sound: true, cheer: true, miuWear: '', miuBest: 0, toeicGoal: 0, toeicRate: 1, enTrack: 'toeic', ieltsGoal: 0, ieltsExam: '', ieltsRate: 1, studyTime: '20:00', studyCue: '' }

const key = 'devpath:prefs'

const listeners = new Set<() => void>()

let current: Prefs = (() => {
  try { return { ...defaults, ...JSON.parse(localStorage.getItem(key) ?? '{}') } } catch { return defaults }
})()

export function setPrefs(change: Partial<Prefs>) {
  current = { ...current, ...change }
  try { localStorage.setItem(key, JSON.stringify(current)) } catch { /* bị chặn lưu trữ thì chỉ giữ trong phiên */ }
  apply()
  listeners.forEach(l => l())
}

export const usePrefs = () => useSyncExternalStore(l => { listeners.add(l); return () => listeners.delete(l) }, () => current)

const dark = matchMedia('(prefers-color-scheme: dark)')

export const resolvedTheme = () => current.theme === 'system' ? (dark.matches ? 'dark' : 'light') : current.theme

function apply() {
  const root = document.documentElement
  root.dataset.theme = resolvedTheme()
  root.style.colorScheme = resolvedTheme()
  root.style.setProperty('--read-size', `${current.fontSize}px`)
}

dark.addEventListener('change', () => { apply(); listeners.forEach(l => l()) })

apply()

/** Bấm nút đổi giao diện: theo máy → sáng → tối → theo máy. */
export const nextTheme = (t: Prefs['theme']): Prefs['theme'] => t === 'system' ? 'light' : t === 'light' ? 'dark' : 'system'

export const themeName = { system: 'Theo máy', light: 'Sáng', dark: 'Tối' } as const
