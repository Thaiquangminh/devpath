import { urls } from './urls'
import { appHeader, get, write } from '@/lib/http'

export interface LibraryTopic { id: string; title: string; status: string; weeks: number; days: number; single: boolean }

export interface UploadResult { topicId: string; title: string; added: number; updated: number; unchanged: number; weeks: number; days: number; existed: boolean }

export const libraryApi = {
  list: () => get<LibraryTopic[]>(urls.library),
  upload: (files: File[], topicId = '') => {
    const form = new FormData()
    files.forEach(f => form.append('files', f))
    if (topicId) form.append('topicId', topicId)
    return write<UploadResult>('/library/upload', { method: 'POST', headers: appHeader, body: form })
  },
  remove: (t: string) => write<void>(`/library/${t}`, { method: 'DELETE', headers: appHeader }),
}
