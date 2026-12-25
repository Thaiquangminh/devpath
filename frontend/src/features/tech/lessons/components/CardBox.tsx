import { useState } from 'react'
import { aiApi } from '@/api/ai'
import { cardsApi } from '@/api/cards'
import { toast } from '@/components/effects'

export function CardBox({ topic, day, quote, enabled, onDone }: { topic: string; day: number; quote: string; enabled: boolean; onDone: () => void }) {
  const [front, setFront] = useState('')
  const [back, setBack] = useState(quote.slice(0, 2000))
  const [busy, setBusy] = useState(false)
  const [error, setError] = useState('')

  async function draft() {
    setBusy(true); setError('')
    try { const d = await aiApi.draftCard(topic, day, quote); setFront(d.front); setBack(d.back) }
    catch (e) { setError((e as Error).message) }
    finally { setBusy(false) }
  }
  async function save(e: React.FormEvent) {
    e.preventDefault()
    setBusy(true); setError('')
    try { await cardsApi.add(topic, day, front.trim(), back.trim()); toast('Đã thêm thẻ', 'Thẻ có mặt trong mục Thẻ ghi nhớ.', '🗂️'); onDone() }
    catch (err) { setError((err as Error).message); setBusy(false) }
  }
  return (
    <form className="card-form" onSubmit={save}>
      {enabled && <button type="button" className="chip" disabled={busy} onClick={draft}>✨ Để Claude soạn giúp</button>}
      <label>Mặt trước (câu hỏi)<textarea className="input" rows={2} maxLength={500} value={front} onChange={e => setFront(e.target.value)} placeholder="Ví dụ: Trust policy của role trả lời câu hỏi gì?" required /></label>
      <label>Mặt sau (câu trả lời)<textarea className="input" rows={4} maxLength={2000} value={back} onChange={e => setBack(e.target.value)} required /></label>
      {error && <p className="callout bad" role="alert">{error}</p>}
      <div className="actions"><button className="btn" disabled={busy || !front.trim() || !back.trim()}>Lưu thẻ</button></div>
    </form>
  )
}
