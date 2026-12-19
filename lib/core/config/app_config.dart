/// Konfigurasi dan konstanta global aplikasi **Sales Tracker**.
///
/// Simpan nilai konfigurasi statis di sini agar mudah diubah di satu tempat
/// tanpa perlu mencari ke seluruh kode sumber.
abstract final class AppConfig {
  /// Nama resmi aplikasi yang tampil di judul dan UI.
  static const String appName = 'Sales Tracker';

  /// Daftar brand resmi yang ditangani oleh tim sales.
  static const List<String> supportedBrands = ['PIM', 'HELMIGS'];

  /// Radius maksimum check-in kunjungan dari titik koordinat toko (dalam meter).
  static const double maxCheckInRadiusMeters = 100.0;

  /// Locale default aplikasi (Bahasa Indonesia).
  static const String defaultLocaleCode = 'id_ID';
}
