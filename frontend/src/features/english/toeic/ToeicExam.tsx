import { useEffect, useMemo, useRef, useState } from 'react'
import { Link, useNavigate, useParams } from 'react-router-dom'
import { ANSWER, clearDraft, type Draft, loadDraft, modeName, newToken, PARTS, PREVIEW, questionCount, readingPages, saveDraft, script } from './meta'
import { Navigator, PartTag, QuestionCard, Stimulus } from './parts'
import { toeicApi, type ToeicExam } from '@/api/english/toeic'
import { toast } from '@/components/effects'
import { Miu } from '@/components/miu'
import { Bar, Failed, Loading, Page } from '@/components/ui'
import { useKeys } from '@/hooks/useKeys'
import { useLoad } from '@/hooks/useLoad'
import { useTitle } from '@/hooks/useTitle'
import { setPrefs, usePrefs } from '@/lib/prefs'
import { canSpeak, castNames, speakLines, stopSpeaking, unlockSpeech } from '@/lib/voice'
import { clock } from '@/utils/clock'
import { ago } from '@/utils/date'

export default function ToeicExamPage() {
  const { id = '', mode = 'full' } = useParams()
  const { data, error } = useLoad(() => toeicApi.exam(id, mode), [id, mode])
  useTitle(data ? `${data.title}: ${modeName(data.mode)}` : 'Đề TOEIC')
  if (error) return <Failed error={error} back="/en/toeic" />
  if (!data) return <Loading />
  return <Runner key={`${id}:${mode}`} exam={data} />
}

type Stage = 'intro' | 'run' | 'pause'

/** Các bước của một nhóm câu nghe: đọc trước câu hỏi, đang phát, chờ chọn (thi thật), phát xong (luyện tập). */
type Phase = 'preview' | 'audio' | 'answer' | 'idle'

function Runner({ exam }: { exam: ToeicExam }) {
  const navigate = useNavigate()
  const { toeicRate } = usePrefs()
  const [draft] = useState<Draft | null>(() => loadDraft(exam.id, exam.mode))
  const [stage, setStage] = useState<Stage>('intro')
  const [token, setToken] = useState(() => draft?.token ?? newToken())
  const [answers, setAnswers] = useState<Record<number, number>>(draft?.answers ?? {})
  const [flags, setFlags] = useState<number[]>(draft?.flags ?? [])
  const [section, setSection] = useState(draft?.section ?? 0)
  const [group, setGroup] = useState(draft?.group ?? 0)
  const [page, setPage] = useState(draft?.page ?? 0)
  const [left, setLeft] = useState<number | null>(draft?.left ?? null)
  const [elapsed, setElapsed] = useState(draft?.elapsed ?? 0)
  const [phase, setPhase] = useState<Phase>('idle')
  const [count, setCount] = useState(0)
  const [replay, setReplay] = useState(0)
  const [confirming, setConfirming] = useState(false)
  const [navOpen, setNavOpen] = useState(false)
  const [busy, setBusy] = useState(false)
  const [error, setError] = useState('')
  const [target, setTarget] = useState<number>()
  const sent = useRef(false)

  const sec = exam.sections[section]
  const listening = sec?.kind === 'listening'
  const pages = useMemo(() => exam.sections.map(s => (s.kind === 'reading' ? readingPages(s.groups) : [])), [exam])
  const total = questionCount(exam)
  const done = Object.keys(answers).length
  const current = listening ? sec.groups[group] : undefined
  const pageGroups = listening ? [] : pages[section][page] ?? []

  // Đồng hồ: đếm thời gian làm bài; phần đọc thi thật đếm ngược tới mốc hết giờ
  useEffect(() => {
    if (stage !== 'run') return
    const t0 = Date.now() - elapsed * 1000
    const deadline = left === null ? null : Date.now() + left * 1000
    const tick = setInterval(() => {
      setElapsed(Math.round((Date.now() - t0) / 1000))
      if (deadline !== null) setLeft(Math.max(0, Math.ceil((deadline - Date.now()) / 1000)))
    }, 1000)
    return () => clearInterval(tick)
  }, [stage, section]) // eslint-disable-line react-hooks/exhaustive-deps

  // Có `stage`: mở lại bài đã hết giờ từ trước thì cũng nộp ngay
  useEffect(() => { if (stage === 'run' && !listening && left === 0) void submit(true) }, [left, stage]) // eslint-disable-line react-hooks/exhaustive-deps

  // Tự lưu bài làm dở (đóng tab, mất mạng vẫn làm tiếp được trên máy này)
  const bucket = Math.floor(elapsed / 5)
  useEffect(() => {
    if (stage === 'intro' || sent.current) return
    saveDraft(exam.id, exam.mode, { token, answers, flags, section, group, page, left, elapsed, at: Date.now(), pause: stage === 'pause' })
  }, [answers, flags, section, group, page, stage, bucket]) // eslint-disable-line react-hooks/exhaustive-deps

  useEffect(() => {
    if (stage === 'intro') return
    const warn = (e: BeforeUnloadEvent) => { if (!sent.current) e.preventDefault() }
    addEventListener('beforeunload', warn)
    return () => removeEventListener('beforeunload', warn)
  }, [stage])
  useEffect(() => () => stopSpeaking(), [])

  // Phần nghe: đọc trước câu hỏi, phát lời, chờ chọn rồi tự sang nhóm sau (thi thật) hoặc dừng chờ (luyện tập)
  const advanceRef = useRef(advance)
  advanceRef.current = advance
  useEffect(() => {
    if (stage !== 'run' || !listening || !current) return
    let alive = true
    const timers: number[] = []
    const wait = (s: number) => new Promise<void>(resolve => {
      setCount(s)
      if (s <= 0) return resolve()
      let n = s
      const t = window.setInterval(() => {
        if (!alive) { clearInterval(t); return }
        n--; setCount(n)
        if (n <= 0) { clearInterval(t); resolve() }
      }, 1000)
      timers.push(t)
    })
    void (async () => {
      setPhase('preview')
      await wait(replay ? 0 : PREVIEW[current.part] ?? 1)
      if (!alive) return
      setPhase('audio')
      await speakLines(script(current), 0.92 * toeicRate)
      if (!alive) return
      if (!exam.timed) { setPhase('idle'); return }
      setPhase('answer')
      await wait(ANSWER[current.part] ?? 5)
      if (alive) advanceRef.current()
    })()
    return () => { alive = false; timers.forEach(clearInterval); stopSpeaking() }
  }, [stage, section, group, replay]) // eslint-disable-line react-hooks/exhaustive-deps

  // Nhảy tới một câu ở trang khác: đổi trang xong mới cuộn tới câu đó
  useEffect(() => {
    if (target === undefined) return
    const el = document.getElementById(`q-${target}`)
    if (el) { el.scrollIntoView({ behavior: 'smooth', block: 'center' }); setTarget(undefined) }
  }, [target, page, group])

  function advance() {
    if (!listening) return
    if (group < sec.groups.length - 1) { setReplay(0); setGroup(group + 1); window.scrollTo(0, 0); return }
    stopSpeaking(); setPhase('idle')
    if (section < exam.sections.length - 1) { setStage('pause'); window.scrollTo(0, 0) }
    else if (exam.timed) void submit(true)
    else setConfirming(true)
  }

  function startReading() {
    const next = section + 1
    const s = exam.sections[next]
    setSection(next); setPage(0)
    setLeft(exam.timed && s.minutes ? s.minutes * 60 : null)
    setStage('run'); window.scrollTo(0, 0)
  }

  function begin(fresh: boolean) {
    stopSpeaking()
    unlockSpeech()
    if (fresh) {
      clearDraft(exam.id, exam.mode)
      setToken(newToken()); setAnswers({}); setFlags([]); setSection(0); setGroup(0); setPage(0); setElapsed(0)
      setLeft(exam.sections[0].kind === 'reading' && exam.timed && exam.sections[0].minutes ? exam.sections[0].minutes * 60 : null)
      setStage('run')
    } else {
      if (left === null && sec.kind === 'reading' && exam.timed && sec.minutes) setLeft(sec.minutes * 60)
      setStage(draft?.pause ? 'pause' : 'run')
    }
    window.scrollTo(0, 0)
  }

  async function submit(auto = false) {
    if (sent.current) return
    sent.current = true
    setBusy(true); setError(''); stopSpeaking()
    try {
      const r = await toeicApi.submit(exam.id, { mode: exam.mode, token, answers, seconds: elapsed })
      clearDraft(exam.id, exam.mode)
      if (auto) toast('Đã nộp bài', exam.timed && !listening ? 'Hết giờ, bài được nộp tự động.' : 'Hết phần nghe, bài được nộp tự động.', '⏰')
      navigate(`/en/toeic/attempt/${r.id}`, { replace: true, state: { result: r, exam } })
    } catch (e) {
      sent.current = false
      setBusy(false); setError((e as Error).message); setConfirming(true)
    }
  }

  const pick = (num: number, i: number) => { if (left !== 0) setAnswers(a => ({ ...a, [num]: i })) }
  const flag = (num: number) => setFlags(f => (f.includes(num) ? f.filter(x => x !== num) : [...f, num]))

  // Phím tắt: 1–4 hoặc A–D chọn đáp án câu nghe Part 1–2, Enter hoặc → sang câu sau, ← → đổi trang phần đọc
  useKeys(e => {
    if (stage !== 'run') return
    if (listening && current) {
      const k = e.key.toLowerCase()
      const i = '1234'.indexOf(k) >= 0 ? '1234'.indexOf(k) : 'abcd'.indexOf(k)
      const q = current.questions[0]
      if (current.part <= 2 && i >= 0 && i < q.options.length) { pick(q.num, i); e.preventDefault() }
      else if ((e.key === 'Enter' || e.key === 'ArrowRight') && (exam.timed ? phase === 'answer' : phase !== 'audio')) { advance(); e.preventDefault() }
    } else if (!listening) {
      if (e.key === 'ArrowRight' && page < pages[section].length - 1) { setPage(page + 1); window.scrollTo(0, 0) }
      if (e.key === 'ArrowLeft' && page > 0) { setPage(page - 1); window.scrollTo(0, 0) }
    }
  })

  if (stage === 'intro') return <Intro exam={exam} draft={draft} onBegin={begin} />

  const navGroups = exam.sections.map(s => ({ kind: s.kind, nums: s.groups.flatMap(g => g.questions.map(q => q.num)) }))
  const sectionOf = (n: number) => exam.sections.findIndex(s => s.groups.some(g => g.questions.some(q => q.num === n)))
  const canJump = (n: number) => {
    if (stage !== 'run') return false
    const si = sectionOf(n)
    if (si !== section) return false
    return !(listening && exam.timed)
  }
  const jump = (n: number) => {
    if (listening) { setReplay(0); setGroup(sec.groups.findIndex(g => g.questions.some(q => q.num === n))) }
    else setPage(pages[section].findIndex(p => p.some(g => g.questions.some(q => q.num === n))))
    setTarget(n); setNavOpen(false)
  }
  const here = listening ? current?.questions.map(q => q.num) ?? [] : pageGroups.flatMap(g => g.questions.map(q => q.num))
  const unanswered = total - done
  const countdown = !listening && left !== null

  return (
    <Page wide>
      <div className={`exam-bar toeic-bar ${countdown && left! < 300 ? 'urgent' : ''}`}>
        <span className="bar-title"><b>{stage === 'pause' ? 'Nghỉ giữa giờ' : listening ? 'Phần nghe' : 'Phần đọc'}</b><small className="muted">{exam.title}, {modeName(exam.mode)}</small></span>
        <span className="grow bar-progress"><small className="muted">Đã làm {done}/{total}</small><Bar value={total ? done / total : 0} /></span>
        <b className="clock" title={countdown ? 'Thời gian còn lại' : 'Thời gian đã làm'} aria-label={countdown ? `Còn ${clock(left!)}` : `Đã làm ${clock(elapsed)}`}>{clock(countdown ? left! : elapsed)}</b>
        <button className="btn ghost" onClick={() => setNavOpen(o => !o)} aria-expanded={navOpen}>Bảng câu</button>
        <button className="btn" disabled={busy} onClick={() => setConfirming(true)}>Nộp bài</button>
      </div>
      {navOpen && <Navigator groups={navGroups} answers={answers} flags={flags} current={here} canJump={canJump} onJump={jump} />}
      {confirming && (
        <section className="card confirm-submit" role="alertdialog" aria-label="Nộp bài">
          <Miu mood={unanswered ? 'think' : 'happy'} size={64} />
          <div className="grow">
            <b>{unanswered ? `Còn ${unanswered} câu chưa làm.` : 'Bạn đã làm hết các câu.'}</b>
            <p className="muted small">{flags.length ? `Có ${flags.length} câu đang đánh dấu để xem lại. ` : ''}Nộp rồi thì không sửa được nữa.</p>
            {error && <p className="callout bad" role="alert">{error}</p>}
          </div>
          <div className="actions">
            <button className="btn" disabled={busy} onClick={() => void submit()}>{busy ? 'Đang nộp…' : error ? 'Nộp lại' : 'Nộp bài'}</button>
            {!(countdown && left === 0) && <button className="btn ghost" disabled={busy} onClick={() => { setConfirming(false); setError('') }}>Làm tiếp</button>}
          </div>
        </section>
      )}

      {stage === 'pause' && (
        <section className="card toeic-break">
          <Miu mood="cheer" size={96} gear="headphones" />
          <div className="grow">
            <h2>Xong phần nghe</h2>
            <p>Bạn đã làm {exam.sections[section].groups.reduce((n, g) => n + g.questions.filter(q => answers[q.num] !== undefined).length, 0)}/{navGroups[section].nums.length} câu nghe. Phần đọc có {navGroups[section + 1]?.nums.length} câu{exam.sections[section + 1]?.minutes ? `, làm trong ${exam.sections[section + 1].minutes} phút; hết giờ bài tự nộp` : ''}.</p>
            <p className="muted small">Đồng hồ phần đọc chỉ chạy khi bạn bấm bắt đầu.</p>
            <div className="actions"><button className="btn" onClick={startReading}>Bắt đầu phần đọc</button></div>
          </div>
        </section>
      )}

      {stage === 'run' && listening && current && (
        <section className="toeic-listen" key={current.id}>
          <div className="listen-status">
            <Miu mood={phase === 'audio' ? 'talk' : phase === 'answer' ? 'think' : 'idle'} size={56} gear="headphones" />
            <div className="grow">
              <PartTag g={current} />
              <p className="status-line" aria-live="polite">
                {phase === 'preview' && (current.part >= 3 ? `Đọc trước câu hỏi… ${count}` : 'Chuẩn bị nghe…')}
                {phase === 'audio' && <><i className="eq" aria-hidden><b /><b /><b /><b /></i> Đang phát{current.part <= 2 ? ': nghe kỹ, các lựa chọn không in ra' : ''}</>}
                {phase === 'answer' && `Chọn đáp án… còn ${count} giây`}
                {phase === 'idle' && 'Đã phát xong. Chọn đáp án rồi sang câu sau, hoặc nghe lại.'}
              </p>
              {!canSpeak && <p className="callout bad small">Trình duyệt này không đọc to được. Hãy mở bằng Chrome, Edge hoặc Safari để có phần nghe.</p>}
            </div>
            <small className="muted">Nhóm {group + 1}/{sec.groups.length}</small>
          </div>
          {group === 0 || current.part !== sec.groups[group - 1]?.part ? <p className="part-hint muted small">{PARTS[current.part].hint}</p> : null}
          <Stimulus g={current} />
          {current.questions.map(q => (
            <QuestionCard key={q.num} q={q} part={current.part} value={answers[q.num]} onPick={i => pick(q.num, i)} flagged={flags.includes(q.num)} onFlag={() => flag(q.num)} />
          ))}
          <div className="actions toeic-actions">
            {!exam.timed && <button className="btn ghost" onClick={() => setReplay(r => r + 1)}>{phase === 'audio' ? 'Phát lại từ đầu' : 'Nghe lại'}</button>}
            {!exam.timed && group > 0 && <button className="btn ghost" onClick={() => { setReplay(0); setGroup(group - 1) }}>Câu trước</button>}
            <span className="grow" />
            <button className="btn" onClick={advance} disabled={exam.timed && phase !== 'answer'}>
              {group < sec.groups.length - 1 ? 'Câu tiếp' : section < exam.sections.length - 1 ? 'Sang phần đọc' : 'Xong phần nghe'}
            </button>
          </div>
          {exam.timed && <p className="muted small center">Thi như thật: mỗi nhóm chỉ phát một lần. Chọn xong có thể bấm Câu tiếp hoặc Enter để đi nhanh hơn.</p>}
        </section>
      )}

      {stage === 'run' && !listening && (
        <section className="toeic-read">
          {pageGroups.map(g => (
            <div key={g.id} className={`read-group ${g.texts ? 'split' : ''}`}>
              {g.texts && <div className="read-texts"><PartTag g={g} /><Stimulus g={g} active={target} onBlank={n => setTarget(n)} /></div>}
              <div className="read-questions">
                {!g.texts && g === pageGroups[0] && <><PartTag g={{ ...g, questions: pageGroups.flatMap(x => x.questions) }} /><p className="part-hint muted small">{PARTS[g.part].hint}</p></>}
                {g.questions.map(q => (
                  <QuestionCard key={q.num} q={q} part={g.part} value={answers[q.num]} onPick={i => pick(q.num, i)} flagged={flags.includes(q.num)} onFlag={() => flag(q.num)} />
                ))}
              </div>
            </div>
          ))}
          <div className="actions toeic-actions">
            <button className="btn ghost" disabled={page === 0} onClick={() => { setPage(page - 1); window.scrollTo(0, 0) }}>Trang trước</button>
            <small className="grow center muted">Trang {page + 1}/{pages[section].length}</small>
            {page < pages[section].length - 1
              ? <button className="btn" onClick={() => { setPage(page + 1); window.scrollTo(0, 0) }}>Trang sau</button>
              : <button className="btn" onClick={() => setConfirming(true)}>Nộp bài</button>}
          </div>
        </section>
      )}
    </Page>
  )
}

/** Màn trước khi làm: cấu trúc đề, luật làm bài, thử giọng đọc, làm tiếp bài dở. */
function Intro({ exam, draft, onBegin }: { exam: ToeicExam; draft: Draft | null; onBegin: (fresh: boolean) => void }) {
  const { toeicRate } = usePrefs()
  const [voices, setVoices] = useState<Record<string, string>>()
  const hasListening = exam.sections.some(s => s.kind === 'listening')
  const count = (k: string) => exam.sections.filter(s => s.kind === k).reduce((n, s) => n + s.groups.reduce((m, g) => m + g.questions.length, 0), 0)
  const part = exam.mode.startsWith('part') ? +exam.mode.slice(4) : 0
  function tryVoices() {
    unlockSpeech()
    setVoices(castNames())
    void speakLines([
      { s: 'M', t: 'Hello. This is the first voice you will hear in the listening section.' },
      { s: 'W', t: 'And this is the second voice. Can you hear us clearly?' },
    ], 0.92 * toeicRate)
  }
  return (
    <Page>
      <p className="back"><Link to="/en/toeic">Đề TOEIC</Link></p>
      <div className="hello">
        <Miu mood="wave" size={96} gear={hasListening ? 'headphones' : undefined} className="miu-enter" />
        <div className="bubble-say">
          <h1>{exam.title}: {modeName(exam.mode)}</h1>
          <p>{part ? PARTS[part].hint : 'Làm như thi thật, chấm điểm ngay khi nộp.'}</p>
        </div>
      </div>
      <section className="card toeic-rules">
        <ul className="plain">
          {count('listening') > 0 && <li><b>Phần nghe: {count('listening')} câu{exam.timed ? ', khoảng 45 phút' : ''}.</b> {exam.timed
            ? 'Phát liền một mạch, mỗi nhóm chỉ nghe một lần như đề thật. Sau mỗi nhóm có vài giây để chọn rồi tự sang nhóm sau.'
            : 'Nghe lại bao nhiêu lần cũng được, tự bấm sang câu sau.'}</li>}
          {count('reading') > 0 && <li><b>Phần đọc: {count('reading')} câu{exam.timed ? ', 75 phút' : ''}.</b> {exam.timed
            ? 'Đồng hồ đếm ngược, hết giờ bài tự nộp. Làm câu nào trước cũng được, dùng Bảng câu để nhảy nhanh.'
            : 'Không giới hạn thời gian, đồng hồ chỉ ghi lại bạn làm bao lâu.'}</li>}
          <li>Bài làm tự lưu trên máy này. Lỡ đóng trang thì mở lại là làm tiếp được.</li>
          {exam.mode === 'full' || exam.mode === 'listening' || exam.mode === 'reading'
            ? <li>Điểm quy ra thang 990 (mỗi phần 5–495) theo bảng ước tính, không phải điểm chính thức của ETS.</li>
            : <li>Luyện từng Part chấm theo số câu đúng.</li>}
        </ul>
      </section>
      {hasListening && (
        <section className="card toeic-voice">
          <div className="grow">
            <b>Giọng đọc phần nghe</b>
            <p className="muted small">Dùng giọng đọc có sẵn của trình duyệt, mỗi người nói một giọng. Chrome hoặc Edge trên máy tính có giọng tự nhiên nhất. Nên đeo tai nghe.</p>
            {voices && <p className="small">Giọng nam: {voices.M}. Giọng nữ: {voices.W}.</p>}
            {!canSpeak && <p className="callout bad small">Trình duyệt này không đọc to được, phần nghe sẽ không có tiếng.</p>}
          </div>
          <label className="inline small">Tốc độ
            <select value={toeicRate} onChange={e => setPrefs({ toeicRate: +e.target.value })}>
              <option value={0.85}>Chậm</option><option value={1}>Như đề thật</option><option value={1.1}>Nhanh</option>
            </select>
          </label>
          <button className="btn ghost" onClick={tryVoices} disabled={!canSpeak}>Thử giọng</button>
        </section>
      )}
      {draft ? (
        <section className="review-banner">
          <span className="review-icon" aria-hidden>📝</span>
          <span className="grow"><b>Bạn đang làm dở bài này</b><small>Đã làm {Object.keys(draft.answers).length} câu, lưu {ago(new Date(draft.at).toISOString())}.</small></span>
          <button className="btn" onClick={() => onBegin(false)}>Làm tiếp</button>
          <button className="btn ghost" onClick={() => onBegin(true)}>Làm lại từ đầu</button>
        </section>
      ) : (
        <div className="actions"><button className="btn" onClick={() => onBegin(true)}>Bắt đầu làm bài</button><Link className="btn ghost" to="/en/toeic">Chọn đề khác</Link></div>
      )}
    </Page>
  )
}
