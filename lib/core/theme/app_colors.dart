import 'package:flutter/material.dart';

/// Palet warna resmi aplikasi **Sales Tracker**.
///
/// Dirancang khusus untuk pengguna Senior / Boomers dengan prinsip:
/// 1. Mayoritas layar (~70%) menggunakan putih bersih ([background]) agar lega
///    dan tidak melelahkan mata.
/// 2. Kontras teks selalu tinggi (WCAG AA/AAA) agar mudah dibaca di luar ruangan
///    saat sales berkunjung ke lapangan.
/// 3. Warna fungsional dipasangkan dengan warna teks spesifiknya agar tidak ada
///    kombinasi warna yang sulit dibaca (misal teks putih di atas oranye).
abstract final class AppColors {
  // ---------------------------------------------------------------------------
  // 1. Warna Dasar & Permukaan (Dominan ~70% layar)
  // ---------------------------------------------------------------------------

  /// Warna latar belakang utama layar: Putih bersih.
  static const Color background = Color(0xFFFFFFFF);

  /// Warna permukaan card, dialog, dan bottom sheet: Putih bersih.
  static const Color surface = Color(0xFFFFFFFF);

  /// Warna permukaan halus untuk latar belakang input non-aktif atau pemisah area.
  static const Color surfaceSubtle = Color(0xFFF8FAFC);

  /// Warna garis tepi (border) card dan kotak input yang halus namun tetap jelas.
  static const Color border = Color(0xFFE2E8F0);

  /// Warna garis tepi yang lebih tegas saat kotak input sedang aktif/fokus.
  static const Color borderStrong = Color(0xFF94A3B8);

  /// Warna bayangan (shadow) yang sangat tipis agar card terpisah rapi.
  static const Color shadow = Color(0x14000000);

  // ---------------------------------------------------------------------------
  // 2. Warna Utama (Primary) — Deep Maroon
  // ---------------------------------------------------------------------------

  /// Warna utama aplikasi: tombol aksi utama, tab aktif, dan aksen penting.
  static const Color primary = Color(0xFF930031);

  /// Variasi lebih gelap saat tombol ditekan (pressed state).
  static const Color primaryDark = Color(0xFF6E0025);

  /// Variasi tint sangat lembut untuk efek ripple atau sorotan ringan.
  static const Color primaryLight = Color(0xFFFCE7EE);

  /// Warna teks/ikon di atas warna [primary]: WAJIB Putih bersih.
  static const Color onPrimary = Color(0xFFFFFFFF);

  // ---------------------------------------------------------------------------
  // 3. Warna Info & Brand PIM — Soft Sky Blue
  // ---------------------------------------------------------------------------

  /// Surface lembut untuk info, badge brand PIM, dan chip filter aktif.
  static const Color infoSurface = Color(0xFFBEDEFF);

  /// Warna teks GELAP di atas [infoSurface] agar kontras sangat tinggi.
  static const Color onInfoSurface = Color(0xFF0B3559);

  // ---------------------------------------------------------------------------
  // 4. Warna Peringatan & Kunjungan Aktif — Soft Butter Yellow
  // ---------------------------------------------------------------------------

  /// Surface lembut untuk peringatan, highlight kunjungan aktif, dan box catatan.
  static const Color warningSurface = Color(0xFFFFF2A7);

  /// Warna teks GELAP di atas [warningSurface] agar mudah dibaca.
  static const Color onWarningSurface = Color(0xFF4A3500);

  // ---------------------------------------------------------------------------
  // 5. Warna Aksen Sekunder & Brand HELMIGS — Orange
  // ---------------------------------------------------------------------------

  /// Aksen sekunder untuk grafik, badge brand HELMIGS, dan marker peta.
  static const Color secondary = Color(0xFFFFA500);

  /// Warna teks GELAP di atas [secondary].
  /// PENTING: Jangan pernah menaruh teks putih tipis di atas `#FFA500`.
  static const Color onSecondary = Color(0xFF1A1A1A);

  // ---------------------------------------------------------------------------
  // 6. Warna Teks
  // ---------------------------------------------------------------------------

  /// Teks utama (judul, isi, input): Hitam pekat yang nyaman dibaca.
  static const Color textPrimary = Color(0xFF1A1A1A);

  /// Teks sekunder (subjudul, keterangan waktu, petunjuk): Abu-abu gelap.
  static const Color textSecondary = Color(0xFF4A5568);

  /// Teks placeholder / hint di dalam kotak input.
  static const Color textHint = Color(0xFF718096);

  // ---------------------------------------------------------------------------
  // 7. Warna Status Semantik (Sukses & Error)
  // ---------------------------------------------------------------------------

  /// Warna status berhasil (misal kunjungan selesai / check-out berhasil).
  static const Color success = Color(0xFF15803D);

  /// Latar lembut untuk badge/banner status berhasil.
  static const Color successSurface = Color(0xFFDCFCE7);

  /// Teks gelap di atas [successSurface].
  static const Color onSuccessSurface = Color(0xFF14532D);

  /// Warna status gagal / validasi error / tombol aksi berbahaya.
  static const Color error = Color(0xFFC53030);

  /// Latar lembut untuk banner error.
  static const Color errorSurface = Color(0xFFFEE2E2);

  /// Teks gelap di atas [errorSurface].
  static const Color onErrorSurface = Color(0xFF7F1D1D);
}
