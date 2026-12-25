import { useCallback, useEffect, useRef, useState } from 'react'

/* ===== Đọc to (text-to-speech) ===== */

const synth = typeof speechSynthesis === 'undefined' ? null : speechSynthesis

export const canSpeak = !!synth

/** Tăng mỗi lần bắt đầu hoặc dừng đọc, để lượt đọc cũ biết mình đã bị thay. */
let run = 0

let voiceCache: SpeechSynthesisVoice | null | undefined

function englishVoice() {
  if (!synth) return null
  if (voiceCache) return voiceCache
  const voices = synth.getVoices().filter(v => v.lang.toLowerCase().startsWith('en'))
  const best = ['Samantha', 'Google US English', 'Microsoft Aria', 'Microsoft Jenny', 'Daniel', 'Karen', 'Alex']
  voiceCache = best.map(n => voices.find(v => v.name.includes(n))).find(Boolean) ?? voices.find(v => v.lang === 'en-US') ?? voices[0] ?? null
  return voiceCache
}

synth?.addEventListener?.('voiceschanged', () => { voiceCache = undefined })

/** Đọc một câu tiếng Anh. Trả Promise xong khi đọc hết (hoặc bị dừng). */
export function speak(text: string, rate = 0.95): Promise<void> {
  run++
  return new Promise(resolve => {
    if (!synth || !text.trim()) return resolve()
    synth.cancel()
    const u = new SpeechSynthesisUtterance(text)
    u.lang = 'en-US'
    u.rate = rate
    const voice = englishVoice()
    if (voice) u.voice = voice
    u.onend = () => resolve()
    u.onerror = () => resolve()
    synth.speak(u)
  })
}

export function stopSpeaking() { run++; synth?.cancel() }

/**
 * iOS chỉ cho đọc to sau một thao tác của người dùng. Gọi ngay trong hàm xử lý bấm nút
 * (trước khi chờ gì khác) để các lần đọc sau, kể cả tự động, không bị chặn.
 */
export function unlockSpeech() {
  if (!synth) return
  const u = new SpeechSynthesisUtterance(' ')
  u.volume = 0
  synth.speak(u)
}

/* ===== Nhiều giọng cho phần nghe (TOEIC) ===== */

/** Một câu nói. `s` là người nói: M, W (nam, nữ), M2, W2 (người thứ ba), N (người dẫn). */
export interface Line { s: string; t: string }

// Đoán giới tính theo tên giọng (macOS, Windows, Chrome, Edge). Bỏ các giọng hiệu ứng của macOS.
const MALE = /\b(male|david|mark|alex|daniel|fred|guy|james|george|ryan|aaron|arthur|thomas|rishi|oliver|gordon|christopher|eric|roger|brian|andrew|william|liam|tom|lee|evan|nathan|matthew|justin|joey|russell)\b/i

const FEMALE = /\b(female|samantha|karen|victoria|zira|susan|hazel|libby|moira|tessa|fiona|serena|kate|allison|ava|nicky|aria|jenny|sonia|catherine|emma|olivia|amy|joanna|salli|kimberly|ivy|natasha|michelle|clara|sara|susie|zoe|nora|isha|veena)\b/i

const NOVELTY = /(albert|bad news|bahh|bells|boing|bubbles|cellos|good news|jester|organ|superstar|trinoids|whisper|wobble|zarvox|junior|kathy|princess|ralph|eddy|flo|grandma|grandpa|reed|rocko|sandy|shelley)/i

type Cast = Record<string, { voice: SpeechSynthesisVoice | null; pitch: number }>

let castCache: Cast | undefined

synth?.addEventListener?.('voiceschanged', () => { castCache = undefined })

function cast(): Cast {
  if (castCache) return castCache
  const voices = (synth?.getVoices() ?? []).filter(v => v.lang.toLowerCase().startsWith('en') && !NOVELTY.test(v.name))
  // Giọng tự nhiên (Google, Microsoft Online, Siri, Enhanced) nghe dễ hơn giọng máy cũ
  const rank = (v: SpeechSynthesisVoice) => (/(natural|online|enhanced|premium|google|siri)/i.test(v.name) ? 2 : 0) + (v.lang === 'en-US' ? 1 : 0)
  const sorted = [...voices].sort((a, b) => rank(b) - rank(a))
  const men = sorted.filter(v => MALE.test(v.name) && !FEMALE.test(v.name))
  const women = sorted.filter(v => FEMALE.test(v.name))
  // Người thứ hai cùng giới: ưu tiên giọng khác vùng (Mỹ, Anh, Úc...) như đề thật
  const second = (list: SpeechSynthesisVoice[], first?: SpeechSynthesisVoice) =>
    list.find(v => v !== first && v.lang !== first?.lang) ?? list.find(v => v !== first)
  const base = englishVoice()
  const [m1, w1] = [men[0], women[0]]
  const [m2, w2] = [second(men, m1), second(women, w1)]
  // Không đoán được giọng nam/nữ (thường gặp trên Android): dùng một giọng, đổi cao độ cho dễ phân biệt
  castCache = {
    M: { voice: m1 ?? base, pitch: m1 ? 1 : 0.7 },
    W: { voice: w1 ?? base, pitch: w1 ? 1 : 1.3 },
    M2: { voice: m2 ?? m1 ?? base, pitch: m2 ? 1 : 0.85 },
    W2: { voice: w2 ?? w1 ?? base, pitch: w2 ? 1 : 1.15 },
  }
  castCache.N = castCache.W2
  return castCache
}

/** Tên giọng sẽ dùng cho mỗi vai, để hiện trong phần thử giọng. */
export const castNames = () => Object.fromEntries(Object.entries(cast()).map(([k, v]) => [k, v.voice?.name ?? 'Giọng mặc định']))

/**
 * Đọc lần lượt nhiều câu, mỗi người nói một giọng. Promise xong khi đọc hết hoặc khi bị dừng (stopSpeaking, speak).
 * Có hẹn giờ dự phòng vì có trình duyệt thỉnh thoảng không báo đọc xong.
 */
export function speakLines(lines: Line[], rate = 0.95, gap = 380): Promise<void> {
  const me = ++run
  synth?.cancel()
  return new Promise(resolve => {
    if (!synth || !lines.length) return resolve()
    const roles = cast()
    let i = 0
    const next = () => {
      if (me !== run || i >= lines.length) return resolve()
      const { s, t } = lines[i++]
      const role = roles[s] ?? roles.W
      const u = new SpeechSynthesisUtterance(t)
      u.lang = role.voice?.lang ?? 'en-US'
      if (role.voice) u.voice = role.voice
      u.pitch = role.pitch
      u.rate = rate
      let done = false
      const guard = setTimeout(() => finish(), 3000 + (t.length * 95) / rate)
      function finish() { if (done) return; done = true; clearTimeout(guard); setTimeout(next, gap) }
      u.onend = finish
      u.onerror = finish
      synth.speak(u)
    }
    setTimeout(next, 120)   // Chrome đôi khi bỏ câu nói ngay sau cancel()
  })
}

/* ===== Nhận giọng nói (speech-to-text) của trình duyệt ===== */

interface Recognition extends EventTarget {
  lang: string; continuous: boolean; interimResults: boolean; maxAlternatives: number
  start(): void; stop(): void; abort(): void
  onresult: ((e: RecognitionEvent) => void) | null
  onend: (() => void) | null
  onerror: ((e: { error: string }) => void) | null
}

interface RecognitionEvent { resultIndex: number; results: ArrayLike<ArrayLike<{ transcript: string }> & { isFinal: boolean }> }

type RecognitionCtor = new () => Recognition

const Ctor = (typeof window === 'undefined' ? undefined
  : (window as unknown as { SpeechRecognition?: RecognitionCtor; webkitSpeechRecognition?: RecognitionCtor }).SpeechRecognition
    ?? (window as unknown as { webkitSpeechRecognition?: RecognitionCtor }).webkitSpeechRecognition)

export const canListen = !!Ctor

const errorText: Record<string, string> = {
  'not-allowed': 'Chưa cho phép dùng micro. Hãy bật quyền micro cho trang này trong cài đặt trình duyệt.',
  'service-not-allowed': 'Trình duyệt không cho dùng nhận giọng nói ở đây.',
  'audio-capture': 'Không tìm thấy micro.',
  'network': 'Nhận giọng nói cần kết nối mạng.',
}

/**
 * Nghe và chuyển giọng thành chữ.
 * `continuous`: giữ micro mở qua các lần ngắt câu (đọc đoạn văn); tắt thì tự dừng khi người nói ngừng (hội thoại).
 * `final` là phần đã chốt, `interim` là phần đang nhận dở.
 */
export function useListener({ continuous, onEnd, lang = 'en-US' }: { continuous: boolean; onEnd?: (finalText: string) => void; lang?: 'en-US' | 'vi-VN' }) {
  const [listening, setListening] = useState(false)
  const [final, setFinal] = useState('')
  const [interim, setInterim] = useState('')
  const [error, setError] = useState('')
  const rec = useRef<Recognition | null>(null)
  const wanted = useRef(false)
  const finalRef = useRef('')
  const endRef = useRef(onEnd)
  endRef.current = onEnd

  const start = useCallback(() => {
    if (!Ctor || wanted.current) return
    stopSpeaking()
    setError(''); setInterim('')
    finalRef.current = ''; setFinal('')
    const r = new Ctor()
    r.lang = lang
    r.continuous = continuous
    r.interimResults = true
    r.maxAlternatives = 1
    r.onresult = e => {
      let interimText = ''
      for (let i = e.resultIndex; i < e.results.length; i++) {
        const res = e.results[i]
        if (res.isFinal) finalRef.current = `${finalRef.current} ${res[0].transcript}`.trim()
        else interimText += res[0].transcript
      }
      setFinal(finalRef.current)
      setInterim(interimText.trim())
    }
    r.onerror = e => {
      if (e.error === 'no-speech' || e.error === 'aborted') return
      setError(errorText[e.error] ?? `Lỗi nhận giọng nói (${e.error}).`)
      wanted.current = false
    }
    r.onend = () => {
      // Chrome tự ngắt sau một lúc im lặng; đang đọc đoạn văn thì mở lại
      if (wanted.current && continuous) { try { r.start(); return } catch { /* rơi xuống kết thúc */ } }
      const wasWanted = wanted.current
      wanted.current = false
      setListening(false); setInterim('')
      if (wasWanted || !continuous) endRef.current?.(finalRef.current)
    }
    rec.current = r
    wanted.current = true
    try { r.start(); setListening(true) } catch { wanted.current = false; setError('Chưa mở được micro.') }
  }, [continuous, lang])

  const stop = useCallback(() => {
    wanted.current = false
    rec.current?.stop()
  }, [])

  useEffect(() => () => { wanted.current = false; rec.current?.abort() }, [])
  return { supported: canListen, listening, final, interim, error, start, stop }
}

/* ===== So khớp bài đọc với giọng nói ===== */

/** `extra`: từ người học gõ thừa, không có trong bài (chỉ có khi `strict`). */
export type WordState = 'ok' | 'wrong' | 'missed' | 'pending' | 'extra'

export interface WordResult { text: string; state: WordState; heard?: string }

const small = ['zero', 'one', 'two', 'three', 'four', 'five', 'six', 'seven', 'eight', 'nine', 'ten', 'eleven', 'twelve', 'thirteen', 'fourteen', 'fifteen', 'sixteen', 'seventeen', 'eighteen', 'nineteen', 'twenty']

export const normalize = (w: string) => {
  const t = w.toLowerCase().replace(/[’']/g, '').replace(/[^a-z0-9]/g, '')
  return /^\d+$/.test(t) && Number(t) < small.length ? small[Number(t)] : t
}

function lev(a: string, b: string) {
  const d = Array.from({ length: a.length + 1 }, (_, i) => [i, ...Array(b.length).fill(0)])
  for (let j = 1; j <= b.length; j++) d[0][j] = j
  for (let i = 1; i <= a.length; i++)
    for (let j = 1; j <= b.length; j++) d[i][j] = Math.min(d[i - 1][j] + 1, d[i][j - 1] + 1, d[i - 1][j - 1] + (a[i - 1] === b[j - 1] ? 0 : 1))
  return d[a.length][b.length]
}

const fuzzy = (a: string, b: string) => a === b || (a.length >= 5 && b.length >= 5 && lev(a, b) <= 1)

/** Từ ghép có gạch nối ("well-known") hay được nhận hoặc gõ thành hai từ: ghép lại cho khớp với bài. */
function joinHyphens(spoken: string[], expected: string[]) {
  const joined = new Map(expected.filter(w => /\w[-‐‑]\w/.test(w)).map(w => [normalize(w), w.split(/[-‐‑]/).length]))
  if (!joined.size) return spoken
  const longest = Math.max(...joined.values())
  const out: string[] = []
  for (let i = 0; i < spoken.length;) {
    let take = 1
    for (let k = longest; k > 1; k--) if (joined.get(spoken.slice(i, i + k).join('')) === k) { take = k; break }
    out.push(spoken.slice(i, i + take).join(''))
    i += take
  }
  return out
}

/**
 * Căn chỉnh các từ trong bài với các từ nhận được: từ khớp là "ok", từ bị thay bằng từ khác là "wrong"
 * (kèm từ nghe được), từ bị bỏ qua là "missed". Các từ sau chỗ đã đọc tới là "pending" (chưa đọc, không tính lỗi).
 * Kết quả có đúng một mục cho mỗi từ trong bài; riêng `strict` có thêm các mục "extra" xen giữa cho từ gõ thừa.
 */
export function alignReading(expected: string[], spokenText: string, opts: { strict?: boolean; complete?: boolean } = {}): WordResult[] {
  // strict: so khớp đúng từng chữ (nghe chép cần đúng chính tả); complete: người học đã xong, từ còn thiếu ở cuối tính là bỏ sót
  const same = opts.strict ? (a: string, b: string) => a === b : fuzzy
  const e = expected.map(normalize)
  const s = joinHyphens(spokenText.split(/\s+/).map(normalize).filter(Boolean), expected)
  const n = e.length, m = s.length
  const cost = Array.from({ length: n + 1 }, () => new Array<number>(m + 1).fill(0))
  for (let i = 1; i <= n; i++) cost[i][0] = i
  for (let j = 1; j <= m; j++) cost[0][j] = j * 0.5   // từ nói thừa rẻ hơn từ bỏ sót
  for (let i = 1; i <= n; i++)
    for (let j = 1; j <= m; j++)
      cost[i][j] = Math.min(cost[i - 1][j] + 1, cost[i][j - 1] + 0.5, cost[i - 1][j - 1] + (same(e[i - 1], s[j - 1]) ? 0 : 1))
  const out: WordResult[] = expected.map(text => ({ text, state: 'missed' as WordState }))
  const extras: { before: number; text: string }[] = []   // gom từ cuối lên đầu
  let i = n, j = m
  while (i > 0 || j > 0) {
    if (i > 0 && j > 0 && cost[i][j] === cost[i - 1][j - 1] + (same(e[i - 1], s[j - 1]) ? 0 : 1)) {
      out[i - 1] = same(e[i - 1], s[j - 1]) ? { text: expected[i - 1], state: 'ok' } : { text: expected[i - 1], state: 'wrong', heard: s[j - 1] }
      i--; j--
    } else if (i > 0 && cost[i][j] === cost[i - 1][j] + 1) i--
    else { extras.push({ before: i, text: s[j - 1] }); j-- }
  }
  // Dấu câu đứng riêng ("—") không đọc lên được, luôn tính là đúng
  e.forEach((w, k) => { if (!w) out[k] = { text: expected[k], state: 'ok' } })
  if (opts.strict) for (const x of extras) out.splice(x.before, 0, { text: x.text, state: 'extra' })
  if (opts.complete) return out
  // Từ sau chỗ đọc tới: chưa đọc
  let last = -1
  out.forEach((w, k) => { if (w.state !== 'missed' && normalize(w.text)) last = k })
  for (let k = last + 1; k < out.length; k++) out[k] = { text: out[k].text, state: 'pending' }
  return out
}

/** Phần trăm từ đúng. Từ gõ thừa tính như một từ sai. */
export const accuracy = (words: WordResult[]) => {
  const done = words.filter(w => w.state !== 'pending')
  return done.length ? Math.round(done.filter(w => w.state === 'ok').length * 100 / done.length) : 0
}
