import { useEffect, useRef, useState } from 'react'
import { aiApi } from '@/api/ai'
import { interviewApi, type InterviewBody, type InterviewFix, type InterviewOptions, type InterviewReport } from '@/api/interview'
import { Miu } from '@/components/miu'
import { Empty, Failed, Icon, Loading, Page } from '@/components/ui'
import { useLoad } from '@/hooks/useLoad'
import { useTitle } from '@/hooks/useTitle'
import { readOwn, removeOwn, writeOwn } from '@/lib/own'
import { canSpeak, speak, stopSpeaking, unlockSpeech, useListener } from '@/lib/voice'

interface Msg { role: 'ai' | 'user'; text: string; fixes?: InterviewFix[] }

interface Settings { track: string; level: string; language: 'vi' | 'en' }

/** Buổi đang làm dở, chỉ lưu trong trình duyệt: server không giữ nội dung phỏng vấn. */
interface Draft extends Settings { msgs: Msg[]; done: boolean; report?: InterviewReport }

const KEY = 'interview'

const levels = [['junior', 'Junior', '0–2 năm: kiến thức nền'], ['middle', 'Middle', '2–5 năm: kinh nghiệm, đánh đổi'], ['senior', 'Senior', 'Trên 5 năm: thiết kế, dẫn dắt']] as const

const languages = [['vi', 'Tiếng Việt', 'Tập trung vào kiến thức'], ['en', 'Tiếng Anh', 'Luyện luôn cách diễn đạt, có sửa lỗi']] as const

const loadDraft = () => { const d = readOwn<Draft>(KEY); return d && Array.isArray(d.msgs) && d.track ? d : undefined }

export default function InterviewPage() {
  useTitle('Phỏng vấn thử')
  const { data: ai } = useLoad(aiApi.status, [])
  const { data: options, error } = useLoad(interviewApi.options, [])
  const [session, setSession] = useState<Draft>()
  if (error) return <Failed error={error} />
  if (!options || !ai) return <Loading />
  if (session) return <Room key={`${session.track}/${session.level}/${session.language}`} options={options} initial={session} onExit={() => setSession(undefined)} />
  return <Setup options={options} enabled={ai.enabled} onStart={setSession} />
}

function Setup({ options, enabled, onStart }: { options: InterviewOptions; enabled: boolean; onStart: (d: Draft) => void }) {
  const [draft, setDraft] = useState(loadDraft)
  const [s, setS] = useState<Settings>({ track: draft?.track ?? options.tracks[0].id, level: draft?.level ?? 'junior', language: draft?.language ?? 'vi' })
  const pick = (name: string, list: readonly (readonly [string, string, string])[], value: string, set: (v: string) => void) => (
    <div className="choices">
      {list.map(([id, title, hint]) => (
        <label key={id} className={`choice ${value === id ? 'on' : ''}`}>
          <input type="radio" name={name} checked={value === id} onChange={() => set(id)} /><b>{title}</b><small>{hint}</small>
        </label>
      ))}
    </div>
  )
  return (
    <Page>
      <div className="hello">
        <Miu mood="wave" size={92} className="miu-enter" />
        <div className="bubble-say"><h1>Phỏng vấn thử</h1><p>Miu hỏi từng câu, đào sâu theo câu trả lời của bạn, tối đa {options.questions} câu. Cuối buổi có điểm, chỗ còn thiếu và câu trả lời gợi ý.</p></div>
      </div>
      {!enabled && <Empty mood="think" title="Trợ lý AI chưa được bật"><p className="muted">Quản trị viên cần đặt khóa API ở server (biến môi trường <code>Gemini__ApiKey</code> hoặc <code>Anthropic__ApiKey</code>).</p></Empty>}
      {draft && draft.msgs.length > 0 && (
        <section className="review-banner" aria-label="Buổi phỏng vấn gần nhất">
          <span className="grow"><b>{draft.report ? 'Nhận xét buổi gần nhất' : 'Buổi đang làm dở'}</b>
            <small>{options.tracks.find(t => t.id === draft.track)?.title}, đã trả lời {draft.msgs.filter(m => m.role === 'user').length} câu</small></span>
          <button className="btn ghost" onClick={() => { removeOwn(KEY); setDraft(undefined) }}>Xóa</button>
          <button className="btn" disabled={!enabled && !draft.report} onClick={() => { unlockSpeech(); onStart(draft) }}>{draft.report ? 'Xem lại' : 'Làm tiếp'}</button>
        </section>
      )}
      <section className="card">
        <h3>Chủ đề</h3>
        {pick('track', options.tracks.map(t => [t.id, t.title, t.description] as const), s.track, track => setS({ ...s, track }))}
        <h3>Cấp bậc</h3>
        {pick('level', levels, s.level, level => setS({ ...s, level }))}
        <h3>Ngôn ngữ</h3>
        {pick('language', languages, s.language, l => setS({ ...s, language: l as Settings['language'] }))}
        <div className="actions"><button className="btn" disabled={!enabled} onClick={() => { unlockSpeech(); onStart({ ...s, msgs: [], done: false }) }}>Bắt đầu</button></div>
        <p className="muted small">Câu trả lời được gửi tới dịch vụ AI để chấm và chỉ lưu trên trình duyệt này. Đừng nhập thông tin bí mật của công ty.</p>
      </section>
    </Page>
  )
}

function Room({ options, initial, onExit }: { options: InterviewOptions; initial: Draft; onExit: () => void }) {
  const [d, setD] = useState(initial)
  const [text, setText] = useState('')
  const [busy, setBusy] = useState<'' | 'reply' | 'report'>('')
  const [error, setError] = useState<{ text: string; retry: () => void }>()
  const english = d.language === 'en'
  const [voiceOut, setVoiceOut] = useState(english && canSpeak)
  const bottom = useRef<HTMLDivElement>(null)
  // Đổi khi gửi lượt mới hoặc rời trang: kết quả của lượt cũ về muộn thì bỏ
  const turn = useRef(0)
  const listener = useListener({ continuous: true, lang: english ? 'en-US' : 'vi-VN', onEnd: t => { if (t.trim()) setText(old => `${old.trim()} ${t.trim()}`.trim().slice(0, 2000)) } })
  const body = (msgs: Msg[]): InterviewBody => ({ track: d.track, level: d.level, language: d.language, history: msgs.map(m => ({ role: m.role, text: m.text })) })
  const answers = d.msgs.filter(m => m.role === 'user').length
  const asked = d.msgs.filter(m => m.role === 'ai').length

  function update(next: Draft) { setD(next); writeOwn(KEY, next) }

  async function ask(msgs: Msg[]) {
    const me = ++turn.current
    setBusy('reply'); setError(undefined)
    try {
      const r = await interviewApi.turn(body(msgs))
      if (me !== turn.current) return
      const fixed = r.fixes.length && msgs.length ? [...msgs.slice(0, -1), { ...msgs[msgs.length - 1], fixes: r.fixes }] : msgs
      update({ ...d, msgs: [...fixed, { role: 'ai', text: r.reply }], done: r.done })
      setBusy('')
      if (voiceOut) void speak(r.reply)
    } catch (e) {
      if (me === turn.current) { setBusy(''); setError({ text: (e as Error).message, retry: () => ask(msgs) }) }
    }
  }
  function submit() {
    const value = text.trim()
    if (!value || busy || listener.listening) return
    stopSpeaking()
    const msgs: Msg[] = [...d.msgs, { role: 'user', text: value }]
    update({ ...d, msgs }); setText('')
    ask(msgs)
  }
  async function finish() {
    const me = ++turn.current
    listener.stop(); stopSpeaking()
    setBusy('report'); setError(undefined)
    try {
      const report = await interviewApi.report(body(d.msgs))
      if (me !== turn.current) return
      update({ ...d, report }); setBusy('')
    } catch (e) { if (me === turn.current) { setBusy(''); setError({ text: (e as Error).message, retry: finish }) } }
  }

  // Mở đầu buổi mới, hoặc hỏi tiếp khi lần trước rời trang lúc đang chờ câu hỏi
  const opened = useRef(false)
  useEffect(() => {
    if (opened.current) return
    opened.current = true
    if (!d.done && !d.report && d.msgs[d.msgs.length - 1]?.role !== 'ai') ask(d.msgs)
  }, []) // eslint-disable-line
  useEffect(() => { bottom.current?.scrollIntoView({ behavior: 'smooth', block: 'end' }) }, [d.msgs, busy])
  useEffect(() => () => { turn.current++; stopSpeaking() }, [])

  const heard = `${text} ${listener.final} ${listener.interim}`.trim()
  return (
    <Page>
      <div className="chat-head">
        <b>{options.tracks.find(t => t.id === d.track)?.title}</b>
        <small className="muted">Câu {Math.min(asked, options.questions)}/{options.questions}</small>
        <button className="link small-link" onClick={onExit}>Thoát</button>
        <span className="grow" />
        {english && <label className="inline small"><input type="checkbox" checked={voiceOut} disabled={!canSpeak} onChange={e => { setVoiceOut(e.target.checked); if (!e.target.checked) stopSpeaking() }} /> Đọc to</label>}
      </div>
      <div className="chat" aria-live="polite">
        {d.msgs.map((m, i) => (
          <div key={i} className={`bubble-wrap ${m.role}`}>
            {m.role === 'ai' ? <div className="bubble-row"><Miu head size={36} mood="idle" /><div className="bubble ai">{m.text}</div></div> : <div className="bubble user long">{m.text}</div>}
            {m.fixes && <div className="fixes">{m.fixes.map((f, k) => <p key={k}><s>{f.said}</s> → <b>{f.better}</b><br /><small className="muted">{f.why}</small></p>)}</div>}
          </div>
        ))}
        {busy === 'reply' && <div className="bubble-wrap ai"><div className="bubble-row"><Miu head size={36} mood="think" /><div className="bubble ai typing" aria-label="Miu đang nghĩ câu hỏi"><i /><i /><i /></div></div></div>}
        <div ref={bottom} />
      </div>
      {error && <p className="callout bad" role="alert">{error.text} <button className="link small-link" onClick={error.retry}>Thử lại</button></p>}
      {listener.error && <p className="callout bad" role="alert">{listener.error}</p>}
      {d.report ? <Report r={d.report} onExit={onExit} /> : <>
        {!d.done && (
          <form className="interview-input" onSubmit={e => { e.preventDefault(); submit() }}>
            <textarea className="input" rows={4} maxLength={2000} value={listener.listening ? heard : text} readOnly={listener.listening} onChange={e => setText(e.target.value)}
              onKeyDown={e => { if (e.key === 'Enter' && (e.ctrlKey || e.metaKey)) { e.preventDefault(); submit() } }}
              placeholder={listener.listening ? 'Đang nghe…' : english ? 'Trả lời bằng tiếng Anh, gõ hoặc nói…' : 'Trả lời như đang phỏng vấn thật, gõ hoặc nói…'} aria-label="Câu trả lời" />
            <div className="actions">
              {listener.supported && <button type="button" className={`mic ${listener.listening ? 'on' : ''}`} onClick={() => { if (listener.listening) listener.stop(); else { stopSpeaking(); listener.start() } }}
                aria-pressed={listener.listening} aria-label={listener.listening ? 'Dừng nói' : 'Bấm để nói'}><Icon name="mic" /></button>}
              <button className="btn" disabled={!!busy || listener.listening || !text.trim() || d.msgs[d.msgs.length - 1]?.role !== 'ai'}>Trả lời</button>
              <small className="muted">Ctrl Enter để gửi</small>
            </div>
          </form>
        )}
        {answers >= 2 && <div className="actions"><button className={`btn ${d.done ? '' : 'ghost'}`} disabled={!!busy} onClick={finish}>{busy === 'report' ? 'Đang chấm…' : d.done ? 'Xem nhận xét' : 'Dừng và xem nhận xét'}</button></div>}
      </>}
    </Page>
  )
}

function Report({ r, onExit }: { r: InterviewReport; onExit: () => void }) {
  const scores: [string, number][] = [['Kiến thức', r.knowledge], ['Lập luận', r.reasoning], ['Diễn đạt', r.communication], ...(r.english === null ? [] : [['Tiếng Anh', r.english] as [string, number]])]
  const average = scores.reduce((n, x) => n + x[1], 0) / scores.length
  return (
    <section className="card report fade" aria-label="Nhận xét buổi phỏng vấn">
      <div className="miu-says"><Miu mood={average >= 7 ? 'cheer' : average >= 5 ? 'happy' : 'think'} size={84} /><div className="bubble-say"><b>{r.verdict || 'Nhận xét'}</b><p>{r.summary}</p></div></div>
      <div className="report-grid">{scores.map(([name, n]) => <div key={name}><small>{name}</small><b>{n}/10</b></div>)}</div>
      {r.strengths.length > 0 && <><h3>Bạn làm tốt</h3><ul>{r.strengths.map((s, i) => <li key={i}>{s}</li>)}</ul></>}
      {r.improve.length > 0 && <><h3>Nên học thêm</h3><ul>{r.improve.map((s, i) => <li key={i}>{s}</li>)}</ul></>}
      {r.answers.length > 0 && <><h3>Trả lời tốt hơn</h3>{r.answers.map((a, i) => (
        <details key={i} className="better-answer"><summary>{a.question}</summary>{a.feedback && <p className="muted">{a.feedback}</p>}{a.better && <p>{a.better}</p>}</details>
      ))}</>}
      <p className="muted small">AI chấm có thể sai. Chỗ nào nghi ngờ, hãy đối chiếu với bài học.</p>
      <div className="actions"><button className="btn" onClick={onExit}>Phỏng vấn buổi khác</button></div>
    </section>
  )
}
