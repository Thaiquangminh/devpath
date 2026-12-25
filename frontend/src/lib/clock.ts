/** Số giây thành "phút:giây", từ một giờ trở lên thành "giờ:phút:giây". Số âm coi như 0. */
export function clock(seconds: number) {
  const s = Math.max(0, Math.round(seconds))
  const two = (n: number) => String(n).padStart(2, '0')
  const h = Math.floor(s / 3600), m = Math.floor((s % 3600) / 60)
  return h ? `${h}:${two(m)}:${two(s % 60)}` : `${m}:${two(s % 60)}`
}
