// Pengaturan nama dan gambar panel admin. Ubah di sini supaya mudah.

export const APP_NAME = 'Katering Rumahan'
export const ADMIN_LABEL = 'Panel Admin'

export const HERO_BADGE = 'Pre-order · Panel Admin'
export const HERO_TITLE = 'Kelola pesanan katering dengan mudah'
export const HERO_SUBTITLE =
  'Verifikasi pembayaran, atur jadwal pengiriman, dan balas chat pelanggan di satu tempat.'

// ---------- Gambar ----------
//
// LATAR SELURUH HALAMAN
//   File: src/assets/background.jpg
//   Untuk mengganti, timpa file itu dengan gambar lain (nama sama).
//   Ketebalan lapisan putih di atasnya diatur lewat --bg-overlay di
//   src/index.css (0 = gambar penuh, 1 = tertutup total).
//
// FOTO DI BANNER DASHBOARD (opsional)
//   Taruh file src/assets/banner.jpg (atau banner.png / banner.webp).
//   Kalau file itu tidak ada, banner menampilkan ikon sebagai gantinya.
//   Paling bagus PNG latar transparan, rasio sekitar 3:2.
const banners = import.meta.glob<string>('./assets/banner.*', {
  eager: true,
  query: '?url',
  import: 'default',
})

export const BANNER_URL: string | null = Object.values(banners)[0] ?? null