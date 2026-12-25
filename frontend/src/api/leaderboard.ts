import { send } from '@/lib/http'

export type Period = 'week' | 'month' | 'all'
export type BoardSubject = 'all' | 'tech' | 'english'

export interface Leader { rank: number; userId: number; displayName: string; avatar: number; points: number; tests: number; accuracy: number; isMe: boolean }

export interface Leaderboard { endsAt: string | null; players: number; entries: Leader[]; me: Leader | null; previous: Leader[] }

export const leaderboardApi = {
  get: (period: Period, subject: BoardSubject) => send<Leaderboard>(`/leaderboard?period=${period}&subject=${subject}&offset=${new Date().getTimezoneOffset()}`, {}),
}
