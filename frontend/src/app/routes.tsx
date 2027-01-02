import { lazy } from 'react'
import { Route, Routes } from 'react-router-dom'
import { urls } from '@/api/urls'
import Home from '@/features/tech/home/Home'
import { prefetch } from '@/lib/http'

// Phần Lập trình. Trang bài học và trang test tải riêng (kéo theo thư viện Markdown, tô màu SQL).
const loadDay = () => import('@/features/tech/lessons/DayPage')
const loadQuiz = () => import('@/features/tech/quizzes/QuizPage')
const DayPage = lazy(loadDay)
const QuizPage = lazy(loadQuiz)
const Roadmap = lazy(() => import('@/features/tech/lessons/Roadmap'))
const Library = lazy(() => import('@/features/tech/library/Library'))
const Stats = lazy(() => import('@/features/tech/stats/Stats'))
const Notes = lazy(() => import('@/features/tech/notes/Notes'))
const Review = lazy(() => import('@/features/tech/quizzes/Review'))
const Cards = lazy(() => import('@/features/tech/flashcards/Cards'))
const Mistakes = lazy(() => import('@/features/tech/quizzes/Mistakes'))
const Interview = lazy(() => import('@/features/tech/interview/Interview'))
const Mock = lazy(() => import('@/features/tech/quizzes/Mock'))
const Journey = lazy(() => import('@/features/tech/journey/Journey'))

// Dùng chung
const Today = lazy(() => import('@/features/shared/daily-review/Today'))
const Profile = lazy(() => import('@/features/shared/profile/Profile'))
const Leaderboard = lazy(() => import('@/features/shared/leaderboard/Leaderboard'))
const People = lazy(() => import('@/features/shared/social/People'))
const Chat = lazy(() => import('@/features/shared/social/Chat'))
const Settings = lazy(() => import('@/features/shared/settings/Settings'))

// Phần Tiếng Anh
const EnHome = lazy(() => import('@/features/english/home/EnHome'))
const Vocab = lazy(() => import('@/features/english/vocabulary/Vocab'))
const ReadingList = lazy(() => import('@/features/english/reading/Reading').then(m => ({ default: m.ReadingList })))
const Reading = lazy(() => import('@/features/english/reading/Reading'))
const Talk = lazy(() => import('@/features/english/speaking/Talk'))
const GrammarList = lazy(() => import('@/features/english/grammar/Grammar').then(m => ({ default: m.GrammarList })))
const Grammar = lazy(() => import('@/features/english/grammar/Grammar'))
const DictationList = lazy(() => import('@/features/english/dictation/Dictation').then(m => ({ default: m.DictationList })))
const Dictation = lazy(() => import('@/features/english/dictation/Dictation'))
const EnTest = lazy(() => import('@/features/english/quick-test/EnTest'))
const WritingList = lazy(() => import('@/features/english/writing/Writing').then(m => ({ default: m.WritingList })))
const Writing = lazy(() => import('@/features/english/writing/Writing'))
const EnMistakes = lazy(() => import('@/features/shared/daily-review/EnglishMistakes'))
const Progress = lazy(() => import('@/features/english/progress/Progress'))
const IeltsHome = lazy(() => import('@/features/english/ielts/IeltsHome'))
const IeltsExam = lazy(() => import('@/features/english/ielts/IeltsExam'))
const IeltsReview = lazy(() => import('@/features/english/ielts/IeltsReview'))
const IeltsWriting = lazy(() => import('@/features/english/ielts/IeltsWriting'))
const IeltsSpeaking = lazy(() => import('@/features/english/ielts/IeltsSpeaking'))
const ToeicHome = lazy(() => import('@/features/english/toeic/ToeicHome'))
const ToeicExam = lazy(() => import('@/features/english/toeic/ToeicExam'))
const ToeicAttempt = lazy(() => import('@/features/english/toeic/ToeicReview'))

export function AppRoutes({ path }: { path: string }) {
  return (
    <Routes key={path}>
      <Route path="/" element={<Home />} />
      <Route path="/t/:topic" element={<Roadmap />} />
      <Route path="/t/:topic/day/:day" element={<DayPage />} />
      <Route path="/t/:topic/quiz/:quiz" element={<QuizPage />} />
      <Route path="/t/:topic/review" element={<Review />} />
      <Route path="/t/:topic/mock" element={<Mock />} />
      <Route path="/journey" element={<Journey />} />
      <Route path="/cards" element={<Cards />} />
      <Route path="/mistakes" element={<Mistakes />} />
      <Route path="/interview" element={<Interview />} />
      <Route path="/notes" element={<Notes />} />
      <Route path="/stats" element={<Stats />} />
      <Route path="/library" element={<Library />} />
      <Route path="/today" element={<Today />} />
      <Route path="/profile" element={<Profile />} />
      <Route path="/leaderboard" element={<Leaderboard />} />
      <Route path="/people" element={<People />} />
      <Route path="/chat" element={<Chat />} />
      <Route path="/chat/:peer" element={<Chat />} />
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
      <Route path="/en/ielts" element={<IeltsHome />} />
      <Route path="/en/ielts/attempt/:attemptId" element={<IeltsReview />} />
      <Route path="/en/ielts/:id/writing" element={<IeltsWriting />} />
      <Route path="/en/ielts/:id/speaking" element={<IeltsSpeaking />} />
      <Route path="/en/ielts/:id/:mode" element={<IeltsExam />} />
      <Route path="/en/toeic" element={<ToeicHome />} />
      <Route path="/en/toeic/attempt/:attemptId" element={<ToeicAttempt />} />
      <Route path="/en/toeic/:id/:mode" element={<ToeicExam />} />
      <Route path="/en/test" element={<EnTest />} />
      <Route path="/en/write" element={<WritingList />} />
      <Route path="/en/write/:id" element={<Writing />} />
      <Route path="/en/mistakes" element={<EnMistakes />} />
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
