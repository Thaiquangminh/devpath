import { json, localDate, send } from '@/lib/http'

export interface CardItem { id: number; topicId: string; topicTitle: string; day: number; front: string; back: string; box: number | null; due: string; createdAt: string }

export interface CardList { cards: CardItem[]; due: number }

export const cardsApi = {
  list: () => send<CardList>(`/cards?today=${localDate()}`, {}),
  summary: () => send<{ due: number; total: number }>(`/cards/summary?today=${localDate()}`, {}),
  add: (topicId: string, day: number, front: string, back: string) => send<CardItem>('/cards', json('POST', { topicId, day, front, back, today: localDate() })),
  review: (id: number, correct: boolean) => send<{ box: number; due: string }>(`/cards/${id}/review`, json('POST', { correct, today: localDate() })),
  remove: (id: number) => send<void>(`/cards/${id}`, json('DELETE')),
}
