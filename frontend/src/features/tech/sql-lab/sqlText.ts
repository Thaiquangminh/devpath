export interface Statement { text: string; start: number; end: number }

/** Vị trí ngay sau đoạn chuỗi, tên trong ngoặc kép, chú thích hoặc khối `$$` bắt đầu tại `i`; trả về `i` nếu ở đó là chữ thường. */
function skip(sql: string, i: number): number {
  const c = sql[i], two = sql.slice(i, i + 2)
  if (two === '--') { const e = sql.indexOf('\n', i); return e < 0 ? sql.length : e }
  if (two === '/*') {   // PostgreSQL cho lồng chú thích
    let depth = 0
    for (let k = i; k < sql.length; k++) {
      if (sql.startsWith('/*', k)) { depth++; k++ }
      else if (sql.startsWith('*/', k)) { k++; if (!--depth) return k + 1 }
    }
    return sql.length
  }
  if (c === "'" || c === '"') {
    const escapes = c === "'" && /(^|[^\w$])[eE]$/.test(sql.slice(Math.max(0, i - 2), i))
    for (let k = i + 1; k < sql.length; k++) {
      if (escapes && sql[k] === '\\') k++
      else if (sql[k] === c) { if (sql[k + 1] !== c) return k + 1; k++ }
    }
    return sql.length
  }
  if (c === '$' && !/[\w$]/.test(sql[i - 1] ?? '')) {
    const tag = /^\$([A-Za-z_]\w*)?\$/.exec(sql.slice(i, i + 64))?.[0]
    if (tag) { const e = sql.indexOf(tag, i + tag.length); return e < 0 ? sql.length : e + tag.length }
  }
  return i
}

/** Tách file SQL thành từng câu (theo dấu `;` nằm ngoài chuỗi và chú thích). Bỏ các đoạn chỉ có chú thích. */
export function splitSql(sql: string): Statement[] {
  const found: Statement[] = []
  let start = -1, i = 0   // start: chữ đầu tiên của câu, không tính chú thích đứng trước
  const push = (end: number) => { if (start >= 0) found.push({ text: sql.slice(start, end).trimEnd(), start, end }); start = -1 }
  while (i < sql.length) {
    const next = skip(sql, i)
    if (next > i) {
      if (start < 0 && !/^(--|\/\*)/.test(sql.slice(i, i + 2))) start = i
      i = next
    } else {
      if (sql[i] === ';') push(i + 1)
      else if (start < 0 && !/\s/.test(sql[i])) start = i
      i++
    }
  }
  push(sql.length)
  return found
}

/** Câu tại con trỏ; con trỏ ở khoảng trống hay chú thích thì lấy câu ngay trước nếu cùng dòng, không thì câu kế tiếp. */
export function statementAt(sql: string, caret: number): Statement | undefined {
  const all = splitSql(sql)
  return all.find(s => s.start <= caret && caret <= s.end)
    ?? all.find(s => s.end < caret && !sql.slice(s.end, caret).includes('\n'))
    ?? all.find(s => s.start > caret) ?? all[all.length - 1]
}
