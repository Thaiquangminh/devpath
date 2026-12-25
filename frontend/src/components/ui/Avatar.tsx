import { useState } from 'react'
import { initials } from '@/utils/text'

/** Ảnh đại diện; chưa có ảnh (version 0) hoặc ảnh lỗi thì hiện chữ cái đầu của tên. */
export function Avatar({ id, name, version, size = 40 }: { id: number; name: string; version: number; size?: number }) {
  const [broken, setBroken] = useState(0)
  return (
    <span className="avatar round" style={{ width: size, height: size, fontSize: Math.round(size * .38) }} aria-hidden>
      {version && broken !== version
        ? <img src={`/api/users/${id}/avatar?v=${version}`} alt="" width={size} height={size} loading="lazy" onError={() => setBroken(version)} />
        : initials(name)}
    </span>
  )
}
