import type { ChoiceItem, DrillItem } from './Drill'
import { type CardItem, cardsApi } from '@/api/cards'
import { type EnglishMistake, englishMistakesApi } from '@/api/english/mistakes'
import { type Vocab, vocabularyApi } from '@/api/english/vocabulary'
import { quizzesApi, type ReviewQuestion } from '@/api/quizzes'
import { script, Stimulus } from '@/features/english/toeic'
import { usePrefs } from '@/lib/prefs'
import { speak, speakLines } from '@/lib/voice'
import { shuffle } from '@/utils/random'

/* Đổi từng loại nội dung cần ôn thành mục của Drill. */

/** Xáo đáp án, trả về các lựa chọn mới và vị trí đáp án đúng. */
function mix(options: string[], correct: number): Pick<ChoiceItem, 'options' | 'correct'> {
  const order = shuffle(options.map((_, i) => i))
  return { options: order.map(i => options[i]), correct: order.indexOf(correct) }
}

export const fromReview = (topic: { topicId: string; title: string }, q: ReviewQuestion): DrillItem => ({
  kind: 'choice', key: `q:${topic.topicId}:${q.id}`, label: `${topic.title}, tuần ${q.week}`, text: q.text, body: q.body, explain: q.explain, ...mix(q.options, q.correct),
  save: ok => quizzesApi.answerReview(topic.topicId, q.id, ok),
})

export const fromCard = (c: CardItem): DrillItem => ({
  kind: 'flash', key: `c:${c.id}`, label: `Thẻ ghi nhớ: ${c.topicTitle}${c.day > 0 ? `, ngày ${c.day}` : ''}`, front: c.front, back: c.back,
  save: ok => cardsApi.review(c.id, ok),
})

export const fromWord = (w: Vocab): DrillItem => ({
  kind: 'flash', key: `w:${w.id}`, label: 'Từ vựng', front: w.word, note: w.pos, back: w.meaning, example: w.example, play: () => { void speak(w.word) }, autoPlay: true,
  save: ok => vocabularyApi.review(w.id, ok),
})

export function fromMistake(m: EnglishMistake, rate = 1): DrillItem {
  const base = {
    key: `m:${m.source}:${m.ref}`, label: `${m.title}, đã sai ${m.wrongCount} lần`, explain: m.explain,
    save: (ok: boolean) => englishMistakesApi.review(m.source, m.ref, ok),
  }
  const { audio, passage, toeic: g } = m
  if (m.type === 'gap') return { ...base, kind: 'gap', text: m.text, answers: m.answers ?? [], ...(audio ? { play: () => { void speak(audio) }, autoPlay: true } : {}) }
  if (!g) return {
    ...base, kind: 'choice', text: m.text, ...mix(m.options!, m.correct!),
    ...(passage ? { extra: () => <div className="passage-box">{passage}</div> } : {}),
  }
  // Câu TOEIC giữ nguyên thứ tự đáp án: Part 1–2 đọc to theo A B C, và lời giải thích có thể nhắc tới chữ cái
  const text = g.part === 1 ? 'Chọn câu mô tả đúng nhất bức ảnh.' : g.part === 2 ? 'Chọn câu đáp phù hợp nhất.' : m.text || `Chọn từ, cụm từ hoặc câu điền vào chỗ trống ${g.questions[0].num}.`
  return {
    ...base, kind: 'choice', text, options: m.options!, correct: m.correct!, hideOptions: g.part <= 2,
    extra: done => <Stimulus g={g} review={done} active={g.questions[0].num} />,
    ...(g.part <= 4 ? { play: () => { void speakLines(script(g), 0.92 * rate) } } : {}),
  }
}

/** `fromMistake` theo tốc độ nghe người học đã chọn trong Cài đặt. */
export function useFromMistake() {
  const { toeicRate } = usePrefs()
  return (m: EnglishMistake) => fromMistake(m, toeicRate)
}
