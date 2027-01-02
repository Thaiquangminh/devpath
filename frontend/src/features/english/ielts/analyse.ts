import type { IeltsGroup } from '@/api/english/ielts'

export type Kind = 'tfng' | 'matching' | 'choice' | 'gap'

/** Tên dạng câu và cách luyện khi yếu dạng đó. */
export const KINDS: Record<Kind, { name: string; tip: string }> = {
  tfng: { name: 'True/False, Yes/No, Not Given', tip: 'Tìm đúng câu trong bài trước. Bài nói ngược lại mới là FALSE; bài không nói tới thì là NOT GIVEN, đừng suy từ hiểu biết riêng.' },
  matching: { name: 'Nối tiêu đề, nối thông tin', tip: 'Tóm mỗi đoạn bằng vài từ của bạn rồi mới nhìn danh sách. Một chi tiết trùng từ chưa phải ý chính.' },
  choice: { name: 'Trắc nghiệm', tip: 'Loại từng phương án và nói được vì sao sai. Phương án nhắc lại nguyên văn trong bài hay là bẫy.' },
  gap: { name: 'Điền từ', tip: 'Đoán loại từ trước khi tìm, chép đúng từ trong bài, đếm giới hạn số từ và kiểm tra số ít, số nhiều.' },
}

export function kindOf(group: IeltsGroup, num: number): Kind {
  if (group.questions.find(q => q.num === num)?.options) return 'choice'
  if (!group.options) return 'gap'
  return group.options.includes('NOT GIVEN') ? 'tfng' : 'matching'
}
