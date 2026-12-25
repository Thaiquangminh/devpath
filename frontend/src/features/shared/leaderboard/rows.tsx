import type { Leader } from '@/api/leaderboard'
import { Avatar } from '@/components/ui'

const medals = ['🥇', '🥈', '🥉']

/** Một dòng trên bảng xếp hạng. */
export function LeaderRow({ entry: e }: { entry: Leader }) {
  return (
    <li className={e.isMe ? 'me' : ''}>
      <span className="rank" aria-label={`Hạng ${e.rank}`}>{medals[e.rank - 1] ?? e.rank}</span>
      <Avatar id={e.userId} name={e.displayName} version={e.avatar} size={40} />
      <span className="grow"><b>{e.displayName}{e.isMe && ' (bạn)'}</b><small>{e.tests} bài · đúng {e.accuracy}%</small></span>
      <b className="score-num">{e.points.toLocaleString('vi-VN')}<small> điểm</small></b>
    </li>
  )
}
