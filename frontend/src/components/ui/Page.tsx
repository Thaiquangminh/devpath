import { Link } from 'react-router-dom'
import { Empty } from './Empty'

export const Page = ({ children, wide }: { children: React.ReactNode; wide?: boolean }) =>
  <main className={wide ? 'page wide' : 'page'}>{children}</main>

export const Loading = () => <Page><div className="skeleton h1" /><div className="skeleton" /><div className="skeleton" /><div className="skeleton short" /></Page>

export const Failed = ({ error, back = '/' }: { error: Error; back?: string }) => (
  <Page><Empty mood="sad" title="Chưa mở được"><p>{error.message}</p><Link className="btn" to={back}>Quay lại</Link></Empty></Page>
)
