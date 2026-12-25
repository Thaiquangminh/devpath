import { Suspense, useEffect, useState } from 'react'
import { NavLink, useLocation, useNavigate } from 'react-router-dom'
import { BadgeWatcher, Toasts } from '../components/effects'
import { MiuCheer } from '../components/MiuCheer'
import { Icon, isTyping, Loading } from '../components/ui'
import { nextTheme, setPrefs, themeName, usePrefs } from '../lib/prefs'
import { useSoundPref } from '../lib/sound'
import { useSession } from './auth'
import { BottomNav } from './layout/BottomNav'
import { ModeMenu } from './layout/ModeMenu'
import { MoreSheet } from './layout/MoreSheet'
import { Sidebar } from './layout/Sidebar'
import { ToTop } from './layout/ToTop'
import { AppRoutes } from './routes'
import { SearchPalette, ShortcutHelp } from './search'
import { subjectOfPath, subjects } from './subjects'

const jumps: Record<string, string> = { h: '/', s: '/stats', n: '/notes', l: '/library', c: '/cards', m: '/mistakes', e: '/en' }

export default function App() {
  const { user } = useSession()
  const { pathname } = useLocation()
  const navigate = useNavigate()
  const prefs = usePrefs()
  useSoundPref()
  const [search, setSearch] = useState(false)
  const [help, setHelp] = useState(false)
  const [more, setMore] = useState(false)
  useEffect(() => { window.scrollTo(0, 0) }, [pathname])
  // Mở app ở trang chủ thì vào môn đã chọn lần trước; đi tới trang của môn nào thì nhớ môn đó
  useEffect(() => {
    const home = subjects.find(s => s.id === prefs.mode)?.home
    if (pathname === '/' && home && home !== '/') navigate(home, { replace: true })
  }, []) // eslint-disable-line
  useEffect(() => {
    const m = subjectOfPath(pathname)
    if (m && m !== prefs.mode) setPrefs({ mode: m })
  }, [pathname]) // eslint-disable-line

  // Phím tắt dùng ở mọi trang. Đang gõ chữ hoặc đang mở hộp thoại thì bỏ qua.
  useEffect(() => {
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
            <ModeMenu />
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
          <Suspense fallback={<Loading />}><AppRoutes path={pathname} /></Suspense>
        </div>
      </div>
      <BottomNav onMore={() => setMore(m => !m)} moreOpen={more} />
      <MoreSheet open={more} onClose={() => setMore(false)} onHelp={() => setHelp(true)} onSearch={() => setSearch(true)} themeButton={themeButton} />
      <ToTop />
      <Toasts />
      <MiuCheer />
      <BadgeWatcher userId={user.id} />
      <SearchPalette open={search} onClose={() => setSearch(false)} />
      <ShortcutHelp open={help} onClose={() => setHelp(false)} />
      <button className="help-btn" onClick={() => setHelp(true)} aria-label="Phím tắt" title="Phím tắt (?)">?</button>
    </div>
  )
}
