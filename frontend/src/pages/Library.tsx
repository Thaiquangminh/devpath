import { useState } from 'react'
import { Link } from 'react-router-dom'
import { api, urls, type LibraryTopic, type UploadResult } from '../api'
import { useSession } from '../auth'
import sample from '../bai-hoc-mau.md?raw'
import { Failed, Loading, Page, useLoad, useTitle } from '../ui'

const tooBig = (files: File[]) => files.reduce((sum, f) => sum + f.size, 0) > 19 * 1024 * 1024

function downloadSample() {
  const a = document.createElement('a')
  a.href = URL.createObjectURL(new Blob([sample], { type: 'text/markdown' }))
  a.download = 'bai-hoc-mau.md'
  a.click(); URL.revokeObjectURL(a.href)
}

export default function Library() {
  useTitle('Bài học')
  const { user } = useSession()
  const { data, error, reload } = useLoad(api.library, [], urls.library)
  const [mode, setMode] = useState<'file' | 'write'>('file')
  const [text, setText] = useState('')
  const [over, setOver] = useState(false)
  const [busy, setBusy] = useState(false)
  const [result, setResult] = useState<UploadResult>()
  const [problem, setProblem] = useState('')
  if (error) return <Failed error={error} />
  if (!data) return <Loading />

  // Chọn file xong là tải lên luôn
  async function upload(files: File[]) {
    if (!files.length || busy) return false
    setResult(undefined)
    if (tooBig(files)) { setProblem('File quá lớn (tối đa 19 MB mỗi lần).'); return false }
    setBusy(true); setProblem('')
    try { setResult(await api.upload(files)); reload(); return true }
    catch (e) { setProblem((e as Error).message); return false }
    finally { setBusy(false) }
  }
  const pick = (list: FileList | null) => upload(Array.from(list ?? []).filter(f => /\.(zip|md|sql)$/i.test(f.name)))
  const save = async () => { if (await upload([new File([text], 'bai-hoc.md')])) setText('') }

  async function remove(t: LibraryTopic) {
    if (!confirm(`Xóa chủ đề "${t.title}" (${t.days} bài)? Tiến độ học được giữ lại.`)) return
    try { await api.removeTopic(t.id); reload() }
    catch (e) { setProblem((e as Error).message) }
  }

  if (!user.isAdmin) return (
    <Page>
      <h1>Bài học</h1>
      <p className="callout">Chỉ quản trị viên mới thêm, sửa hoặc xóa bài học. Bạn vẫn tải được nội dung các chủ đề về máy.</p>
      <div className="section-head"><h2>Chủ đề đang có</h2></div>
      {data.map(t => (
        <div key={t.id} className="card row">
          <div className="grow"><h3>{t.title}</h3><small className="muted">{t.days} bài</small></div>
          <div className="actions">
            {t.status === 'ready' && <Link className="btn ghost" to={`/t/${t.id}`}>Mở</Link>}
            <a className="btn ghost" href={`/api/library/${t.id}/download`}>Tải về ({t.single ? '.md' : '.zip'})</a>
          </div>
        </div>
      ))}
    </Page>
  )

  return (
    <Page>
      <h1>Thêm bài học</h1>
      <p className="muted">Một file văn bản (.md) là một chủ đề. Tải file mẫu về, sửa nội dung, rồi chọn lại file đó.</p>

      <section className="card">
        <div className="actions modes">
          <button className="btn ghost" aria-pressed={mode === 'file'} onClick={() => setMode('file')}>Chọn file</button>
          <button className="btn ghost" aria-pressed={mode === 'write'} onClick={() => setMode('write')}>Dán hoặc gõ trực tiếp</button>
          <button className="link" onClick={downloadSample}>Tải file mẫu</button>
        </div>

        {mode === 'file' ? (
          <label className={over ? 'drop over' : 'drop'}
            onDragOver={e => { e.preventDefault(); setOver(true) }} onDragLeave={() => setOver(false)}
            onDrop={e => { e.preventDefault(); setOver(false); pick(e.dataTransfer.files) }}>
            <input type="file" multiple accept=".md,.zip,.sql" onChange={e => { pick(e.target.files); e.target.value = '' }} />
            <b>{busy ? 'Đang tải lên…' : 'Bấm để chọn file, hoặc kéo file vào đây'}</b>
            <small>Chọn xong là lưu luôn</small>
          </label>
        ) : (
          <>
            <textarea className="editor" value={text} onChange={e => setText(e.target.value)} placeholder={sample} aria-label="Nội dung bài học" spellCheck={false} />
            <div className="actions">
              <button className="btn" disabled={!text.trim() || busy} onClick={save}>{busy ? 'Đang lưu…' : 'Lưu chủ đề'}</button>
              {!text && <button className="link" onClick={() => setText(sample)}>Điền sẵn file mẫu để sửa</button>}
            </div>
          </>
        )}

        {result && <p className="callout ok" role="status">Đã {result.existed ? 'cập nhật' : 'thêm'} <b>{result.title}</b>: {result.days} bài. <Link to={`/t/${result.topicId}`}>Mở chủ đề</Link></p>}
        {problem && <p className="callout bad" role="alert">{problem}</p>}
      </section>

      <section className="card">
        <h3>Viết file thế nào</h3>
        <table className="guide">
          <tbody>
            <tr><th># Git cơ bản</th><td>Dòng đầu: tên chủ đề</td></tr>
            <tr><th>## Bài: Commit đầu tiên</th><td>Bắt đầu một bài. Viết lý thuyết ngay bên dưới</td></tr>
            <tr><th>### Bài tập</th><td>Đề bài (không bắt buộc)</td></tr>
            <tr><th>### Đáp án</th><td>Đáp án (không bắt buộc)</td></tr>
            <tr><th>## Test</th><td>Bài kiểm tra cho các bài phía trên (không bắt buộc)</td></tr>
            <tr><th>### Lệnh nào…?</th><td>Một câu hỏi trong phần Test</td></tr>
            <tr><th>- [x] đúng<br />- [ ] sai</th><td>Các đáp án, đáp án đúng đánh dấu x</td></tr>
          </tbody>
        </table>
        <p className="muted small">Upload lại file có cùng tên chủ đề sẽ thay nội dung cũ.</p>
      </section>

      <div className="section-head"><h2>Chủ đề đang có</h2></div>
      {data.map(t => (
        <div key={t.id} className="card row">
          <div className="grow"><h3>{t.title}</h3><small className="muted">{t.days} bài</small></div>
          <div className="actions">
            <a className="btn ghost" href={`/api/library/${t.id}/download`}>Tải về ({t.single ? '.md' : '.zip'})</a>
            <button className="btn ghost danger" onClick={() => remove(t)}>Xóa</button>
          </div>
        </div>
      ))}
    </Page>
  )
}
