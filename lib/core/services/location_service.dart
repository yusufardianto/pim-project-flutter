import 'package:geolocator/geolocator.dart';

/// Jenis kegagalan saat mengambil lokasi GPS agar UI dapat menawarkan
/// tindakan yang tepat (misalnya tombol "Buka Pengaturan").
enum LocationFailureType {
  serviceDisabled,
  permissionDenied,
  permissionDeniedForever,
  unknown,
}

/// Exception khusus dari [LocationService] dengan pesan ramah Bahasa Indonesia.
class LocationServiceException implements Exception {
  const LocationServiceException({
    required this.type,
    required this.message,
  });

  final LocationFailureType type;
  final String message;

  @override
  String toString() => message;
}

/// Layanan pengambilan koordinat GPS menggunakan paket `geolocator`.
///
/// Sudah menangani seluruh skenario perizinan secara aman:
/// 1. Layanan GPS / Lokasi sedang mati.
/// 2. Izin lokasi ditolak sementara.
/// 3. Izin lokasi ditolak permanen (mengarahkan ke Pengaturan Aplikasi).
class LocationService {
  /// Mengambil posisi GPS perangkat saat ini dengan akurasi tinggi.
  ///
  /// Melempar [LocationServiceException] dengan pesan Bahasa Indonesia yang
  /// jelas jika GPS mati atau izin belum diberikan.
  Future<Position> getCurrentPosition() async {
    // 1. Pastikan layanan GPS perangkat dalam keadaan aktif
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw const LocationServiceException(
        type: LocationFailureType.serviceDisabled,
        message: 'Layanan lokasi (GPS) di ponsel Anda sedang mati. '
            'Mohon aktifkan GPS terlebih dahulu lalu coba lagi.',
      );
    }

    // 2. Periksa status izin lokasi aplikasi
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw const LocationServiceException(
          type: LocationFailureType.permissionDenied,
          message: 'Izin lokasi diperlukan untuk mencatat titik kunjungan. '
              'Mohon tekan "Izinkan" saat diminta.',
        );
      }
    }

    // 3. Tangani kondisi izin ditolak permanen
    if (permission == LocationPermission.deniedForever) {
      throw const LocationServiceException(
        type: LocationFailureType.permissionDeniedForever,
        message: 'Izin lokasi ditolak secara permanen. '
            'Mohon buka Pengaturan Aplikasi > Izin > Lokasi untuk mengaktifkannya.',
      );
    }

    // 4. Ambil koordinat GPS dengan akurasi tinggi
    try {
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
        ),
      );
    } catch (_) {
      throw const LocationServiceException(
        type: LocationFailureType.unknown,
        message: 'Gagal mendapatkan posisi GPS. Pastikan Anda berada di area '
            'terbuka dengan sinyal GPS yang baik, lalu coba lagi.',
      );
    }
  }

  /// Membuka halaman pengaturan GPS sistem operasi.
  Future<bool> openLocationSettings() {
    return Geolocator.openLocationSettings();
  }

  /// Membuka halaman pengaturan izin aplikasi di sistem operasi.
  Future<bool> openAppSettings() {
    return Geolocator.openAppSettings();
  }
}
