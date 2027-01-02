import type { Node } from './topics'
import { urls } from './urls'
import { get } from '@/lib/http'

export interface Recent { topicId: string; topicTitle: string; kind: 'theory' | 'practice' | 'quiz'; ref: string; title: string; at: string }

export interface TopicStats { id: string; title: string; done: number; total: number; lessonsDone: number; lessons: number; averageScore: number; next: Node | null; lastActive: string | null; perWeek: number; finish: string | null }

export interface Stats {
  streak: number; freezes: number; longestStreak: number; today: number; activeDays: number; days: Record<string, number>
  lessonsDone: number; lessons: number; quizzesTaken: number; quizzesPassed: number; averageScore: number
  topics: TopicStats[]; recent: Recent[]; badges: Badge[]
}

export interface Badge { id: string; icon: string; title: string; description: string; earned: boolean; progress: number; target: number }

export const statsApi = {
  get: () => get<Stats>(urls.stats()),
}
