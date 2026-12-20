import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/config/app_config.dart';
import '../../../core/services/mock_api_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/validators.dart';
import '../../../global_widgets/app_button.dart';
import '../../../global_widgets/app_card.dart';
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
                    // const SizedBox(height: 20),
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

                    // Box Informasi Akun Demo (#BEDEFF dengan teks gelap #0B3559)
                    _buildDemoAccountCard(),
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

  /// Kartu informasi akun demo dengan latar #BEDEFF dan tombol isi otomatis.
  Widget _buildDemoAccountCard() {
    return AppCard(
      backgroundColor: AppColors.infoSurface,
      borderColor: AppColors.onInfoSurface.withValues(alpha: 0.25),
      showShadow: false,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.info_outline_rounded,
                size: 22,
                color: AppColors.onInfoSurface,
              ),
              const SizedBox(width: 8),
              Text(
                'Akun Demo Uji Coba',
                style: AppTheme.inputLabel.copyWith(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.onInfoSurface,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Email: ${MockApiService.demoEmail}\n'
            'Kata Sandi: ${MockApiService.demoPassword}',
            style: AppTheme.bodyText.copyWith(
              color: AppColors.onInfoSurface,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 12),
          AppButton(
            label: 'Isi Akun Demo',
            icon: Icons.auto_fix_high_rounded,
            variant: AppButtonVariant.secondary,
            onPressed: controller.fillDemoAccount,
          ),
        ],
      ),
    );
  }
}
