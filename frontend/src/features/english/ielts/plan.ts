/* Kế hoạch ôn IELTS theo ngày thi: mỗi ngày một việc chính, rải đều bốn kỹ năng. Hàm thuần, có test. */

export interface PlanTest { id: string; title: string; drills: { mode: string; kind: string; questions: number }[] }

export interface PlanDone { testId: string; mode: string; createdAt: string; score: number; total: number }

export interface PlanTask { title: string; note: string; to: string; done: boolean }

/** Số ngày từ hôm nay đến ngày thi (chuỗi yyyy-mm-dd); null khi chưa đặt hoặc đã qua. */
export function daysLeft(exam: string, today: Date): number | null {
  const m = /^(\d{4})-(\d{2})-(\d{2})$/.exec(exam)
  if (!m) return null
  const days = Math.round((Date.UTC(+m[1], +m[2] - 1, +m[3]) - Date.UTC(today.getFullYear(), today.getMonth(), today.getDate())) / 864e5)
  return days >= 0 ? days : null
}

/** Dạng câu đang yếu nhất qua các lượt luyện theo dạng (tỉ lệ đúng thấp nhất); chưa luyện lần nào thì null. */
export function weakestKind(history: PlanDone[]): string | null {
  const sum = new Map<string, [number, number]>()
  for (const h of history) {
    const kind = h.mode.split('-')[1]
    if (!kind) continue
    const [r, t] = sum.get(kind) ?? [0, 0]
    sum.set(kind, [r + h.score, t + h.total])
  }
  return [...sum].sort((a, b) => a[1][0] / a[1][1] - b[1][0] / b[1][1])[0]?.[0] ?? null
}

/** Lượt tiếp theo chưa làm; làm hết rồi thì quay lại lượt làm lâu nhất. */
export function nextUp(options: { testId: string; mode: string }[], history: PlanDone[]) {
  const last = (o: { testId: string; mode: string }) => history.filter(h => h.testId === o.testId && h.mode === o.mode).reduce((m, h) => h.createdAt > m ? h.createdAt : m, '')
  return [...options].sort((a, b) => last(a).localeCompare(last(b)))[0]
}

type Focus = 'listening' | 'reading' | 'writing' | 'speaking' | 'drill' | 'mock' | 'review'

// Chủ nhật đến thứ Bảy. Gần ngày thi (14 ngày cuối) thì tăng số buổi thi trọn phần.
const WEEK: Focus[] = ['review', 'listening', 'reading', 'writing', 'speaking', 'drill', 'mock']
const LAST_WEEKS: Focus[] = ['review', 'mock', 'writing', 'mock', 'speaking', 'drill', 'mock']

export function planFor(today: Date, exam: string, tests: PlanTest[], history: PlanDone[]): PlanTask[] {
  const left = daysLeft(exam, today)
  if (left === null || !tests.length) return []
  const day = today.getDay()
  const doneToday = (testId: string, mode: string) => history.some(h => h.testId === testId && h.mode === mode && new Date(h.createdAt).toDateString() === today.toDateString())
  const pick = (modes: (t: PlanTest) => string[]) => nextUp(tests.flatMap(t => modes(t).map(mode => ({ testId: t.id, mode }))), history.filter(h => new Date(h.createdAt).toDateString() !== today.toDateString()))
  const titleOf = (id: string) => tests.find(t => t.id === id)!.title
  const exercise = (title: string, modes: (t: PlanTest) => string[]): PlanTask[] => {
    const o = pick(modes)
    return o ? [{ title, note: titleOf(o.testId), to: `/en/ielts/${o.testId}/${o.mode}`, done: doneToday(o.testId, o.mode) }] : []
  }
  const paper = (title: string, page: 'writing' | 'speaking'): PlanTask => {
    const t = tests[Math.floor(Math.max(0, left) / 7) % tests.length]
    return { title, note: t.title, to: `/en/ielts/${t.id}/${page}`, done: false }
  }
  const words: PlanTask = { title: 'Ôn từ vựng và câu từng sai', note: '10–15 phút, làm mỗi ngày', to: '/today', done: false }
  if (left === 0) return [{ ...words, title: 'Hôm nay thi: ôn nhẹ, đừng làm đề mới' }]
  const focus = (left <= 14 ? LAST_WEEKS : WEEK)[day]
  const weak = weakestKind(history)
  const main: Record<Focus, () => PlanTask[]> = {
    listening: () => exercise('Luyện một phần Listening', () => ['l1', 'l2', 'l3', 'l4']),
    reading: () => exercise('Luyện một bài Reading', () => ['r1', 'r2', 'r3']),
    writing: () => [paper('Viết một bài Writing rồi sửa theo nhận xét', 'writing')],
    speaking: () => [paper('Luyện Speaking cả 3 phần', 'speaking')],
    drill: () => exercise('Luyện dạng câu đang yếu', t => t.drills.filter(d => !weak || d.kind === weak).map(d => d.mode)),
    mock: () => exercise('Thi trọn một phần có bấm giờ', () => [left % 2 ? 'listening' : 'reading']),
    review: () => [],
  }
  return [...main[focus](), words]
}
