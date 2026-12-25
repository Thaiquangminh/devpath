/** Ô số liệu nhỏ: chuỗi ngày, mục tiêu hôm nay... */
export const Tile = ({ label, value, sub, children, tone }: { label: string; value: React.ReactNode; sub?: React.ReactNode; children?: React.ReactNode; tone?: string }) => (
  <div className={`tile ${tone ?? ''}`}><small>{label}</small><b>{value}</b>{sub && <span className="muted small">{sub}</span>}{children}</div>
)
