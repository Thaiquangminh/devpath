import { Miu, type Mood } from '@/components/miu'

/** Trạng thái trống hoặc lỗi: Miu kèm lời nhắn và việc nên làm tiếp. */
export function Empty({ mood = 'think', title, children }: { mood?: Mood; title?: string; children?: React.ReactNode }) {
  return (
    <div className="card empty empty-miu">
      <Miu mood={mood} size={92} />
      <div>{title && <h3>{title}</h3>}{children}</div>
    </div>
  )
}
