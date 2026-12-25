import { json, write } from '@/lib/http'

export const backupApi = {
  url: '/api/backup',
  restore: (data: unknown) => write<{ rows: number }>('/backup', json('POST', data)),
}
