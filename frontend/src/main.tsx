import React from 'react'
import ReactDOM from 'react-dom/client'
import { BrowserRouter, Link, NavLink, Route, Routes, useLocation } from 'react-router-dom'
import '@fontsource-variable/inter'
import { prefetch, urls } from './api'
import './styles.css'
import Home from './pages/Home'
import Roadmap from './pages/Roadmap'
import { Loading } from './ui'

// Tải riêng trang bài học và trang test (kéo theo thư viện Markdown, tô màu SQL)
const loadDay = () => import('./pages/DayPage')
const loadQuiz = () => import('./pages/QuizPage')
const DayPage = React.lazy(loadDay)
const QuizPage = React.lazy(loadQuiz)
const Library = React.lazy(() => import('./pages/Library'))

// Rê chuột (hoặc tab tới) link bài học thì tải trước dữ liệu của trang đó
function warm(e: Event) {
  const href = (e.target as Element).closest?.('a')?.getAttribute('href') ?? ''
  const m = /^\/t\/([^/]+)(?:\/(day|quiz)\/([^/]+))?$/.exec(href)
  if (!m) return
  if (!m[2]) prefetch(urls.topic(m[1]))
  else if (m[2] === 'day') { loadDay(); prefetch(urls.day(m[1], m[3])) }
  else loadQuiz()
}
document.addEventListener('pointerover', warm, { passive: true })
document.addEventListener('focusin', warm)
// Rảnh thì tải sẵn mã của trang bài học
setTimeout(loadDay, 1500)

function App() {
  const { pathname } = useLocation()
  React.useEffect(() => { window.scrollTo(0, 0) }, [pathname])
  return (
    <>
      <header className="bar">
        <div className="bar-in">
          <Link to="/" className="brand">DevPath</Link>
          <nav>
            <NavLink to="/" end>Chủ đề</NavLink>
            <NavLink to="/library">Bài học</NavLink>
          </nav>
        </div>
      </header>
      <React.Suspense fallback={<Loading />}>
        <Routes key={pathname}>
          <Route path="/" element={<Home />} />
          <Route path="/library" element={<Library />} />
          <Route path="/t/:topic" element={<Roadmap />} />
          <Route path="/t/:topic/day/:day" element={<DayPage />} />
          <Route path="/t/:topic/quiz/:quiz" element={<QuizPage />} />
          <Route path="*" element={<Home />} />
        </Routes>
      </React.Suspense>
    </>
  )
}
ReactDOM.createRoot(document.getElementById('root')!).render(<BrowserRouter><App /></BrowserRouter>)
