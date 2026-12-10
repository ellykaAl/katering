import { NavLink } from 'react-router-dom'
import { MessageCircle } from 'lucide-react'
import { useChats } from '../lib/chat'

/** Menu Chat di sidebar, dengan lencana jumlah pesan belum dibaca. */
export default function ChatNavLink({ onNavigate }: { onNavigate: () => void }) {
  const { chats } = useChats()
  const unread = chats.reduce((sum, c) => sum + c.unreadForAdmin, 0)

  return (
    <NavLink
      to="/chat"
      onClick={onNavigate}
      className={({ isActive }) =>
        `flex items-center gap-3 rounded-2xl px-3.5 py-3 text-[15px] transition-colors ${
          isActive
            ? 'bg-sage-100 font-bold text-sage-700'
            : 'font-medium text-[#636b7d] hover:bg-sage-50'
        }`
      }
    >
      <MessageCircle size={22} />
      <span className="flex-1">Chat</span>
      {unread > 0 && (
        <span className="min-w-6 rounded-full bg-accent px-2 py-0.5 text-center text-xs font-bold text-white">
          {unread > 99 ? '99+' : unread}
        </span>
      )}
    </NavLink>
  )
}