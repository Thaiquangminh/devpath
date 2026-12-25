import { useCallback, useEffect, useState } from 'react'
import { peek } from '@/lib/http'

/** Tải dữ liệu; có sẵn trong bộ nhớ (cacheKey) thì hiện ngay, không nháy khung chờ. */
export function useLoad<T>(fn: () => Promise<T>, deps: unknown[], cacheKey?: string) {
  const id = JSON.stringify(deps)
  const [state, set] = useState<{ id?: string; data?: T; error?: Error }>({})
  const [tick, setTick] = useState(0)
  useEffect(() => {
    let live = true
    fn().then(data => live && set({ id, data }), error => live && set({ id, error }))
    return () => { live = false }
  }, [id, tick]) // eslint-disable-line
  const current = state.id === id ? state : {}
  return {
    data: current.data ?? (cacheKey ? peek<T>(cacheKey) : undefined),
    error: current.error,
    // Giữ dữ liệu cũ trên màn hình tới khi có bản mới, để trang không nháy và danh sách không nhảy về đầu
    reload: useCallback(() => setTick(t => t + 1), []),
  }
}
