import { urls } from './urls'
import { get } from '@/lib/http'

export interface NoteItem { topicId: string; topicTitle: string; week: number; day: number; title: string; note: string; bookmarked: boolean; updatedAt: string }

export const notesApi = {
  list: () => get<NoteItem[]>(urls.notes),
}
