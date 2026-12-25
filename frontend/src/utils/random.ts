/** Xáo trộn đều (Fisher–Yates), trả mảng mới. Đừng dùng sort(() => Math.random() - .5): lệch và mỗi trình duyệt một kiểu. */
export function shuffle<T>(list: readonly T[], random: () => number = Math.random): T[] {
  const a = [...list]
  for (let i = a.length - 1; i > 0; i--) { const j = Math.floor(random() * (i + 1)); [a[i], a[j]] = [a[j], a[i]] }
  return a
}
