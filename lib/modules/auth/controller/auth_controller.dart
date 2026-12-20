import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/services/api_service.dart';
import '../../../core/services/mock_api_service.dart';
import '../../../global_widgets/app_feedback.dart';
import '../model/user_model.dart';

/// Controller autentikasi untuk halaman Login ([LoginView]).
///
/// Mengelola validasi form masuk, pemanggilan `ApiService.login`, serta
/// fitur pengisian cepat akun demo untuk mempermudah pengujian.
class AuthController extends GetxController {
  AuthController({ApiService? apiService})
      : _apiService = apiService ?? Get.find<ApiService>();

  final ApiService _apiService;

  /// Kunci form untuk memvalidasi input email & kata sandi.
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  /// Controller teks untuk kotak input email dan kata sandi.
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  /// Status proses login (mengaktifkan indikator loading pada tombol Masuk).
  final RxBool isLoading = false.obs;

  /// Data pengguna yang berhasil masuk.
  final Rxn<UserModel> currentUser = Rxn<UserModel>();

  /// Mengisi kolom Email & Kata Sandi otomatis dengan akun demo resmi.
  void fillDemoAccount() {
    emailController.text = MockApiService.demoEmail;
    passwordController.text = MockApiService.demoPassword;
  }

  /// Memproses login ke [ApiService] setelah form valid.
  Future<void> login() async {
    final isValid = formKey.currentState?.validate() ?? false;
    if (!isValid) return;

    // Tutup keyboard agar pesan feedback & transisi halaman lebih nyaman
    FocusManager.instance.primaryFocus?.unfocus();

    isLoading.value = true;
    try {
      final user = await _apiService.login(
        email: emailController.text,
        password: passwordController.text,
      );
      currentUser.value = user;

      AppFeedback.showSuccess(
        title: 'Berhasil Masuk',
        message: 'Selamat datang kembali, ${user.name}!',
      );

      Get.offAllNamed(AppRoutes.home);
    } catch (error) {
      final cleanMessage = error.toString().replaceFirst('Exception: ', '');
      AppFeedback.showError(
        title: 'Gagal Masuk',
        message: cleanMessage,
      );
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}
