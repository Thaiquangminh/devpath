import React from 'react'
import ReactDOM from 'react-dom/client'
import { BrowserRouter, Link, Route, Routes, useLocation } from 'react-router-dom'
import { MotionConfig } from 'framer-motion'
import '@fontsource-variable/inter'
import '@fontsource-variable/source-serif-4'
import './styles.css'
import Home from './pages/Home'
import Roadmap from './pages/Roadmap'
import { Loading } from './ui'

// Tải riêng trang bài học và trang test (kéo theo thư viện Markdown, tô màu SQL)
const DayPage = React.lazy(() => import('./pages/DayPage'))
const QuizPage = React.lazy(() => import('./pages/QuizPage'))

function App() {
  const { pathname } = useLocation()
  React.useEffect(() => { window.scrollTo(0, 0) }, [pathname])
  return (
    <MotionConfig reducedMotion="user">
      <header className="bar"><Link to="/" className="brand"><span className="mark">›_</span> DevPath</Link><span className="tag">học từng ngày, không nhảy cóc</span></header>
      <React.Suspense fallback={<Loading />}>
        <Routes key={pathname}>
          <Route path="/" element={<Home />} />
          <Route path="/t/:topic" element={<Roadmap />} />
          <Route path="/t/:topic/day/:day" element={<DayPage />} />
          <Route path="/t/:topic/quiz/:quiz" element={<QuizPage />} />
          <Route path="*" element={<Home />} />
        </Routes>
      </React.Suspense>
    </MotionConfig>
  )
}
ReactDOM.createRoot(document.getElementById('root')!).render(<BrowserRouter><App /></BrowserRouter>)
