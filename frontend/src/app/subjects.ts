import { useLocation } from 'react-router-dom'
import type { Icon } from '@/components/ui'
import { type Prefs, usePrefs } from '@/lib/prefs'

type IconName = Parameters<typeof Icon>[0]['name']

export type Link = readonly [to: string, name: string, icon: IconName]

export interface Subject {
  id: Prefs['mode']
  name: string
  description: string
  home: string
  /** Thanh bên trên máy tính */
  menu: Link[]
  /** Thanh đáy trên điện thoại (4 mục, mục thứ 5 là "Thêm") */
  tabs: Link[]
  /** Các trang còn lại, hiện trong tấm "Thêm" trên điện thoại */
  more: Link[]
}

/**
 * Danh sách môn học. Thêm môn mới: thêm một mục ở đây, một giá trị cho `Prefs['mode']`
 * và các route trong `routes.tsx`.
 */
export const subjects: Subject[] = [
  {
    id: 'tech', name: 'Lập trình', description: 'Lộ trình 6 tháng, bài học, thi thử', home: '/',
    menu: [['/', 'Trang chủ', 'home'], ['/today', 'Học hôm nay', 'flame'], ['/journey', 'Hành trình Senior', 'trophy'], ['/cards', 'Thẻ ghi nhớ', 'cards'], ['/mistakes', 'Câu sai của tôi', 'target'], ['/interview', 'Phỏng vấn thử', 'chat'], ['/notes', 'Ghi chú', 'note'], ['/stats', 'Thống kê', 'chart'], ['/library', 'Bài học', 'book'], ['/leaderboard', 'Bảng xếp hạng', 'podium'], ['/people', 'Cộng đồng', 'users'], ['/chat', 'Tin nhắn', 'mail'], ['/settings', 'Cài đặt', 'gear']],
    tabs: [['/', 'Trang chủ', 'home'], ['/cards', 'Thẻ', 'cards'], ['/mistakes', 'Câu sai', 'target'], ['/notes', 'Ghi chú', 'note']],
    more: [['/today', 'Học hôm nay', 'flame'], ['/journey', 'Hành trình Senior', 'trophy'], ['/interview', 'Phỏng vấn thử', 'chat'], ['/stats', 'Thống kê', 'chart'], ['/library', 'Bài học', 'book'], ['/leaderboard', 'Bảng xếp hạng', 'podium'], ['/people', 'Cộng đồng', 'users'], ['/chat', 'Tin nhắn', 'mail'], ['/settings', 'Cài đặt', 'gear']],
  },
  {
    id: 'english', name: 'Tiếng Anh', description: 'Từ vựng, đề TOEIC và IELTS, ngữ pháp, nói với AI', home: '/en',
    menu: [['/en', 'Trang chủ', 'home'], ['/today', 'Học hôm nay', 'flame'], ['/en/vocab', 'Từ vựng', 'abc'], ['/en/toeic', 'Luyện thi', 'trophy'], ['/en/grammar', 'Bài học', 'book'], ['/en/read', 'Đọc to', 'mic'], ['/en/dictation', 'Nghe chép', 'ear'], ['/en/talk', 'Nói chuyện AI', 'chat'], ['/en/write', 'Luyện viết', 'pen'], ['/en/test', 'Kiểm tra nhanh', 'exam'], ['/en/mistakes', 'Câu từng sai', 'target'], ['/en/progress', 'Tiến bộ', 'chart'], ['/leaderboard', 'Bảng xếp hạng', 'podium'], ['/people', 'Cộng đồng', 'users'], ['/chat', 'Tin nhắn', 'mail'], ['/settings', 'Cài đặt', 'gear']],
    tabs: [['/en', 'Trang chủ', 'home'], ['/en/vocab', 'Từ vựng', 'abc'], ['/en/toeic', 'Luyện thi', 'trophy'], ['/en/talk', 'Nói AI', 'chat']],
    more: [['/today', 'Học hôm nay', 'flame'], ['/en/grammar', 'Bài học', 'book'], ['/en/read', 'Đọc to', 'mic'], ['/en/dictation', 'Nghe chép', 'ear'], ['/en/write', 'Luyện viết', 'pen'], ['/en/test', 'Kiểm tra nhanh', 'exam'], ['/en/mistakes', 'Câu từng sai', 'target'], ['/en/progress', 'Tiến bộ', 'chart'], ['/leaderboard', 'Bảng xếp hạng', 'podium'], ['/people', 'Cộng đồng', 'users'], ['/chat', 'Tin nhắn', 'mail'], ['/settings', 'Cài đặt', 'gear']],
  },
]

export const subjectOfPath = (pathname: string): Prefs['mode'] | undefined =>
  pathname.startsWith('/en') ? 'english' : /^\/(settings|today|people|chat|profile|leaderboard)/.test(pathname) ? undefined : 'tech'

/** Môn đang học: suy ra từ đường dẫn; trang dùng chung (cài đặt, học hôm nay, hồ sơ, xếp hạng) giữ môn đã chọn. */
export function useSubject(): Subject {
  const { pathname } = useLocation()
  const { mode, enTrack } = usePrefs()
  const id = subjectOfPath(pathname) ?? mode
  const subject = subjects.find(s => s.id === id) ?? subjects[0]
  if (enTrack !== 'ielts') return subject
  // Menu chỉ có một mục "Luyện thi", trỏ vào lộ trình đang theo
  const track = (links: Link[]) => links.map(([to, name, icon]) => [to === '/en/toeic' ? '/en/ielts' : to, name, icon] as const)
  return { ...subject, menu: track(subject.menu), tabs: track(subject.tabs), more: track(subject.more) }
}
