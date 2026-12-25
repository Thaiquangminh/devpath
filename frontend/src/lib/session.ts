import { createContext, useContext } from 'react'
import type { User } from '@/api/auth'

export interface Session { user: User; setUser: (u: User) => void; /** Máy chủ gửi được email */ canEmail: boolean; logout: () => Promise<void> }

export const SessionContext = createContext<Session | null>(null)

/** Người đang đăng nhập. Chỉ dùng bên trong AuthGate. */
export const useSession = () => useContext(SessionContext)!
