/** Mảng kỹ năng của một senior developer và các khóa thuộc mảng đó (mã khóa = tên thư mục trong content/). */
export const areas = [
  { id: 'base', name: 'Nền tảng', topics: ['he-dieu-hanh-linux', 'mang-may-tinh', 'thuat-toan-phong-van'] },
  { id: 'dotnet', name: 'C# và .NET', topics: ['dotnet-chuyen-sau', 'csharp-thiet-ke-va-refactoring', 'phong-van-backend-dotnet'] },
  { id: 'data', name: 'Dữ liệu', topics: ['co-so-du-lieu-chuyen-sau', 'du-lieu-va-ai'] },
  { id: 'design', name: 'Kiến trúc', topics: ['lo-trinh-6-thang', 'thiet-ke-he-thong', 'he-phan-tan-thuc-hanh', 'ddd-modular-monolith', 'thiet-ke-api-va-tich-hop'] },
  { id: 'ops', name: 'Vận hành', topics: ['devops-thuc-hanh', 'aws-chuyen-sau'] },
  { id: 'quality', name: 'Chất lượng', topics: ['kiem-thu-phan-mem', 'bao-mat-co-ban', 'design-doc-va-dan-dat-ky-thuat'] },
]

const levels: [from: number, name: string][] = [[0, 'Tân binh'], [0.1, 'Junior'], [0.35, 'Middle'], [0.65, 'Senior'], [0.95, 'Senior vững']]

interface Topic { id: string; done: number; total: number }

/** Tiến độ từng mảng (0–1), tính theo số bài đã xong trên tổng số bài của các khóa đang có. */
export function skillsOf<T extends Topic>(topics: T[]) {
  return areas.map(a => {
    const own = a.topics.flatMap(id => topics.filter(t => t.id === id))
    const total = own.reduce((n, t) => n + t.total, 0)
    return { id: a.id, name: a.name, topics: own, value: total ? own.reduce((n, t) => n + t.done, 0) / total : 0 }
  }).filter(a => a.topics.length > 0)
}

/** Cấp độ theo trung bình các mảng, để học lệch một mảng không lên được cấp cao. */
export function levelOf(values: number[]) {
  const score = values.length ? values.reduce((a, b) => a + b, 0) / values.length : 0
  const i = levels.filter(([from]) => score >= from).length - 1
  const next = levels[i + 1]
  return { score, name: levels[i][1], next: next?.[1], toNext: next ? next[0] - score : 0 }
}
