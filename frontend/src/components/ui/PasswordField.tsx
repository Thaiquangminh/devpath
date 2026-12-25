import { useState } from 'react'
import { Icon } from './Icon'
import { Strength } from './Strength'

interface Props {
  label: string
  value: string
  onChange: (value: string) => void
  /** Mật khẩu mới: gợi ý trình duyệt tạo mật khẩu và hiện độ mạnh (trừ khi `quiet`). */
  fresh?: boolean
  quiet?: boolean
  autoFocus?: boolean
}

/** Ô mật khẩu: nút hiện/ẩn nằm trong ô, báo khi đang bật Caps Lock. */
export function PasswordField({ label, value, onChange, fresh, quiet, autoFocus }: Props) {
  const [show, setShow] = useState(false)
  const [caps, setCaps] = useState(false)
  const check = (e: React.KeyboardEvent) => setCaps(e.getModifierState?.('CapsLock') ?? false)
  return (
    <div className="field">
      <label className="field">{label}
        <span className="pw">
          <input className="input" type={show ? 'text' : 'password'} value={value} onChange={e => onChange(e.target.value)} required autoFocus={autoFocus}
            autoComplete={fresh ? 'new-password' : 'current-password'} autoCapitalize="none" spellCheck={false} onKeyDown={check} onKeyUp={check} onBlur={() => setCaps(false)} />
        </span>
      </label>
      <button type="button" className="icon-btn pw-eye" onClick={() => setShow(!show)} aria-pressed={show} aria-label={show ? 'Ẩn mật khẩu' : 'Hiện mật khẩu'} title={show ? 'Ẩn mật khẩu' : 'Hiện mật khẩu'}>
        <Icon name={show ? 'eyeOff' : 'eye'} />
      </button>
      {caps && <small className="caps" role="status">Đang bật Caps Lock</small>}
      {fresh && !quiet && <Strength password={value} />}
    </div>
  )
}
