/** Thanh độ mạnh mật khẩu (ước lượng đơn giản). */
export function Strength({ password }: { password: string }) {
  if (!password) return <small>Ít nhất 8 ký tự.</small>
  const score = [password.length >= 8, password.length >= 12, /[a-z]/.test(password) && /[A-Z]/.test(password), /\d/.test(password), /[^\w\s]/.test(password)].filter(Boolean).length
  const [label, tone] = password.length < 8 ? ['Quá ngắn', 'bad'] : score <= 2 ? ['Yếu', 'bad'] : score <= 3 ? ['Tạm được', 'mid'] : ['Mạnh', 'good']
  return <span className={`strength ${tone}`}><i style={{ width: `${Math.max(1, score) * 20}%` }} /><small>{label}</small></span>
}
