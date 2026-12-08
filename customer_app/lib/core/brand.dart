import 'package:flutter/material.dart';

/// Ubah teks di bawah ini sesuai nama dan gaya usaha katering kamu.
const String kAppName = 'Katering Rumahan';
const String kTagline = 'Hidangan rumahan untuk setiap acara';
const String kHeroSubtitle =
    'Pesan pre-order, pilih jadwal, dan kami antar tepat waktu ke alamatmu.';

// ---------- Gambar latar seluruh aplikasi ----------

/// Lokasi gambar latar. Untuk mengganti latar, cukup timpa file ini dengan
/// gambar lain (nama sama), atau ubah teks di bawah sesuai nama file barumu.
const String kBackgroundAsset = 'assets/images/background.jpg';

/// Warna lapisan tipis di atas gambar, supaya teks di atas latar tetap terbaca.
const Color kBackgroundTint = Color(0xFFF4F7FC);

/// Ketebalan lapisan itu: 0.0 = gambar tampil penuh, 1.0 = gambar tertutup
/// total (jadi putih kebiruan polos). Naikkan kalau teks sulit dibaca, turunkan kalau
/// ingin gambarnya lebih terlihat.
const double kBackgroundOverlayOpacity = 0.3;