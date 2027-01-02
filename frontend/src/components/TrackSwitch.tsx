import { useNavigate } from 'react-router-dom'
import { setPrefs, usePrefs } from '@/lib/prefs'

/** Đổi lộ trình ôn thi TOEIC ↔ IELTS. `go` = chuyển luôn sang trang đề của lộ trình vừa chọn. */
export function TrackSwitch({ go }: { go?: boolean }) {
  const { enTrack } = usePrefs()
  const navigate = useNavigate()
  return (
    <div className="seg mini" role="group" aria-label="Chọn lộ trình ôn thi">
      {(['toeic', 'ielts'] as const).map(t => (
        <button key={t} aria-pressed={enTrack === t} onClick={() => { setPrefs({ enTrack: t }); if (go) navigate(`/en/${t}`) }}>{t.toUpperCase()}</button>
      ))}
    </div>
  )
}
