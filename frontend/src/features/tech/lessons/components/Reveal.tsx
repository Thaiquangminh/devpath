import { useState } from 'react'

export function Reveal({ label, children }: { label: string; children: React.ReactNode }) {
  const [open, setOpen] = useState(false)
  return (
    <div>
      <button className="btn ghost" onClick={() => setOpen(!open)} aria-expanded={open}>{open ? 'Ẩn' : 'Xem'} {label}</button>
      {open && <div className="answer fade">{children}</div>}
    </div>
  )
}
