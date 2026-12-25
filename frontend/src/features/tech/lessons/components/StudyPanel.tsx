import { AskBox } from './AskBox'
import { CardBox } from './CardBox'

export type Panel = { kind: 'ask' | 'card'; quote: string } | null

/** Khung trượt (dưới màn hình trên điện thoại, bên phải trên máy tính) để hỏi Claude hoặc soạn thẻ. */
export function StudyPanel({ panel, topic, day, aiEnabled, onClose }: { panel: NonNullable<Panel>; topic: string; day: number; aiEnabled: boolean; onClose: () => void }) {
  return (
    <div className="sheet" role="dialog" aria-label={panel.kind === 'ask' ? 'Hỏi Claude' : 'Tạo thẻ ghi nhớ'}>
      <div className="sheet-head">
        <b>{panel.kind === 'ask' ? 'Hỏi Claude về đoạn này' : 'Tạo thẻ ghi nhớ'}</b>
        <button className="icon-btn" onClick={onClose} aria-label="Đóng">✕</button>
      </div>
      <blockquote className="sheet-quote">{panel.quote.length > 280 ? `${panel.quote.slice(0, 280)}…` : panel.quote}</blockquote>
      {panel.kind === 'ask' ? <AskBox topic={topic} day={day} quote={panel.quote} enabled={aiEnabled} /> : <CardBox topic={topic} day={day} quote={panel.quote} enabled={aiEnabled} onDone={onClose} />}
    </div>
  )
}
