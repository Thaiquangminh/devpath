import { useEffect, useRef, useState } from 'react'
import { Link } from 'react-router-dom'
import { aiApi } from '@/api/ai'
import { type ChatReply, type Correction, type Scenario, speakingApi, type TalkReport } from '@/api/english/speaking'
import { vocabularyApi } from '@/api/english/vocabulary'
import { Speak } from '@/components/Speak'
import { toast } from '@/components/effects'
import { Miu } from '@/components/miu'
import { Failed, Icon, Loading, Page } from '@/components/ui'
import { WordSheet } from '@/features/english/vocabulary'
import { useLoad } from '@/hooks/useLoad'
import { useTitle } from '@/hooks/useTitle'
import { canSpeak, speak, stopSpeaking, unlockSpeech, useListener } from '@/lib/voice'

interface Msg { role: 'ai' | 'user'; text: string; vi?: string; corrections?: Correction[]; tip?: string }

export default function Talk() {
  useTitle('Nói chuyện với AI')
  const { data: ai } = useLoad(aiApi.status, [])
  const { data: scenarios, error } = useLoad(speakingApi.scenarios, [])
  const [scenario, setScenario] = useState<Scenario>()
  if (error) return <Failed error={error} back="/en" />
  if (!scenarios || !ai) return <Loading />
  if (!scenario) return (
    <Page>
      <p className="back"><Link to="/en">Tiếng Anh</Link></p>
      <div className="hello">
        <Miu mood="wave" size={92} className="miu-enter" />
        <div className="bubble-say"><h1>Nói chuyện với Miu</h1><p>Chọn một tình huống rồi nói bằng micro hoặc gõ. Miu trả lời bằng tiếng Anh, đọc to lên và chỉ ra lỗi trong câu bạn vừa nói.</p></div>
      </div>
      {!ai.enabled && <p className="callout bad">Trợ lý AI chưa được bật. Quản trị viên dán khóa Gemini vào <code>backend/src/DevPath.Api/appsettings.Local.json</code> rồi khởi động lại máy chủ (hoặc đặt biến <code>Gemini__ApiKey</code> hay <code>Anthropic__ApiKey</code>).</p>}
      <ul className="cards">
        {scenarios.map(s => <li key={s.id}><button disabled={!ai.enabled} onClick={() => { unlockSpeech(); setScenario(s) }}><span className="grow"><b>{s.title}</b><small>{s.description}</small></span></button></li>)}
      </ul>
    </Page>
  )
  return <Chat scenario={scenario} onExit={() => { stopSpeaking(); setScenario(undefined) }} />
}

function Chat({ scenario, onExit }: { scenario: Scenario; onExit: () => void }) {
  const [msgs, setMsgs] = useState<Msg[]>([])
  const [text, setText] = useState('')
  const [busy, setBusy] = useState(false)
  const [talking, setTalking] = useState(false)
  const [error, setError] = useState<{ text: string; retry: () => void }>()
  const [voiceOut, setVoiceOut] = useState(canSpeak)
  const [handsFree, setHandsFree] = useState(false)
  const [word, setWord] = useState<{ word: string; context: string }>()
  const [report, setReport] = useState<TalkReport>()
  const [reporting, setReporting] = useState(false)
  const bottom = useRef<HTMLDivElement>(null)
  // Giá trị mới nhất cho các hàm gọi lại (nhận giọng xong, đọc xong)
  const msgsRef = useRef(msgs); msgsRef.current = msgs
  const handsRef = useRef(handsFree); handsRef.current = handsFree
  const voiceRef = useRef(voiceOut); voiceRef.current = voiceOut
  const listener = useListener({ continuous: false, onEnd: t => { if (t.trim() && !reportingRef.current) send(t.trim()) } })
  const reportingRef = useRef(false)
  // Số lượt nói: đổi khi gửi câu mới, bấm tổng kết hoặc rời trang. Lượt cũ thấy số đã đổi thì dừng, không tự đọc hay bật micro nữa
  const turn = useRef(0)
  const userTurns = msgs.filter(m => m.role === 'user').length

  async function ask(history: Msg[]) {
    const me = ++turn.current
    setBusy(true); setError(undefined)
    try {
      const r: ChatReply = await speakingApi.chat(scenario.id, history.map(m => ({ role: m.role, text: m.text })))
      if (me !== turn.current) return
      setMsgs(cur => {
        const next = [...cur]
        // Lỗi của câu người học vừa nói gắn vào chính câu đó
        if (r.corrections.length && next.length && next[next.length - 1].role === 'user') next[next.length - 1] = { ...next[next.length - 1], corrections: r.corrections }
        return [...next, { role: 'ai', text: r.reply, vi: r.vi, tip: r.tip }]
      })
      setBusy(false)
      if (voiceRef.current) { setTalking(true); await speak(r.reply, 0.95) }
      if (me !== turn.current) return
      setTalking(false)
      if (handsRef.current) listener.start()
    } catch (e) {
      if (me !== turn.current) return
      setBusy(false); setError({ text: (e as Error).message, retry: () => ask(msgsRef.current) })
    }
  }

  // Miu mở đầu cuộc trò chuyện
  const opened = useRef(false)
  useEffect(() => { if (!opened.current) { opened.current = true; ask([]) } }, []) // eslint-disable-line
  useEffect(() => { bottom.current?.scrollIntoView({ behavior: 'smooth', block: 'end' }) }, [msgs, busy, report])
  useEffect(() => () => { turn.current++; stopSpeaking() }, [])

  function send(t: string) {
    const value = t.trim()
    if (!value || busy || reportingRef.current) return
    stopSpeaking(); setTalking(false)
    const next: Msg[] = [...msgsRef.current, { role: 'user', text: value }]
    setMsgs(next); setText('')
    ask(next)
  }

  async function finish() {
    const me = ++turn.current
    reportingRef.current = true
    listener.stop(); stopSpeaking(); setTalking(false)
    setReporting(true); setError(undefined)
    try {
      const r = await speakingApi.report(scenario.id, msgsRef.current.map(m => ({ role: m.role, text: m.text })))
      if (me === turn.current) setReport(r)
    } catch (e) { if (me === turn.current) setError({ text: (e as Error).message, retry: finish }) }
    finally { reportingRef.current = false; if (me === turn.current) setReporting(false) }
  }

  const lastAi = msgs.map(m => m.role).lastIndexOf('ai')
  return (
    <Page>
      <div className="chat-head">
        <b>{scenario.title}</b>
        <button className="link small-link" onClick={onExit}>Đổi tình huống</button>
        <span className="grow" />
        <label className="inline small"><input type="checkbox" checked={voiceOut} disabled={!canSpeak} onChange={e => { setVoiceOut(e.target.checked); if (!e.target.checked) { stopSpeaking(); setTalking(false) } }} /> Đọc to</label>
        <label className="inline small" title="Miu đọc xong thì tự bật micro"><input type="checkbox" checked={handsFree} disabled={!listener.supported} onChange={e => setHandsFree(e.target.checked)} /> Rảnh tay</label>
      </div>

      <div className="chat" aria-live="polite">
        {msgs.map((m, i) => (
          <div key={i} className={`bubble-wrap ${m.role}`}>
            {m.role === 'ai'
              ? <div className="bubble-row">
                <Miu head size={36} mood={i === lastAi && talking ? 'talk' : 'idle'} />
                <div className="bubble ai">{m.text.split(/(\s+)/).map((w, k) => /\S/.test(w) ? <button key={k} type="button" className="tap" onClick={() => setWord({ word: w, context: m.text })}>{w}</button> : w)}</div>
              </div>
              : <div className="bubble user">{m.text}</div>}
            {m.role === 'ai' && <div className="bubble-tools"><Speak text={m.text} /><Vi vi={m.vi} />{m.tip && <small className="tip">💡 {m.tip}</small>}</div>}
            {m.corrections && m.corrections.length > 0 && (
              <div className="fixes">{m.corrections.map((c, k) => <p key={k}><s>{c.said}</s> → <b>{c.better}</b><br /><small className="muted">{c.why}</small></p>)}</div>
            )}
          </div>
        ))}
        {busy && <div className="bubble-wrap ai"><div className="bubble-row"><Miu head size={36} mood="think" /><div className="bubble ai typing" aria-label="Miu đang trả lời"><i /><i /><i /></div></div></div>}
        {report && <Report report={report} onWord={w => setWord(w)} />}
        <div ref={bottom} />
      </div>
      {error && <p className="callout bad" role="alert">{error.text} <button className="link small-link" onClick={error.retry}>Thử lại</button></p>}
      {listener.error && <p className="callout bad" role="alert">{listener.error}</p>}

      {!report && (
        <form className="chat-input" onSubmit={e => { e.preventDefault(); send(text) }}>
          {listener.supported && (
            <button type="button" className={`mic ${listener.listening ? 'on' : ''}`} onClick={() => listener.listening ? listener.stop() : listener.start()}
              aria-pressed={listener.listening} aria-label={listener.listening ? 'Dừng nói' : 'Bấm để nói'}><Icon name="mic" /></button>
          )}
          <input className="input grow" value={listener.listening ? `${listener.final} ${listener.interim}`.trim() : text} readOnly={listener.listening}
            onChange={e => setText(e.target.value)} maxLength={600} placeholder={listener.listening ? 'Đang nghe…' : 'Nói bằng micro hoặc gõ tiếng Anh…'} aria-label="Tin nhắn" />
          <button className="btn" disabled={busy || reporting || listener.listening || !text.trim()}>Gửi</button>
          {userTurns >= 2 && <button type="button" className="btn ghost" disabled={busy || reporting} onClick={finish} title="Kết thúc và xem Miu nhận xét">{reporting ? 'Đang chấm…' : 'Tổng kết'}</button>}
        </form>
      )}
      {report && <div className="actions"><button className="btn" onClick={onExit}>Chọn tình huống khác</button><button className="btn ghost" onClick={() => setReport(undefined)}>Nói tiếp</button></div>}
      {word && <WordSheet word={word.word} context={word.context} aiEnabled onClose={() => setWord(undefined)} />}
    </Page>
  )
}

function Vi({ vi }: { vi?: string }) {
  const [open, setOpen] = useState(false)
  if (!vi) return null
  return <><button type="button" className="chip" onClick={() => setOpen(!open)}>{open ? 'Ẩn dịch' : 'Dịch'}</button>{open && <span className="vi fade">{vi}</span>}</>
}

/** Tổng kết buổi nói: điểm từng mặt, điểm tốt, điều nên sửa, từ nên học (bấm để lưu). */
function Report({ report, onWord }: { report: TalkReport; onWord: (w: { word: string; context: string }) => void }) {
  const avg = Math.round((report.fluency + report.grammar + report.vocabulary) / 3 * 10)
  const [saved, setSaved] = useState<string[]>([])
  async function save(w: TalkReport['words'][number]) {
    try { await vocabularyApi.add({ word: w.word, meaning: w.meaning, source: 'talk' }); setSaved(s => [...s, w.word]); toast('Đã lưu từ', w.word, '📚') }
    catch (e) { toast('Chưa lưu được', (e as Error).message, '⚠️') }
  }
  return (
    <section className="card report fade" aria-label="Tổng kết buổi nói">
      <div className="miu-says"><Miu mood={avg >= 70 ? 'cheer' : avg >= 50 ? 'happy' : 'think'} size={84} /><div className="bubble-say"><b>Tổng kết buổi nói</b><p>{report.summary}</p></div></div>
      <div className="report-grid">
        <div><small>Trôi chảy</small><b>{report.fluency}/10</b></div>
        <div><small>Ngữ pháp</small><b>{report.grammar}/10</b></div>
        <div><small>Từ vựng</small><b>{report.vocabulary}/10</b></div>
      </div>
      {report.strengths.length > 0 && <><h3>Bạn làm tốt</h3><ul>{report.strengths.map((s, i) => <li key={i}>{s}</li>)}</ul></>}
      {report.improve.length > 0 && <><h3>Nên sửa</h3><ul>{report.improve.map((s, i) => <li key={i}>{s}</li>)}</ul></>}
      {report.words.length > 0 && <>
        <h3>Từ nên học cho chủ đề này</h3>
        <ul className="plain">{report.words.map(w => (
          <li key={w.word} className="row"><span className="grow"><b>{w.word}</b> {w.meaning}</span><Speak text={w.word} />
            {saved.includes(w.word) ? <small className="good-text">Đã lưu ✓</small> : <button className="chip" onClick={() => save(w)}>Lưu</button>}
            <button className="chip" onClick={() => onWord({ word: w.word, context: '' })} aria-label={`Tra kỹ từ ${w.word}`}>Tra</button></li>
        ))}</ul>
      </>}
    </section>
  )
}
