import { useState } from 'react'
import { Link, useLocation } from 'react-router-dom'
import { authApi } from '@/api/auth'
import { toast } from '@/components/effects'
import { Icon } from '@/components/ui'
import { localDate } from '@/lib/http'
import { readOwn, writeOwn } from '@/lib/own'
import { useSession } from '@/lib/session'

const KEY = 'verify-later'

/** Dải nhắc xác minh email, chỉ ở trang chủ và Học hôm nay. Không chặn việc học; bấm "Để sau" thì hôm nay không hiện nữa. */
export function VerifyBanner() {
  const { user, canEmail } = useSession()
  const { pathname } = useLocation()
  const [hidden, setHidden] = useState(() => readOwn(KEY) === localDate())
  const [busy, setBusy] = useState(false)
  if (!canEmail || !user.email || user.emailVerified || hidden || !['/', '/en', '/today'].includes(pathname)) return null
  const resend = async () => {
    setBusy(true)
    try { await authApi.resendVerification(); toast('Đã gửi lại', 'Mở email và bấm nút xác minh.', '✉️') }
    catch (e) { toast('Chưa gửi được', (e as Error).message, '⚠️') }
    finally { setBusy(false) }
  }
  return (
    <div className="verify-banner" role="status">
      <Icon name="mail" />
      <span className="grow">Xác minh <b>{user.email}</b> để lấy lại được mật khẩu khi quên. <Link to="/profile">Sửa email</Link></span>
      <button className="btn ghost" disabled={busy} onClick={resend}>Gửi lại link</button>
      <button className="btn ghost" onClick={() => { writeOwn(KEY, localDate()); setHidden(true) }}>Để sau</button>
    </div>
  )
}
