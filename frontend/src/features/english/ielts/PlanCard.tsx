import { useState } from 'react'
import { Link } from 'react-router-dom'
import { bandText } from './meta'
import { daysLeft, planFor, type PlanDone, type PlanTest } from './plan'
import { toast } from '@/components/effects'
import { localDate } from '@/lib/http'
import { setPrefs, usePrefs } from '@/lib/prefs'
import { saveFile } from '@/utils/file'
import { reminderIcs } from '@/utils/reminder'

const GOALS = [0, 5, 5.5, 6, 6.5, 7, 7.5, 8]

/** Kế hoạch theo ngày thi: việc hôm nay, và lịch nhắc "sau việc gì, lúc mấy giờ". */
export function PlanCard({ tests, history }: { tests: PlanTest[]; history: PlanDone[] }) {
  const { ieltsGoal, ieltsExam, studyTime, studyCue } = usePrefs()
  const [minutes, setMinutes] = useState(20)
  const today = new Date()
  const left = daysLeft(ieltsExam, today)
  const tasks = planFor(today, ieltsExam, tests, history)
  const remind = () => {
    saveFile('miu-hoc-ielts.ics', reminderIcs(studyCue ? `Học IELTS: ${studyCue}` : 'Học IELTS với Miu', studyTime, minutes, ieltsExam), 'text/calendar')
    toast('Đã tải lịch nhắc', 'Mở file để thêm vào lịch của máy.', '⏰')
  }
  return (
    <section className="card ielts-plan" aria-label="Kế hoạch ôn">
      <h3>Kế hoạch của bạn</h3>
      <div className="ielts-plan-set">
        <label>Ngày thi<input type="date" className="input" value={ieltsExam} min={localDate(today)} onChange={e => setPrefs({ ieltsExam: e.target.value })} /></label>
        <label>Band mục tiêu
          <select value={ieltsGoal} onChange={e => setPrefs({ ieltsGoal: +e.target.value })}>
            {GOALS.map(g => <option key={g} value={g}>{g ? bandText(g) : 'Chưa đặt'}</option>)}
          </select>
        </label>
      </div>
      {left === null ? <p className="muted">Đặt ngày thi để Miu chia việc mỗi ngày, rải đều bốn kỹ năng.</p> : (
        <>
          <p><b>{left ? `Còn ${left} ngày.` : 'Hôm nay là ngày thi.'}</b> Việc hôm nay:</p>
          <ul className="plain ielts-tasks">
            {tasks.map(t => (
              <li key={t.title}><Link to={t.to} className="row">
                <span aria-hidden>{t.done ? '✅' : '⬜'}</span>
                <span className="grow"><b>{t.title}</b><small className="muted">{t.note}{t.done ? ', đã làm' : ''}</small></span>
              </Link></li>
            ))}
          </ul>
        </>
      )}
      <details className="better-answer">
        <summary>Nhắc tôi học mỗi ngày</summary>
        <p className="muted small">Gắn việc học vào một thói quen có sẵn thì dễ giữ hơn: “ăn tối xong thì làm một phần Listening”.</p>
        <div className="ielts-plan-set">
          <label>Sau khi<input className="input" value={studyCue} maxLength={60} placeholder="ăn tối xong" onChange={e => setPrefs({ studyCue: e.target.value })} /></label>
          <label>Lúc<input type="time" className="input" value={studyTime} onChange={e => setPrefs({ studyTime: e.target.value || '20:00' })} /></label>
          <label>Trong
            <select value={minutes} onChange={e => setMinutes(+e.target.value)}>{[10, 20, 30, 45, 60].map(m => <option key={m} value={m}>{m} phút</option>)}</select>
          </label>
        </div>
        <button className="btn ghost" onClick={remind}>Thêm vào lịch</button>
      </details>
    </section>
  )
}
