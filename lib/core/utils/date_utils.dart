import 'package:intl/intl.dart';

/// Utilitas pemformatan tanggal dan waktu dalam Bahasa Indonesia (`id_ID`).
///
/// Pastikan `initializeDateFormatting('id_ID', null)` sudah dipanggil di
/// `main.dart` sebelum fungsi di kelas ini digunakan.
abstract final class AppDateUtils {
  /// Kode locale Bahasa Indonesia.
  static const String localeId = 'id_ID';

  /// Format lengkap tanggal dan jam beserta zona waktu.
  ///
  /// Contoh hasil: `"Senin, 21 Des 2026 • 09:15 WIB"`
  static String formatDateTime(
    DateTime dateTime, {
    String timeZoneLabel = 'WIB',
  }) {
    final datePart = DateFormat('EEEE, d MMM yyyy', localeId).format(dateTime);
    final timePart = DateFormat('HH:mm', localeId).format(dateTime);
    return '$datePart • $timePart $timeZoneLabel';
  }

  /// Format tanggal lengkap tanpa jam.
  ///
  /// Contoh hasil: `"Senin, 21 Des 2026"`
  static String formatDateFull(DateTime dateTime) {
    return DateFormat('EEEE, d MMM yyyy', localeId).format(dateTime);
  }

  /// Format tanggal ringkas (cocok untuk tabel atau filter laporan).
  ///
  /// Contoh hasil: `"21 Des 2026"`
  static String formatDateShort(DateTime dateTime) {
    return DateFormat('d MMM yyyy', localeId).format(dateTime);
  }

  /// Format jam saja dengan label zona waktu.
  ///
  /// Contoh hasil: `"09:15 WIB"`
  static String formatTime(
    DateTime dateTime, {
    String timeZoneLabel = 'WIB',
  }) {
    final timePart = DateFormat('HH:mm', localeId).format(dateTime);
    return '$timePart $timeZoneLabel';
  }

  /// Format durasi kunjungan menjadi teks Bahasa Indonesia yang jelas.
  ///
  /// Contoh hasil:
  /// - `45 detik` -> `"< 1 menit"`
  /// - `25 menit` -> `"25 menit"`
  /// - `90 menit` -> `"1 jam 30 menit"`
  static String formatDuration(Duration duration) {
    final totalMinutes = duration.inMinutes;
    if (totalMinutes < 1) {
      return '< 1 menit';
    }
    if (totalMinutes < 60) {
      return '$totalMinutes menit';
    }
    final hours = totalMinutes ~/ 60;
    final minutes = totalMinutes % 60;
    if (minutes == 0) {
      return '$hours jam';
    }
    return '$hours jam $minutes menit';
  }
}
