/* Xếp buổi "Học hôm nay": chia đều chỗ cho các nguồn (câu hỏi, thẻ, từ vựng, câu tiếng Anh sai). */

export interface Queue<T> {
  /** Đến hạn ôn, quan trọng trước xếp trước. */
  due: readonly T[]
  /** Chưa ôn lần nào: chỉ dùng khi phần đến hạn không đủ lấp buổi học. */
  fresh?: readonly T[]
}

/** Lấy lần lượt mỗi nguồn một mục cho tới khi đủ `size`; nguồn nào hết thì các nguồn khác bù vào. */
function share<T>(lists: (readonly T[])[], size: number): T[][] {
  const taken = lists.map(() => 0)
  let left = size
  for (let moved = true; left > 0 && moved;) {
    moved = false
    for (let i = 0; i < lists.length && left > 0; i++)
      if (taken[i] < lists[i].length) { taken[i]++; left--; moved = true }
  }
  return lists.map((l, i) => l.slice(0, taken[i]))
}

/** Danh sách mục của buổi học, gom theo nguồn (đỡ phải đổi mạch suy nghĩ liên tục). */
export function planToday<T>(queues: Queue<T>[], size: number): T[] {
  const due = share(queues.map(q => q.due), size)
  const rest = size - due.reduce((n, l) => n + l.length, 0)
  const fresh = share(queues.map(q => q.fresh ?? []), rest)
  return queues.flatMap((_, i) => [...due[i], ...fresh[i]])
}
