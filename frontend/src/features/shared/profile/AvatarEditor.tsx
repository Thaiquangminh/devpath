import { useEffect, useRef, useState } from 'react'
import { type Crop, clampCrop, cropScale, cropSource } from '@/utils/crop'

const VIEW = 260, SIZE = 256, MAX_FILE = 15 * 1024 * 1024

/** Hộp thoại cắt ảnh vuông: kéo để dời, thanh trượt hoặc lăn chuột để phóng. Cắt ngay trong trình duyệt nên chỉ gửi lên ảnh nhỏ. */
export function AvatarEditor({ file, onSave, onClose }: { file: File; onSave: (image: Blob) => Promise<void>; onClose: () => void }) {
  const dialog = useRef<HTMLDialogElement>(null)
  const drag = useRef<{ x: number; y: number } | null>(null)
  const [image, setImage] = useState<HTMLImageElement>()
  const [crop, setCrop] = useState<Crop>({ zoom: 1, x: 0, y: 0 })
  const [error, setError] = useState('')
  const [busy, setBusy] = useState(false)

  useEffect(() => { dialog.current?.showModal() }, [])
  useEffect(() => {
    if (file.size > MAX_FILE) { setError('Ảnh quá lớn (tối đa 15 MB).'); return }
    const url = URL.createObjectURL(file)
    const img = new Image()
    img.onload = () => setImage(img)
    img.onerror = () => setError('Không đọc được ảnh này. Thử ảnh JPEG hoặc PNG.')
    img.src = url
    return () => { img.onload = img.onerror = null; URL.revokeObjectURL(url) }
  }, [file])

  const w = image?.naturalWidth ?? 1, h = image?.naturalHeight ?? 1
  const change = (next: Partial<Crop>) => setCrop(c => clampCrop({ ...c, ...next }, w, h, VIEW))
  const move = (dx: number, dy: number) => setCrop(c => clampCrop({ ...c, x: c.x + dx, y: c.y + dy }, w, h, VIEW))

  async function save() {
    if (!image) return
    setBusy(true); setError('')
    try {
      const canvas = document.createElement('canvas')
      canvas.width = canvas.height = SIZE
      const g = canvas.getContext('2d')!
      g.fillStyle = '#fff'   // ảnh trong suốt: nền trắng, vì JPEG không có trong suốt
      g.fillRect(0, 0, SIZE, SIZE)
      g.imageSmoothingQuality = 'high'
      const s = cropSource(crop, w, h, VIEW)
      g.drawImage(image, s.x, s.y, s.size, s.size, 0, 0, SIZE, SIZE)
      const blob = await new Promise<Blob | null>(done => canvas.toBlob(done, 'image/jpeg', .9))
      if (!blob) throw new Error('Trình duyệt không cắt được ảnh này.')
      await onSave(blob)
    } catch (e) { setError((e as Error).message); setBusy(false) }
  }

  const k = cropScale(w, h, VIEW, crop.zoom)
  return (
    <dialog ref={dialog} className="sheet avatar-editor" onClose={onClose} aria-label="Cắt ảnh đại diện">
      <h2>Ảnh đại diện</h2>
      {image && (
        <>
          <div className="crop" style={{ width: VIEW, height: VIEW }} tabIndex={0} role="group" aria-label="Kéo hoặc dùng phím mũi tên để dời ảnh"
            onPointerDown={e => { e.currentTarget.setPointerCapture(e.pointerId); drag.current = { x: e.clientX, y: e.clientY } }}
            onPointerMove={e => { if (drag.current) { move(e.clientX - drag.current.x, e.clientY - drag.current.y); drag.current = { x: e.clientX, y: e.clientY } } }}
            onPointerUp={() => { drag.current = null }} onPointerCancel={() => { drag.current = null }}
            onWheel={e => change({ zoom: crop.zoom * (e.deltaY < 0 ? 1.08 : 1 / 1.08) })}
            onKeyDown={e => {
              const step = ({ ArrowLeft: [-8, 0], ArrowRight: [8, 0], ArrowUp: [0, -8], ArrowDown: [0, 8] } as Record<string, [number, number]>)[e.key]
              if (step) { e.preventDefault(); move(...step) }
            }}>
            <img src={image.src} alt="" draggable={false} style={{ width: w * k, height: h * k, transform: `translate(-50%,-50%) translate(${crop.x}px,${crop.y}px)` }} />
          </div>
          <label className="crop-zoom">Phóng to<input type="range" min={1} max={4} step={.01} value={crop.zoom} onChange={e => change({ zoom: Number(e.target.value) })} /></label>
        </>
      )}
      {!image && !error && <div className="skeleton" />}
      {error && <p className="callout bad" role="alert">{error}</p>}
      <div className="actions">
        <button className="btn" disabled={!image || busy} onClick={save}>{busy ? 'Đang lưu…' : 'Lưu ảnh'}</button>
        <button className="btn ghost" onClick={() => dialog.current?.close()}>Hủy</button>
      </div>
    </dialog>
  )
}
