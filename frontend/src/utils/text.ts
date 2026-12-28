/** Bỏ dấu từng ký tự, giữ nguyên độ dài (để tô chỗ khớp trên chuỗi gốc). Giống TextSearch.Fold ở server. */
export const fold = (s: string) => s.split('').map(c => c === 'đ' || c === 'Đ' ? 'd' : (c.normalize('NFD')[0] ?? c).toLowerCase()[0] ?? c).join('')

/** Chữ cái đầu của hai từ cuối trong tên, viết hoa: "Trần Văn An" → "VA". */
export const initials = (name: string) => name.trim().split(/\s+/).map(w => [...w][0] ?? '').slice(-2).join('').toUpperCase()

// Từ giữ nguyên chữ hoa (viết tắt, từ khóa SQL) và tên riêng khi hạ chữ một tiêu đề viết in hoa toàn bộ
const keepUpper = new Set(('ABAC ACM ADR AMI API AWS CAP CDC CDK CDN CI CIDR CORS COUNT CPU CQRS CSRF CTE DAU DI DISTINCT DTO EF ELT ETL HAVING HSTS HTTP IAM ID IDOR IP JOIN JSONB LEFT LVM MCP MSK MTU NAT NOT NULL ' +
  'OLAP OLTP QUIC RBAC RED REST RPO RTO SLA SLI SLO SNS SPOF SQL SSE STRIDE TTL URL VPC VPN WAF WHERE XSS').split(' '))
const properNames: Record<string, string> = Object.fromEntries(['ASP', 'Core', 'CatHub', 'Dapper', 'Docker', 'HybridCache', 'PostgreSQL', 'README', 'Redis', 'NET', 'EFS'].map(w => [w.toUpperCase(), w]))

/** "HTTP LÀ GÌ" → "HTTP là gì". Tiêu đề đã viết thường thì giữ nguyên. */
export function calmHeading(title: string) {
  const letters = [...title].filter(c => c.toLowerCase() !== c.toUpperCase())
  if (letters.filter(c => c === c.toUpperCase()).length <= letters.length * 0.7) return title
  const calm = title.replace(/[\p{L}\p{N}]+/gu, word =>
    word !== word.toUpperCase() || keepUpper.has(word) ? word : properNames[word] ?? word.toLowerCase())
  return calm.replace(/\p{L}/u, c => c.toUpperCase())
}

/** Tách một dòng thành chữ thường, `code` và **đậm**. Dấu lẻ đôi giữ nguyên. */
export const inlineParts = (text: string) => text.split(/(`[^`]+`|\*\*[^*`]+\*\*)/).filter(Boolean).map(part =>
  /^`[^`]+`$/.test(part) ? { kind: 'code', text: part.slice(1, -1) }
    : /^\*\*[^*`]+\*\*$/.test(part) ? { kind: 'bold', text: part.slice(2, -2) } : { kind: 'text', text: part })
