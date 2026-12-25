import { lazy } from 'react'
import { Route, Routes } from 'react-router-dom'
import Home from '../features/tech/pages/Home'
import { prefetch, urls } from '../lib/api'

// Phần Lập trình. Trang bài học và trang test tải riêng (kéo theo thư viện Markdown, tô màu SQL).
const loadDay = () => import('../features/tech/pages/DayPage')
const loadQuiz = () => import('../features/tech/pages/QuizPage')
const DayPage = lazy(loadDay)
const QuizPage = lazy(loadQuiz)
const Roadmap = lazy(() => import('../features/tech/pages/Roadmap'))
const Library = lazy(() => import('../features/tech/pages/Library'))
const Stats = lazy(() => import('../features/tech/pages/Stats'))
const Notes = lazy(() => import('../features/tech/pages/Notes'))
const Review = lazy(() => import('../features/tech/pages/Review'))
const Cards = lazy(() => import('../features/tech/pages/Cards'))
const Mistakes = lazy(() => import('../features/tech/pages/Mistakes'))
const Mock = lazy(() => import('../features/tech/pages/Mock'))
// Dùng chung
const Settings = lazy(() => import('../features/settings/Settings'))
// Phần Tiếng Anh
const EnHome = lazy(() => import('../features/english/pages/EnHome'))
const Vocab = lazy(() => import('../features/english/pages/Vocab'))
const ReadingList = lazy(() => import('../features/english/pages/Reading').then(m => ({ default: m.ReadingList })))
const Reading = lazy(() => import('../features/english/pages/Reading'))
const Talk = lazy(() => import('../features/english/pages/Talk'))
const GrammarList = lazy(() => import('../features/english/pages/Grammar').then(m => ({ default: m.GrammarList })))
const Grammar = lazy(() => import('../features/english/pages/Grammar'))
const DictationList = lazy(() => import('../features/english/pages/Dictation').then(m => ({ default: m.DictationList })))
const Dictation = lazy(() => import('../features/english/pages/Dictation'))
const EnTest = lazy(() => import('../features/english/pages/EnTest'))
const Progress = lazy(() => import('../features/english/pages/Progress'))
const ToeicHome = lazy(() => import('../features/english/toeic/ToeicHome'))
const ToeicExam = lazy(() => import('../features/english/toeic/ToeicExam'))
const ToeicAttempt = lazy(() => import('../features/english/toeic/ToeicReview'))

export function AppRoutes({ path }: { path: string }) {
  return (
    <Routes key={path}>
      <Route path="/" element={<Home />} />
      <Route path="/t/:topic" element={<Roadmap />} />
      <Route path="/t/:topic/day/:day" element={<DayPage />} />
      <Route path="/t/:topic/quiz/:quiz" element={<QuizPage />} />
      <Route path="/t/:topic/review" element={<Review />} />
      <Route path="/t/:topic/mock" element={<Mock />} />
      <Route path="/cards" element={<Cards />} />
      <Route path="/mistakes" element={<Mistakes />} />
      <Route path="/notes" element={<Notes />} />
      <Route path="/stats" element={<Stats />} />
      <Route path="/library" element={<Library />} />
      <Route path="/settings" element={<Settings />} />
      <Route path="/en" element={<EnHome />} />
      <Route path="/en/vocab" element={<Vocab />} />
      <Route path="/en/read" element={<ReadingList />} />
      <Route path="/en/read/:id" element={<Reading />} />
      <Route path="/en/talk" element={<Talk />} />
      <Route path="/en/grammar" element={<GrammarList />} />
      <Route path="/en/grammar/:id" element={<Grammar />} />
      <Route path="/en/dictation" element={<DictationList />} />
      <Route path="/en/dictation/:id" element={<Dictation />} />
      <Route path="/en/toeic" element={<ToeicHome />} />
      <Route path="/en/toeic/attempt/:attemptId" element={<ToeicAttempt />} />
      <Route path="/en/toeic/:id/:mode" element={<ToeicExam />} />
      <Route path="/en/test" element={<EnTest />} />
      <Route path="/en/progress" element={<Progress />} />
      <Route path="*" element={<Home />} />
    </Routes>
  )
}

/** Rê chuột (hoặc tab tới) link bài học thì tải trước dữ liệu và mã của trang đó. */
export function warmLinks() {
  const warm = (e: Event) => {
    const href = (e.target as Element).closest?.('a')?.getAttribute('href') ?? ''
    const m = /^\/t\/([^/]+)(?:\/(day|quiz)\/([^/]+))?$/.exec(href)
    if (!m) return
    if (!m[2]) prefetch(urls.topic(m[1]))
    else if (m[2] === 'day') { loadDay(); prefetch(urls.day(m[1], m[3])) }
    else loadQuiz()
  }
  document.addEventListener('pointerover', warm, { passive: true })
  document.addEventListener('focusin', warm)
  setTimeout(loadDay, 1500)   // rảnh thì tải sẵn mã trang bài học
}
