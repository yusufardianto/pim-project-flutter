import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/config/app_config.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/validators.dart';
import '../../../global_widgets/app_button.dart';
import '../../../global_widgets/app_text_field.dart';
import '../controller/auth_controller.dart';

/// Halaman Masuk (Login) aplikasi **Sales Tracker**.
///
/// Mengikuti prinsip desain ramah Senior / Boomers:
/// - Dominasi latar belakang putih bersih (`#FFFFFF`).
/// - Header / logo tegas dengan aksen Deep Maroon (`#930031`).
/// - Label input diletakkan DI ATAS kotak input dengan font jelas.
/// - Kotak info akun demo berlatar lembut Soft Sky Blue (`#BEDEFF`) + tombol
///   "Isi Akun Demo" agar siap dicoba dalam satu ketukan.
class LoginView extends GetView<AuthController> {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Form(
                key: controller.formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildHeader(),
                    const SizedBox(height: 32),

                    // Input Email
                    AppTextField(
                      label: 'Alamat Email',
                      controller: controller.emailController,
                      hintText: 'Contoh: sales@demo.com',
                      prefixIcon: Icons.email_outlined,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      isRequired: true,
                      validator: (value) =>
                          AppValidators.email(value, fieldName: 'Alamat Email'),
                    ),
                    const SizedBox(height: 20),

                    // Input Kata Sandi
                    AppTextField(
                      label: 'Kata Sandi',
                      controller: controller.passwordController,
                      hintText: 'Masukkan kata sandi Anda',
                      prefixIcon: Icons.lock_outline_rounded,
                      isPassword: true,
                      isRequired: true,
                      textInputAction: TextInputAction.done,
                      validator: (value) => AppValidators.required(
                        value,
                        fieldName: 'Kata Sandi',
                      ),
                      onFieldSubmitted: (_) => controller.login(),
                    ),
                    const SizedBox(height: 28),

                    // Tombol Masuk Utama (#930031)
                    Obx(
                      () => AppButton(
                        label: 'Masuk',
                        icon: Icons.login_rounded,
                        isLoading: controller.isLoading.value,
                        loadingLabel: 'Memeriksa akun...',
                        onPressed: controller.login,
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Bagian logo dan judul aplikasi di bagian atas halaman login.
  Widget _buildHeader() {
    return Column(
      children: [
        Container(
          width: 76,
          height: 76,
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(18),
            boxShadow: const [
              BoxShadow(
                color: AppColors.shadow,
                blurRadius: 12,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: const Icon(
            Icons.store_mall_directory_rounded,
            size: 40,
            color: AppColors.onPrimary,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          AppConfig.appName,
          textAlign: TextAlign.center,
          style: AppTheme.pageTitle.copyWith(
            fontSize: 26,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Silakan masuk untuk mencatat kunjungan\ndan memantau penjualan harian Anda.',
          textAlign: TextAlign.center,
          style: AppTheme.bodySecondary.copyWith(fontSize: 16),
        ),
      ],
    );
  }
}
