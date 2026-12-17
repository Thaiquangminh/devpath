import React from 'react'
import ReactDOM from 'react-dom/client'
import { BrowserRouter, Link, NavLink, Route, Routes, useLocation, useNavigate } from 'react-router-dom'
import '@fontsource-variable/inter'
import { api, prefetch, urls } from './api'
import { AuthGate, useSession } from './auth'
import { BadgeWatcher, Toasts } from './effects'
import './styles.css'
import Home from './pages/Home'
import Roadmap from './pages/Roadmap'
import { nextTheme, setPrefs, themeName, usePrefs } from './prefs'
import { SearchPalette, ShortcutHelp } from './search'
import { FocusTimer } from './timer'
import { Icon, isTyping, Loading, useLoad } from './ui'

// Tải riêng trang bài học và trang test (kéo theo thư viện Markdown, tô màu SQL)
const loadDay = () => import('./pages/DayPage')
const loadQuiz = () => import('./pages/QuizPage')
const DayPage = React.lazy(loadDay)
const QuizPage = React.lazy(loadQuiz)
const Library = React.lazy(() => import('./pages/Library'))
const Stats = React.lazy(() => import('./pages/Stats'))
const Notes = React.lazy(() => import('./pages/Notes'))
const Review = React.lazy(() => import('./pages/Review'))
const Settings = React.lazy(() => import('./pages/Settings'))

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

const jumps: Record<string, string> = { h: '/', s: '/stats', n: '/notes', l: '/library' }

function App() {
  const { user } = useSession()
  const { pathname } = useLocation()
  const navigate = useNavigate()
  const prefs = usePrefs()
  const [search, setSearch] = React.useState(false)
  const [help, setHelp] = React.useState(false)
  React.useEffect(() => { window.scrollTo(0, 0) }, [pathname])

  // Phím tắt dùng ở mọi trang. Đang gõ chữ hoặc đang mở hộp thoại thì bỏ qua.
  React.useEffect(() => {
    let prefix = 0
    const onKey = (e: KeyboardEvent) => {
      if ((e.ctrlKey || e.metaKey) && e.key.toLowerCase() === 'k') { e.preventDefault(); setSearch(s => !s); return }
      if (e.ctrlKey || e.metaKey || e.altKey || isTyping(e) || document.querySelector('dialog[open]')) return
      if (Date.now() - prefix < 1200 && jumps[e.key]) { prefix = 0; navigate(jumps[e.key]); return }
      prefix = e.key === 'g' ? Date.now() : 0
      if (e.key === '/') { e.preventDefault(); setSearch(true) }
      else if (e.key === '?') setHelp(true)
      else if (e.key === 'd') setPrefs({ theme: nextTheme(prefs.theme) })
    }
    addEventListener('keydown', onKey)
    return () => removeEventListener('keydown', onKey)
  }, [navigate, prefs.theme])

  const themeButton = (
    <button className="icon-btn" onClick={() => setPrefs({ theme: nextTheme(prefs.theme) })}
      title={`Giao diện: ${themeName[prefs.theme]} (phím d)`} aria-label={`Giao diện: ${themeName[prefs.theme]}. Bấm để đổi`}>
      <Icon name={prefs.theme === 'system' ? 'auto' : prefs.theme === 'dark' ? 'moon' : 'sun'} />
    </button>
  )
  return (
    <div className="shell">
      <a className="skip" href="#main">Bỏ qua thanh điều hướng</a>
      <Sidebar onSearch={() => setSearch(true)} onHelp={() => setHelp(true)} themeButton={themeButton} />
      <div className="main-col">
      <header className="bar">
        <div className="bar-in">
          <Link to="/" className="brand">DevPath</Link>
          <nav>
            <NavLink to="/" end>Trang chủ</NavLink>
            <NavLink to="/stats">Thống kê</NavLink>
            <NavLink to="/notes">Ghi chú</NavLink>
            <NavLink to="/library">Bài học</NavLink>
          </nav>
          <div className="tools">
            <button className="search-btn" onClick={() => setSearch(true)} aria-label="Tìm kiếm (Ctrl K)">
              <Icon name="search" /><span>Tìm bài…</span><kbd>Ctrl K</kbd>
            </button>
            {themeButton}
            <NavLink to="/settings" className="icon-btn" title="Cài đặt" aria-label="Cài đặt"><Icon name="gear" /></NavLink>
          </div>
        </div>
      </header>
      <div id="main">
        <React.Suspense fallback={<Loading />}>
          <Routes key={pathname}>
            <Route path="/" element={<Home />} />
            <Route path="/library" element={<Library />} />
            <Route path="/stats" element={<Stats />} />
            <Route path="/notes" element={<Notes />} />
            <Route path="/settings" element={<Settings />} />
            <Route path="/t/:topic" element={<Roadmap />} />
            <Route path="/t/:topic/review" element={<Review />} />
            <Route path="/t/:topic/day/:day" element={<DayPage />} />
            <Route path="/t/:topic/quiz/:quiz" element={<QuizPage />} />
            <Route path="*" element={<Home />} />
          </Routes>
        </React.Suspense>
      </div>
      </div>
      <ToTop />
      <Toasts />
      <BadgeWatcher userId={user.id} />
      <SearchPalette open={search} onClose={() => setSearch(false)} />
      <ShortcutHelp open={help} onClose={() => setHelp(false)} />
      <button className="help-btn" onClick={() => setHelp(true)} aria-label="Phím tắt" title="Phím tắt (?)">?</button>
    </div>
  )
}

const menu = [
  ['/', 'Trang chủ', 'home'], ['/stats', 'Thống kê', 'chart'], ['/notes', 'Ghi chú', 'note'],
  ['/library', 'Bài học', 'book'], ['/settings', 'Cài đặt', 'gear'],
] as const

/** Thanh bên trái trên màn hình rộng: menu, các chủ đề đang học, đồng hồ tập trung, tài khoản. */
function Sidebar({ onSearch, onHelp, themeButton }: { onSearch: () => void; onHelp: () => void; themeButton: React.ReactNode }) {
  const { user, logout } = useSession()
  const { data: topics, reload } = useLoad(api.topics, [], urls.topics)
  // Tick xong bài hay nộp test ở trang khác thì tải lại tiến độ
  React.useEffect(() => {
    addEventListener('devpath:changed', reload)
    return () => removeEventListener('devpath:changed', reload)
  }, [reload])
  const last = React.useRef(topics)   // giữ danh sách cũ trong lúc tải lại để khỏi nháy
  if (topics) last.current = topics
  const ready = last.current?.filter(t => t.status === 'ready') ?? []
  const initials = user.displayName.split(' ').map(w => w[0]).slice(-2).join('').toUpperCase()

  return (
    <aside className="sidebar" aria-label="Thanh bên">
      <div className="side-top">
        <Link to="/" className="brand">DevPath</Link>
        {themeButton}
      </div>
      <button className="search-btn wide" onClick={onSearch}><Icon name="search" /><span>Tìm bài…</span><kbd>Ctrl K</kbd></button>

      <nav className="side-nav" aria-label="Menu chính">
        {menu.map(([to, name, icon]) => <NavLink key={to} to={to} end={to === '/'}><Icon name={icon} />{name}</NavLink>)}
      </nav>

      {ready.length > 0 && (
        <div className="side-section">
          <small className="side-label">Chủ đề</small>
          {ready.map(t => {
            const pct = t.total ? Math.round(t.done * 100 / t.total) : 0
            return (
              <NavLink key={t.id} to={`/t/${t.id}`} className="side-topic" title={t.title}>
                <span className="mini-ring" style={{ '--p': pct } as React.CSSProperties} aria-hidden />
                <span className="grow">{t.title}</span>
                <small>{pct}%</small>
              </NavLink>
            )
          })}
        </div>
      )}

      <FocusTimer />

      <div className="side-user">
        <span className="avatar round" aria-hidden>{initials}</span>
        <span className="grow"><b>{user.displayName}</b><small>@{user.username}{user.isAdmin && ' · Quản trị'}</small></span>
        <button className="icon-btn" onClick={onHelp} title="Phím tắt (?)" aria-label="Phím tắt">?</button>
        <button className="icon-btn" onClick={logout} title="Đăng xuất" aria-label="Đăng xuất"><Icon name="logout" /></button>
      </div>
    </aside>
  )
}

/** Nút lên đầu trang, hiện khi đã cuộn xuống xa. */
function ToTop() {
  const [show, setShow] = React.useState(false)
  React.useEffect(() => {
    const onScroll = () => setShow(scrollY > 900)
    addEventListener('scroll', onScroll, { passive: true })
    return () => removeEventListener('scroll', onScroll)
  }, [])
  return <button className={`to-top ${show ? 'on' : ''}`} tabIndex={show ? 0 : -1} aria-hidden={!show} onClick={() => scrollTo({ top: 0, behavior: 'smooth' })} aria-label="Lên đầu trang">↑</button>
}

if ('serviceWorker' in navigator && location.protocol !== 'file:') addEventListener('load', () => navigator.serviceWorker.register('/sw.js').catch(() => {}))

ReactDOM.createRoot(document.getElementById('root')!).render(<BrowserRouter><AuthGate><App /></AuthGate></BrowserRouter>)
