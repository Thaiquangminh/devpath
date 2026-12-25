/** Khung cắt ảnh vuông: ảnh phủ kín khung cạnh `view`, phóng thêm `zoom` lần, dịch (x, y) điểm ảnh so với tâm. */
export interface Crop { zoom: number; x: number; y: number }

/** Số điểm trên màn hình ứng với một điểm của ảnh gốc. */
export const cropScale = (w: number, h: number, view: number, zoom: number) => view / Math.min(w, h) * zoom

/** Không cho kéo ảnh hở mép khung. */
export function clampCrop(c: Crop, w: number, h: number, view: number): Crop {
  const zoom = Math.max(1, Math.min(4, c.zoom))
  const k = cropScale(w, h, view, zoom)
  const fit = (v: number, side: number) => { const max = Math.max(0, (side * k - view) / 2); return Math.max(-max, Math.min(max, v)) || 0 }
  return { zoom, x: fit(c.x, w), y: fit(c.y, h) }
}

/** Phần ảnh gốc nằm trong khung, để vẽ ra canvas. */
export function cropSource(c: Crop, w: number, h: number, view: number) {
  const k = cropScale(w, h, view, c.zoom)
  const size = view / k
  return { x: w / 2 - c.x / k - size / 2, y: h / 2 - c.y / k - size / 2, size }
}
