import { Fragment, useState } from 'react'
import { Navigate, NavLink, Outlet } from 'react-router-dom'
import {
  CalendarDays,
  ClipboardList,
  LayoutDashboard,
  LogOut,
  Menu,
  Settings,
  Tag,
  Users,
  Utensils,
  X,
} from 'lucide-react'
import { useAuth } from '../context/useAuth'
import { ADMIN_LABEL, APP_NAME } from '../brand'
import ChatNavLink from './ChatNavLink'

const NAV_ITEMS = [
  { to: '/dashboard', label: 'Dashboard', icon: LayoutDashboard },
  { to: '/pesanan', label: 'Pesanan', icon: ClipboardList },
  { to: '/jadwal', label: 'Jadwal Pengiriman', icon: CalendarDays },
  { to: '/menu', label: 'Menu', icon: Utensils },
  { to: '/kategori', label: 'Kategori', icon: Tag },
  { to: '/pelanggan', label: 'Pelanggan', icon: Users },
  { to: '/pengaturan', label: 'Pengaturan', icon: Settings },
]

/** Kotak logo bergradasi biru, sama seperti di aplikasi pelanggan. */
function LogoMark({ size = 46 }: { size?: number }) {
  return (
    <div
      className="flex shrink-0 items-center justify-center rounded-[14px] bg-linear-to-br from-sage-500 to-sage-700 text-white"
      style={{ width: size, height: size }}
    >
      <Utensils size={Math.round(size * 0.55)} />
    </div>
  )
}

export default function ProtectedLayout() {
  const { user, adminName, loading, logout } = useAuth()
  const [open, setOpen] = useState(false)

  if (loading) {
    return (
      <div className="flex min-h-screen items-center justify-center text-stone-500">
        Memuat…
      </div>
    )
  }

  if (!user) {
    return <Navigate to="/login" replace />
  }

  const initial = adminName.trim().charAt(0).toUpperCase() || '?'

  return (
    <div className="min-h-screen">
      {/* Bilah atas untuk layar kecil */}
      <header className="sticky top-0 z-20 flex items-center gap-3 bg-white/85 px-4 py-3 shadow-sm backdrop-blur md:hidden">
        <button
          type="button"
          onClick={() => setOpen(true)}
          aria-label="Buka menu"
          className="rounded p-1 hover:bg-sage-50"
        >
          <Menu size={22} />
        </button>
        <LogoMark size={32} />
        <span className="font-bold text-sage-700">{APP_NAME}</span>
      </header>

      {/* Latar gelap saat sidebar terbuka di layar kecil */}
      {open && (
        <div
          className="fixed inset-0 z-30 bg-black/40 md:hidden"
          onClick={() => setOpen(false)}
        />
      )}

      {/* Panel navigasi melayang, sama seperti di aplikasi pelanggan */}
      <aside
        className={`fixed bottom-3 left-3 top-3 z-40 flex w-64 flex-col rounded-[28px] bg-white/90 p-4 shadow-[0_8px_24px_rgba(30,76,154,0.14)] backdrop-blur-md transition-transform md:bottom-4 md:left-4 md:top-4 md:translate-x-0 ${
          open ? 'translate-x-0' : '-translate-x-[130%]'
        }`}
      >
        <div className="flex items-center gap-2.5">
          <LogoMark />
          <div className="min-w-0 flex-1">
            <p className="text-[15.5px] font-extrabold leading-tight text-[#252b3a]">
              {APP_NAME}
            </p>
            <p className="text-xs text-[#636b7d]">{ADMIN_LABEL}</p>
          </div>
          <button
            type="button"
            onClick={() => setOpen(false)}
            aria-label="Tutup menu"
            className="rounded p-1 hover:bg-sage-50 md:hidden"
          >
            <X size={20} />
          </button>
        </div>

        <nav className="mt-6 flex-1 space-y-1.5 overflow-y-auto">
          {NAV_ITEMS.map((item) => (
            <Fragment key={item.to}>
              <NavLink
                to={item.to}
                onClick={() => setOpen(false)}
                className={({ isActive }) =>
                  `flex items-center gap-3 rounded-2xl px-3.5 py-3 text-[15px] transition-colors ${
                    isActive
                      ? 'bg-sage-100 font-bold text-sage-700'
                      : 'font-medium text-[#636b7d] hover:bg-sage-50'
                  }`
                }
              >
                <item.icon size={22} />
                {item.label}
              </NavLink>

              {/* Chat ditempatkan tepat setelah Pesanan */}
              {item.to === '/pesanan' && (
                <ChatNavLink onNavigate={() => setOpen(false)} />
              )}
            </Fragment>
          ))}
        </nav>

        {/* Kartu akun di bagian bawah */}
        <div className="mt-3 rounded-[22px] bg-linear-to-br from-sage-100 to-sage-50 p-4">
          <div className="mb-3 flex items-center gap-3">
            <div className="flex h-10 w-10 shrink-0 items-center justify-center rounded-full bg-white text-base font-extrabold text-sage-700">
              {initial}
            </div>
            <div className="min-w-0">
              <p className="truncate text-sm font-bold">{adminName}</p>
              <p className="text-xs text-[#636b7d]">Admin</p>
            </div>
          </div>
          <button
            type="button"
            onClick={() => logout()}
            className="flex w-full items-center justify-center gap-2 rounded-full border border-[#c3d0e6] bg-white px-3 py-2 text-sm font-semibold text-sage-700 hover:bg-sage-50"
          >
            <LogOut size={16} />
            Keluar
          </button>
        </div>
      </aside>

      <main className="p-4 md:ml-72 md:p-8">
        <Outlet />
      </main>
    </div>
  )
}