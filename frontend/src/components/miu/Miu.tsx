import { useEffect, useState } from 'react'
import { type Gear, isGear } from './gear'
import { usePrefs } from '@/lib/prefs'

export type Mood = 'idle' | 'happy' | 'cheer' | 'sleep' | 'think' | 'sad' | 'talk' | 'wave'

/**
 * Miu, chú mèo linh vật. Vẽ bằng SVG, chuyển động bằng CSS (`styles/miu.css`).
 * `head` chỉ vẽ phần đầu (dùng làm logo). Bấm vào Miu thì Miu nhảy lên một cái.
 * Miu đeo phụ kiện đang chọn trong Cài đặt; truyền `gear` để vẽ phụ kiện khác (xem trước), `gear=""` để không đeo.
 */
export function Miu({ mood = 'idle', size = 120, head = false, className = '', label, gear }: { mood?: Mood; size?: number; head?: boolean; className?: string; label?: string; gear?: Gear | '' }) {
  const { miuWear } = usePrefs()
  const wear = gear ?? (isGear(miuWear) ? miuWear : '')
  const [poke, setPoke] = useState(false)
  useEffect(() => { if (!poke) return; const t = setTimeout(() => setPoke(false), 700); return () => clearTimeout(t) }, [poke])
  const m: Mood = poke ? 'happy' : mood
  const eyesClosed = m === 'happy' || m === 'cheer' || m === 'wave'
  return (
    <svg className={`miu miu-${m} ${poke ? 'miu-poke' : ''} ${className}`} viewBox={head ? '14 2 92 92' : '0 0 120 124'} width={size} height={size}
      role={label ? 'img' : undefined} aria-label={label} aria-hidden={label ? undefined : true} onClick={() => setPoke(true)}>
      <g className="miu-all">
        {!head && <>
          <path className="miu-tail" d="M88 104c14 2 22-6 20-18-1-7 6-9 8-3 4 14-6 30-28 28z" fill="var(--miu-fur)" stroke="var(--miu-line)" strokeWidth="2.5" strokeLinejoin="round" />
          <ellipse cx="60" cy="102" rx="31" ry="21" fill="var(--miu-fur)" stroke="var(--miu-line)" strokeWidth="2.5" />
          <ellipse cx="60" cy="106" rx="17" ry="13" fill="var(--miu-cream)" />
          {m === 'cheer' || m === 'wave'
            ? <>
              <ellipse className="miu-arm-l" cx="26" cy={m === 'cheer' ? 66 : 96} rx="8" ry="7" fill="var(--miu-fur)" stroke="var(--miu-line)" strokeWidth="2.5" />
              <ellipse className="miu-arm-r" cx="94" cy="66" rx="8" ry="7" fill="var(--miu-fur)" stroke="var(--miu-line)" strokeWidth="2.5" />
            </>
            : <>
              <ellipse cx="46" cy="118" rx="9" ry="5.5" fill="var(--miu-cream)" stroke="var(--miu-line)" strokeWidth="2.5" />
              <ellipse cx="74" cy="118" rx="9" ry="5.5" fill="var(--miu-cream)" stroke="var(--miu-line)" strokeWidth="2.5" />
            </>}
          {wear === 'scarf' && <Scarf />}
        </>}
        <g className="miu-head">
          <g className="miu-ear-l">
            <path d="M24 44 26 10l26 18z" fill="var(--miu-fur)" stroke="var(--miu-line)" strokeWidth="2.5" strokeLinejoin="round" />
            <path d="M30 34 31 19l11 8z" fill="var(--miu-pink)" />
          </g>
          <g className="miu-ear-r">
            <path d="M96 44 94 10 68 28z" fill="var(--miu-fur)" stroke="var(--miu-line)" strokeWidth="2.5" strokeLinejoin="round" />
            <path d="M90 34 89 19l-11 8z" fill="var(--miu-pink)" />
          </g>
          <ellipse cx="60" cy="54" rx="40" ry="34" fill="var(--miu-fur)" stroke="var(--miu-line)" strokeWidth="2.5" />
          <path d="M52 22v9M60 20v11M68 22v9" stroke="var(--miu-stripe)" strokeWidth="4" strokeLinecap="round" />
          <path d="M21 52h8M20 60h9M99 52h-8M100 60h-9" stroke="var(--miu-stripe)" strokeWidth="3.5" strokeLinecap="round" />
          <ellipse cx="60" cy="68" rx="20" ry="14" fill="var(--miu-cream)" />
          <ellipse cx="36" cy="66" rx="6" ry="3.5" fill="var(--miu-pink)" opacity=".7" />
          <ellipse cx="84" cy="66" rx="6" ry="3.5" fill="var(--miu-pink)" opacity=".7" />
          <Eyes mood={m} closed={eyesClosed} />
          {wear === 'glasses' && <Glasses />}
          <path d="M56 60h8l-4 4.5z" fill="var(--miu-nose)" stroke="var(--miu-nose)" strokeWidth="2" strokeLinejoin="round" />
          <Mouth mood={m} />
          <path d="M18 64l14 2M18 72l14-2M102 64l-14 2M102 72l-14-2" stroke="var(--miu-line)" strokeWidth="1.6" strokeLinecap="round" opacity=".55" />
          {wear === 'headphones' && <Headphones />}
          {wear === 'cap' && <Cap />}
          {wear === 'crown' && <Crown />}
        </g>
        {m === 'sleep' && <g className="miu-zzz" fill="var(--miu-line)" fontWeight="900" fontFamily="inherit"><text x="92" y="22" fontSize="14">z</text><text x="102" y="10" fontSize="10">z</text></g>}
        {m === 'cheer' && <g className="miu-spark" fill="var(--miu-spark)"><path d="M10 30l3 7 7 3-7 3-3 7-3-7-7-3 7-3z" /><path d="M108 20l2 5 5 2-5 2-2 5-2-5-5-2 5-2z" /></g>}
        {m === 'think' && <g className="miu-dots" fill="var(--miu-line)"><circle cx="100" cy="18" r="3" /><circle cx="108" cy="10" r="2.2" /><circle cx="114" cy="3" r="1.6" /></g>}
      </g>
    </svg>
  )
}

/* ===== Phụ kiện (toạ độ theo khung 120×124 của Miu) ===== */
const ink = 'var(--miu-line)'

function Scarf() {
  return <g className="miu-gear">
    <path d="M70 90l7 18-9 2-4-18z" fill="#ec3f55" stroke={ink} strokeWidth="2.5" strokeLinejoin="round" />
    <path d="M31 83q29 13 58 0l3 9q-32 15-64 0z" fill="#ec3f55" stroke={ink} strokeWidth="2.5" strokeLinejoin="round" />
    <path d="M43 88l2 6M57 90l1 7M71 88l-1 6" stroke="#fff" strokeWidth="2" strokeLinecap="round" opacity=".55" />
  </g>
}

function Glasses() {
  return <g className="miu-gear" fill="none" stroke="#231a3d" strokeWidth="2.6" strokeLinecap="round">
    <circle cx="45" cy="52" r="10.5" fill="#ffffff30" /><circle cx="75" cy="52" r="10.5" fill="#ffffff30" />
    <path d="M55.5 51q4.5-3 9 0M34.6 50l-12-4M85.4 50l12-4" />
  </g>
}

function Headphones() {
  return <g className="miu-gear">
    <path d="M22 52C20 8 100 8 98 52" fill="none" stroke="#3b3260" strokeWidth="6" strokeLinecap="round" />
    <rect x="11" y="42" width="15" height="25" rx="7" fill="#6d4aff" stroke={ink} strokeWidth="2.5" />
    <rect x="94" y="42" width="15" height="25" rx="7" fill="#6d4aff" stroke={ink} strokeWidth="2.5" />
  </g>
}

function Cap() {
  return <g className="miu-gear">
    <path d="M40 21v9q20 9 40 0v-9" fill="#231a3d" />
    <path d="M60 3 99 16 60 29 21 16Z" fill="#231a3d" stroke="#3b3260" strokeWidth="1.5" strokeLinejoin="round" />
    <path d="M60 16 91 21v13" fill="none" stroke="#ffb21e" strokeWidth="2.6" strokeLinecap="round" />
    <circle cx="91" cy="36" r="3.6" fill="#ffb21e" />
  </g>
}

function Crown() {
  return <g className="miu-gear">
    <path d="M37 27 41 6l11 12 8-15 8 15 11-12 4 21Z" fill="#ffc83d" stroke="#b97c0a" strokeWidth="2.5" strokeLinejoin="round" />
    <circle cx="60" cy="19" r="2.8" fill="#ec3f55" /><circle cx="47" cy="21" r="2.2" fill="#1f9ff0" /><circle cx="73" cy="21" r="2.2" fill="#1f9ff0" />
  </g>
}

function Eyes({ mood, closed }: { mood: Mood; closed: boolean }) {
  if (closed) return <path d="M38 54q7-9 14 0M68 54q7-9 14 0" fill="none" stroke="var(--miu-line)" strokeWidth="3.5" strokeLinecap="round" />
  if (mood === 'sleep') return <path d="M38 52q7 6 14 0M68 52q7 6 14 0" fill="none" stroke="var(--miu-line)" strokeWidth="3.5" strokeLinecap="round" />
  const dy = mood === 'think' ? -4 : mood === 'sad' ? 2 : 0
  return (
    <g className="miu-eyes">
      <ellipse cx="45" cy={52 + dy} rx="6" ry="7.5" fill="var(--miu-line)" />
      <ellipse cx="75" cy={52 + dy} rx="6" ry="7.5" fill="var(--miu-line)" />
      <circle cx="47" cy={49 + dy} r="2.2" fill="#fff" />
      <circle cx="77" cy={49 + dy} r="2.2" fill="#fff" />
      {mood === 'sad' && <path d="M37 44l12-4M83 44l-12-4" stroke="var(--miu-line)" strokeWidth="3" strokeLinecap="round" />}
    </g>
  )
}

function Mouth({ mood }: { mood: Mood }) {
  if (mood === 'cheer' || mood === 'happy') return <path d="M52 68q8 12 16 0z" fill="var(--miu-mouth)" stroke="var(--miu-line)" strokeWidth="2.5" strokeLinejoin="round" />
  if (mood === 'talk') return <ellipse className="miu-mouth-talk" cx="60" cy="71" rx="5" ry="4" fill="var(--miu-mouth)" stroke="var(--miu-line)" strokeWidth="2.5" />
  if (mood === 'sad') return <path d="M54 73q6-5 12 0" fill="none" stroke="var(--miu-line)" strokeWidth="2.5" strokeLinecap="round" />
  return <path d="M52 67q4 4 8 0q4 4 8 0" fill="none" stroke="var(--miu-line)" strokeWidth="2.5" strokeLinecap="round" />
}

/** Miu kèm bóng thoại. Dùng ở trang chủ, màn kết quả, trạng thái trống. */
export function MiuSays({ mood, children, size = 96, className = '' }: { mood?: Mood; children: React.ReactNode; size?: number; className?: string }) {
  return (
    <div className={`miu-says ${className}`}>
      <Miu mood={mood} size={size} />
      <div className="bubble-say">{children}</div>
    </div>
  )
}

/** Thanh hiệu: đầu Miu và chữ "Miu". */
export function Brand() {
  return <span className="brand"><Miu head size={30} /><span className="brand-word">Miu</span></span>
}
