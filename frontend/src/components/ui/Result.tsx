import { useEffect } from 'react'
import { confetti } from '@/components/effects'
import { Miu } from '@/components/miu'
import { sfx } from '@/lib/sound'

/**
 * Màn kết quả có Miu: đạt thì Miu nhảy mừng (và bắn pháo giấy), gần đạt thì vui, thấp thì Miu buồn động viên.
 * `tone` theo tỉ lệ đúng; dùng `toneOf(score, total)` nếu không có luật riêng.
 */
export function Result({ tone, children, celebrate = true }: { tone: Tone; children: React.ReactNode; celebrate?: boolean }) {
  useEffect(() => { if (tone === 'pass' && celebrate) { confetti(70); sfx.done() } }, [tone, celebrate])
  return (
    <div className={`score miu-score ${tone}`} role="status">
      <Miu mood={tone === 'pass' ? 'cheer' : tone === 'mid' ? 'happy' : 'sad'} size={104} className="miu-enter" />
      <div>{children}</div>
    </div>
  )
}

export type Tone = 'pass' | 'mid' | 'fail'

export const toneOf = (score: number, total: number, pass = 0.8): Tone => !total ? 'fail' : score / total >= pass ? 'pass' : score / total >= 0.5 ? 'mid' : 'fail'
