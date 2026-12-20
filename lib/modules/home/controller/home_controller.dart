import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/services/api_service.dart';
import '../../../global_widgets/app_feedback.dart';
import '../../auth/model/user_model.dart';

/// Controller untuk halaman utama ([HomeView]).
///
/// Mengelola:
/// - Perpindahan tab Bottom Navigation Bar (`Dashboard`, `Customer`, `Kunjungan`, `Laporan`).
/// - Informasi pengguna aktif untuk sapaan di AppBar.
/// - Alur keluar (Logout) dengan dialog konfirmasi ramah pengguna.
class HomeController extends GetxController {
  HomeController({ApiService? apiService})
      : _apiService = apiService ?? Get.find<ApiService>();

  final ApiService _apiService;

  /// Indeks tab aktif saat ini (0: Dashboard, 1: Customer, 2: Kunjungan, 3: Laporan).
  final RxInt currentIndex = 0.obs;

  /// Data pengguna yang sedang login.
  final Rxn<UserModel> currentUser = Rxn<UserModel>();

  /// Daftar judul untuk setiap tab (dipakai sebagai konteks di header).
  static const List<String> tabTitles = [
    'Dashboard',
    'Customer',
    'Kunjungan',
    'Laporan',
  ];

  /// Nama sales untuk sapaan di AppBar.
  String get salesDisplayName => currentUser.value?.name ?? 'Sales';

  /// Judul tab yang sedang aktif.
  String get activeTabTitle => tabTitles[currentIndex.value];

  @override
  void onInit() {
    super.onInit();
    loadCurrentUser();
  }

  /// Memuat profil pengguna aktif dari [ApiService].
  Future<void> loadCurrentUser() async {
    currentUser.value = await _apiService.getCurrentUser();
  }

  /// Mengubah tab aktif sesuai pilihan pengguna.
  void changeTab(int index) {
    if (index < 0 || index >= tabTitles.length) return;
    currentIndex.value = index;
  }

  /// Menampilkan dialog konfirmasi keluar, lalu menghapus sesi jika disetujui.
  Future<void> confirmAndLogout() async {
    final confirmed = await AppFeedback.showConfirmDialog(
      title: 'Keluar dari Aplikasi?',
      message: 'Apakah Anda yakin ingin keluar dari akun $salesDisplayName? '
          'Anda perlu masuk kembali untuk melanjutkan aktivitas.',
      confirmLabel: 'Ya, Keluar',
      cancelLabel: 'Tetap di Sini',
      icon: Icons.logout_rounded,
      isDanger: true,
    );

    if (!confirmed) return;

    await _apiService.logout();
    currentUser.value = null;

    AppFeedback.showInfo(
      title: 'Berhasil Keluar',
      message: 'Sampai jumpa kembali di kunjungan berikutnya.',
    );

    Get.offAllNamed(AppRoutes.login);
  }
}
