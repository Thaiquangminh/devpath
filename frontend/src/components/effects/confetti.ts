/* ===== Pháo giấy ===== */
const colors = ['#6d4aff', '#ffb21e', '#17a865', '#ec3f55', '#1f9ff0', '#ff9f45']

/** Bắn pháo giấy bằng một canvas phủ toàn màn hình, tự gỡ sau ~2,5 giây. Tôn trọng "giảm chuyển động" của hệ điều hành. */
export function confetti(count = 90) {
  if (matchMedia('(prefers-reduced-motion: reduce)').matches) return
  const canvas = document.createElement('canvas')
  canvas.setAttribute('aria-hidden', 'true')
  canvas.style.cssText = 'position:fixed;inset:0;width:100%;height:100%;pointer-events:none;z-index:100'
  const dpr = devicePixelRatio || 1
  canvas.width = innerWidth * dpr; canvas.height = innerHeight * dpr
  document.body.append(canvas)
  const ctx = canvas.getContext('2d')!
  ctx.scale(dpr, dpr)
  const pieces = Array.from({ length: count }, () => ({
    x: innerWidth / 2 + (Math.random() - .5) * 200, y: innerHeight * 0.45,
    vx: (Math.random() - .5) * 16, vy: -Math.random() * 15 - 5,
    size: 6 + Math.random() * 6, rot: Math.random() * 6, vr: (Math.random() - .5) * .4,
    color: colors[Math.floor(Math.random() * colors.length)],
  }))
  const start = performance.now()
  const frame = (now: number) => {
    const t = now - start
    ctx.clearRect(0, 0, innerWidth, innerHeight)
    for (const p of pieces) {
      p.vy += .45; p.vx *= .99; p.x += p.vx; p.y += p.vy; p.rot += p.vr
      ctx.save(); ctx.translate(p.x, p.y); ctx.rotate(p.rot)
      ctx.globalAlpha = Math.max(0, 1 - t / 2500)
      ctx.fillStyle = p.color; ctx.fillRect(-p.size / 2, -p.size / 4, p.size, p.size / 2)
      ctx.restore()
    }
    if (t < 2500) requestAnimationFrame(frame); else canvas.remove()
  }
  requestAnimationFrame(frame)
}
