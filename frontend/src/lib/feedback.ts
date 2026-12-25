import { sfx } from './sound'

/** Sự kiện phát ra mỗi lần người học trả lời một câu (Miu cổ vũ nghe sự kiện này). */
export interface AnswerDetail { correct: boolean }

export const ANSWER_EVENT = 'miu:answer'

/** Gọi sau mỗi câu trả lời: phát âm thanh đúng/sai và báo cho Miu. */
export function answered(correct: boolean) {
  (correct ? sfx.right : sfx.wrong)()
  dispatchEvent(new CustomEvent<AnswerDetail>(ANSWER_EVENT, { detail: { correct } }))
}
