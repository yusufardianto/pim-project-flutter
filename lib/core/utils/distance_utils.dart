import 'dart:math' as math;

/// Utilitas perhitungan jarak geografis menggunakan rumus **Haversine**.
///
/// Digunakan untuk menghitung jarak antara posisi GPS sales saat ini dengan
/// titik koordinat toko/pelanggan (misalnya untuk validasi radius check-in
/// atau menampilkan jarak toko terdekat).
abstract final class DistanceUtils {
  /// Jari-jari rata-rata bumi dalam satuan meter.
  static const double _earthRadiusMeters = 6371000.0;

  /// Menghitung jarak garis lurus antar 2 titik koordinat (dalam **meter**)
  /// menggunakan rumus Haversine.
  ///
  /// Parameter:
  /// - [startLat], [startLng]: koordinat titik pertama (misal posisi sales).
  /// - [endLat], [endLng]: koordinat titik kedua (misal lokasi toko).
  ///
  /// Mengembalikan nilai jarak dalam satuan meter (`double >= 0`).
  static double calculateDistanceInMeters({
    required double startLat,
    required double startLng,
    required double endLat,
    required double endLng,
  }) {
    final dLat = _degreesToRadians(endLat - startLat);
    final dLng = _degreesToRadians(endLng - startLng);

    final lat1Rad = _degreesToRadians(startLat);
    final lat2Rad = _degreesToRadians(endLat);

    final sinHalfDLat = math.sin(dLat / 2);
    final sinHalfDLng = math.sin(dLng / 2);

    final a = (sinHalfDLat * sinHalfDLat) +
        math.cos(lat1Rad) * math.cos(lat2Rad) * (sinHalfDLng * sinHalfDLng);

    // Pastikan nilai a berada di rentang [0, 1] untuk mencegah error presisi floating point.
    final clampedA = a.clamp(0.0, 1.0);
    final c = 2 * math.atan2(math.sqrt(clampedA), math.sqrt(1 - clampedA));

    return _earthRadiusMeters * c;
  }

  /// Memformat jarak dalam meter menjadi teks yang mudah dibaca Bahasa Indonesia.
  ///
  /// Aturan format:
  /// - Jika `< 1000` meter: dibulatkan ke bilangan bulat, contoh `"350 m"`.
  /// - Jika `>= 1000` meter: dikonversi ke kilometer dengan 2 angka desimal
  ///   dan pemisah koma sesuai standar Indonesia, contoh `"1,25 km"`.
  static String formatDistance(double distanceInMeters) {
    final safeMeters = distanceInMeters < 0 ? 0.0 : distanceInMeters;

    if (safeMeters < 1000) {
      return '${safeMeters.round()} m';
    }

    final km = safeMeters / 1000.0;
    final formattedKm = km.toStringAsFixed(2).replaceAll('.', ',');
    return '$formattedKm km';
  }

  /// Helper gabungan: langsung menghitung jarak antar 2 titik dan mengembalikan
  /// teks terformat seperti `"350 m"` atau `"1,25 km"`.
  static String calculateAndFormat({
    required double startLat,
    required double startLng,
    required double endLat,
    required double endLng,
  }) {
    final meters = calculateDistanceInMeters(
      startLat: startLat,
      startLng: startLng,
      endLat: endLat,
      endLng: endLng,
    );
    return formatDistance(meters);
  }

  /// Mengecek apakah jarak berada dalam radius yang diizinkan (default 100 m).
  static bool isWithinRadius({
    required double distanceInMeters,
    double maxRadiusMeters = 100.0,
  }) {
    return distanceInMeters <= maxRadiusMeters;
  }

  /// Mengonversi sudut dari derajat ke radian.
  static double _degreesToRadians(double degrees) => degrees * (math.pi / 180.0);
}
