import { useEffect, useRef } from 'react'

export const shortcuts: [string, string][] = [
  ['Ctrl K  hoặc  /', 'Tìm kiếm, bảng lệnh'],
  ['?', 'Xem bảng phím tắt này'],
  ['g h · g o · g s · g n · g l', 'Về trang chủ · Học hôm nay · Thống kê · Ghi chú · Thêm bài học'],
  ['d', 'Đổi giao diện sáng/tối'],
  ['←  →', 'Bài trước · bài tiếp theo (trong trang bài học)'],
  ['t', 'Chuyển Lý thuyết / Thực hành'],
  ['x', 'Tick xong phần đang xem'],
  ['b', 'Đánh dấu bài để xem lại'],
  ['1 – 4', 'Chọn đáp án khi làm test'],
  ['Enter', 'Câu tiếp theo / nộp bài khi làm test'],
]

export function ShortcutHelp({ open, onClose }: { open: boolean; onClose: () => void }) {
  const ref = useRef<HTMLDialogElement>(null)
  useEffect(() => {
    const d = ref.current!
    if (open && !d.open) d.showModal()
    if (!open && d.open) d.close()
  }, [open])
  return (
    <dialog ref={ref} className="sheet" onClose={onClose} onClick={e => e.target === ref.current && onClose()}>
      <h2>Phím tắt</h2>
      <table className="keys"><tbody>{shortcuts.map(([k, v]) => <tr key={k}><th><kbd>{k}</kbd></th><td>{v}</td></tr>)}</tbody></table>
      <button className="btn" onClick={onClose}>Đóng</button>
    </dialog>
  )
}
