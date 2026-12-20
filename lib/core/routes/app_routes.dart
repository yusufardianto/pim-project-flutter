/// Daftar seluruh nama rute (route) aplikasi **Sales Tracker**.
///
/// Selalu gunakan konstanta dari [AppRoutes] saat berpindah halaman dengan GetX
/// (contoh: `Get.toNamed(AppRoutes.visit)`) agar terhindar dari salah ketik.
abstract final class AppRoutes {
  /// Halaman Splash Screen pembuka dengan efek shimmer & cek sesi auth.
  static const String splash = '/splash';

  /// Halaman masuk (Login sales).
  static const String login = '/login';

  /// Halaman utama (wadah navigasi tab bawah).
  static const String home = '/home';

  /// Halaman ringkasan kinerja & grafik (Dashboard).
  static const String dashboard = '/dashboard';

  /// Halaman daftar & detail toko/pelanggan.
  static const String customer = '/customer';

  /// Halaman formulir tambah customer baru.
  static const String customerForm = '/customer/form';

  /// Halaman check-in, check-out, dan riwayat kunjungan.
  static const String visit = '/visit';

  /// Halaman laporan aktivitas & penjualan.
  static const String report = '/report';

  /// Halaman peta rute kunjungan layar penuh.
  static const String reportMap = '/report/map';
}
