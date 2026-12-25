/** Bỏ dấu từng ký tự, giữ nguyên độ dài (để tô chỗ khớp trên chuỗi gốc). Giống TextSearch.Fold ở server. */
export const fold = (s: string) => s.split('').map(c => c === 'đ' || c === 'Đ' ? 'd' : (c.normalize('NFD')[0] ?? c).toLowerCase()[0] ?? c).join('')

/** Chữ cái đầu của hai từ cuối trong tên, viết hoa: "Trần Văn An" → "VA". */
export const initials = (name: string) => name.trim().split(/\s+/).map(w => [...w][0] ?? '').slice(-2).join('').toUpperCase()
