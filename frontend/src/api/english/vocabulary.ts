import { json, localDate, send } from '@/lib/http'

/* API phần Tiếng Anh (`/api/english`). */

export interface Vocab { id: number; word: string; pos: string; meaning: string; example: string; source: string; box: number | null; due: string; createdAt: string }

export interface DeckSummary { id: string; title: string; level: string; description: string; group: string; words: number; added: number }

export interface Deck { id: string; title: string; level: string; description: string; group: string; words: { word: string; pos: string; meaning: string; example: string; added: boolean }[] }

export interface Define { word: string; pos: string; meaning: string; example: string }

export interface DeckHit { word: string; pos: string; meaning: string; example: string; added: boolean; deck: string }

export const vocabularyApi = {
  search: (q: string) => send<DeckHit[]>(`/english/decks/search?q=${encodeURIComponent(q)}`, {}),
  list: () => send<{ words: Vocab[]; due: number }>(`/english/vocab?today=${localDate()}`, {}),
  add: (w: { word: string; pos?: string; meaning: string; example?: string; source?: string }) => send<Vocab | undefined>('/english/vocab', json('POST', { ...w, today: localDate() })),
  review: (id: number, correct: boolean) => send<{ box: number; due: string }>(`/english/vocab/${id}/review`, json('POST', { correct, today: localDate() })),
  remove: (id: number) => send<void>(`/english/vocab/${id}`, json('DELETE')),
  decks: () => send<DeckSummary[]>('/english/decks', {}),
  deck: (id: string) => send<Deck>(`/english/decks/${id}`, {}),
  addDeck: (id: string) => send<{ added: number }>(`/english/decks/${id}/add`, json('POST', { today: localDate() })),
  define: (word: string, context = '') => send<Define>('/english/define', json('POST', { word, context })),
  log: (kind: 'vocab-quiz', score: number) => send<void>('/english/log', json('POST', { kind, score })),
}
