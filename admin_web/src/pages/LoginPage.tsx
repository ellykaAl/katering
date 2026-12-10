import { useState, type FormEvent } from 'react'
import { Navigate } from 'react-router-dom'
import { FirebaseError } from 'firebase/app'
import { Eye, EyeOff, Lock, Mail, Utensils } from 'lucide-react'
import { useAuth } from '../context/useAuth'
import { ADMIN_LABEL, APP_NAME } from '../brand'

function translateError(code: string): string {
  switch (code) {
    case 'auth/invalid-credential':
    case 'auth/wrong-password':
    case 'auth/user-not-found':
      return 'Email atau password salah.'
    case 'auth/invalid-email':
      return 'Format email tidak valid.'
    case 'auth/too-many-requests':
      return 'Terlalu banyak percobaan. Coba lagi beberapa saat lagi.'
    default:
      return 'Gagal masuk. Coba lagi.'
  }
}

const inputClass =
  'w-full rounded-2xl border border-white/90 bg-white/60 py-3 pl-11 pr-11 text-sm outline-none focus:border-sage-600 focus:ring-2 focus:ring-sage-100'

export default function LoginPage() {
  const { user, loading, error: authError, login } = useAuth()
  const [email, setEmail] = useState('')
  const [password, setPassword] = useState('')
  const [showPassword, setShowPassword] = useState(false)
  const [submitting, setSubmitting] = useState(false)
  const [localError, setLocalError] = useState<string | null>(null)

  if (!loading && user) {
    return <Navigate to="/dashboard" replace />
  }

  async function handleSubmit(e: FormEvent) {
    e.preventDefault()
    setLocalError(null)

    if (!email.includes('@')) {
      setLocalError('Email tidak valid.')
      return
    }
    if (password.length < 6) {
      setLocalError('Password minimal 6 karakter.')
      return
    }

    setSubmitting(true)
    try {
      await login(email.trim(), password)
    } catch (err) {
      setLocalError(
        err instanceof FirebaseError
          ? translateError(err.code)
          : 'Gagal masuk. Coba lagi.',
      )
    } finally {
      setSubmitting(false)
    }
  }

  const message = localError ?? authError

  return (
    <div className="flex min-h-screen items-center justify-center p-4">
      {/* Kartu kaca: latar di belakangnya diburamkan */}
      <form
        onSubmit={handleSubmit}
        className="w-full max-w-md rounded-[28px] border border-white/70 bg-white/50 p-7 shadow-[0_12px_32px_rgba(30,76,154,0.18)] backdrop-blur-xl"
      >
        <div className="mb-4 flex justify-center">
          <div className="flex h-14 w-14 items-center justify-center rounded-full bg-linear-to-br from-sage-500 to-sage-700 text-white">
            <Utensils size={28} />
          </div>
        </div>

        <h1 className="text-center text-3xl font-extrabold text-[#252b3a]">
          Masuk
        </h1>
        <p className="mb-6 mt-1 text-center text-sm text-[#252b3a]/75">
          {APP_NAME} · {ADMIN_LABEL}. Masuk untuk mengelola pesanan.
        </p>

        <div className="relative mb-4">
          <Mail
            size={18}
            className="absolute left-4 top-1/2 -translate-y-1/2 text-stone-500"
          />
          <input
            id="email"
            type="email"
            value={email}
            onChange={(e) => setEmail(e.target.value)}
            autoComplete="email"
            placeholder="Email"
            aria-label="Email"
            className={inputClass}
          />
        </div>

        <div className="relative mb-4">
          <Lock
            size={18}
            className="absolute left-4 top-1/2 -translate-y-1/2 text-stone-500"
          />
          <input
            id="password"
            type={showPassword ? 'text' : 'password'}
            value={password}
            onChange={(e) => setPassword(e.target.value)}
            autoComplete="current-password"
            placeholder="Password"
            aria-label="Password"
            className={inputClass}
          />
          <button
            type="button"
            onClick={() => setShowPassword((v) => !v)}
            aria-label={
              showPassword ? 'Sembunyikan password' : 'Tampilkan password'
            }
            className="absolute right-3 top-1/2 -translate-y-1/2 rounded p-1 text-stone-500 hover:text-stone-800"
          >
            {showPassword ? <EyeOff size={18} /> : <Eye size={18} />}
          </button>
        </div>

        {message && (
          <p className="mb-4 rounded-xl bg-red-50/90 px-3 py-2 text-sm text-red-700">
            {message}
          </p>
        )}

        <button
          type="submit"
          disabled={submitting}
          className="w-full rounded-full bg-linear-to-r from-sage-500 via-sage-600 to-sage-700 px-4 py-3 font-bold text-white shadow-[0_6px_14px_rgba(30,76,154,0.30)] hover:brightness-105 disabled:opacity-70"
        >
          {submitting ? 'Memproses…' : 'Masuk'}
        </button>
      </form>
    </div>
  )
}