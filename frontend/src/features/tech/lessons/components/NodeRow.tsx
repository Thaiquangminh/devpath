import { memo } from 'react'
import { Link } from 'react-router-dom'
import type { Node } from '@/api/topics'
import { Icon } from '@/components/ui'
import { nodePath, nodeTitle } from '@/utils/node'

const kindLabel = { week: 'Test tuần', big: 'Test lớn', final: 'Cuối khóa', day: '' } as const

/** Một dòng bài trong danh sách. */
export const NodeRow = memo(function NodeRow({ topic, node, best, index }: { topic: string; node: Node; best?: number; index: number }) {
  const inner = <>
    <span className="status" aria-hidden>{node.status === 'done' ? '✓' : node.status === 'locked' ? <Icon name="lock" /> : ''}</span>
    <span className="grow">{nodeTitle(node)}{node.type !== 'day' && <span className={`kind kind-${node.type}`}>{kindLabel[node.type]}</span>}</span>
    {best != null && <small>cao nhất {best}%</small>}
    {node.status === 'open' && <span className="go" aria-hidden>{node.type === 'day' ? 'Học' : 'Làm test'}</span>}
  </>
  return (
    <li className={node.status} style={{ '--i': index } as React.CSSProperties}>
      {node.status === 'locked'
        ? <div aria-label={`${nodeTitle(node)} (chưa mở)`} title="Hoàn thành các bài phía trên để mở">{inner}</div>
        : <Link to={nodePath(topic, node)}>{inner}</Link>}
    </li>
  )
})
