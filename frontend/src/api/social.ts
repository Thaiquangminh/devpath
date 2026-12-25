import { forget, get, json, send } from '@/lib/http'

export interface Person {
  id: number; displayName: string; bio: string; avatar: number
  following: boolean; followsMe: boolean; blocked: boolean; canMessage: boolean; online: boolean; followers: number
}

export interface ChatMessage { id: number; from: number; to: number; body: string; createdAt: string; readAt: string | null }

export interface Chat { peerId: number; peerName: string; peerAvatar: number; online: boolean; last: ChatMessage; unread: number }

export type PeopleTab = 'discover' | 'following' | 'followers' | 'blocked'

export const chatsUrl = '/chats'

export const peopleApi = {
  list: (tab: PeopleTab, q = '') => send<Person[]>(tab === 'discover' ? `/people?q=${encodeURIComponent(q)}` : `/people/${tab}`, {}),
  get: (id: number) => send<Person>(`/people/${id}`, {}),
  follow: (id: number, on: boolean) => send<Person>(`/people/${id}/follow`, json(on ? 'PUT' : 'DELETE')),
  block: (id: number, on: boolean) => send<Person>(`/people/${id}/block`, json(on ? 'PUT' : 'DELETE')),
}

export const chatsApi = {
  /** Luôn hỏi server, nhưng nhớ kết quả để mở cuộc trò chuyện khác thì danh sách hiện ngay. */
  list: () => { forget(chatsUrl); return get<Chat[]>(chatsUrl) },
  unread: () => send<{ unread: number }>('/chats/unread', {}),
  messages: (peer: number, at: { before?: number; after?: number } = {}) =>
    send<ChatMessage[]>(`/chats/${peer}/messages${at.before ? `?before=${at.before}` : at.after ? `?after=${at.after}` : ''}`, {}),
  send: (peer: number, body: string) => send<ChatMessage>(`/chats/${peer}/messages`, json('POST', { body })),
  read: (peer: number, upTo: number) => send<void>(`/chats/${peer}/read`, json('PUT', { upTo })),
  typing: (peer: number) => send<void>(`/chats/${peer}/typing`, json('POST')),
}
