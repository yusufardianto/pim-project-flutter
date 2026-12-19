import 'package:get/get.dart';

/// Controller untuk halaman utama ([HomeView]) yang mengelola perpindahan
/// tab pada BottomNavigationBar.
class HomeController extends GetxController {
  /// Indeks tab yang sedang aktif (0: Beranda, 1: Pelanggan, 2: Kunjungan, 3: Laporan).
  final RxInt currentIndex = 0.obs;

  /// Mengubah tab aktif sesuai pilihan pengguna.
  void changeTab(int index) {
    currentIndex.value = index;
  }
}
