import { json, send } from '@/lib/http'

export interface Comment { id: number; author: string; body: string; createdAt: string; mine: boolean; canDelete: boolean; authorId: number; authorAvatar: number }

export const commentsApi = {
  list: (t: string, d: number) => send<Comment[]>(`/topics/${t}/days/${d}/comments`, {}),
  add: (t: string, d: number, body: string) => send<Comment>(`/topics/${t}/days/${d}/comments`, json('POST', { body })),
  remove: (id: number) => send<void>(`/comments/${id}`, json('DELETE')),
}
