import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../global_widgets/app_empty_state.dart';
import '../controller/auth_controller.dart';

/// Halaman Login (kerangka Tahap 1 — siap dikembangkan pada tahap autentikasi).
class LoginView extends GetView<AuthController> {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Masuk Akun')),
      body: AppEmptyState(
        icon: Icons.lock_outline_rounded,
        title: 'Halaman Masuk Sales',
        message: 'Modul autentikasi siap dibangun pada tahap berikutnya.',
        actionLabel: 'Buka Beranda',
        actionIcon: Icons.home_rounded,
        onAction: () => Get.offAllNamed(AppRoutes.home),
      ),
    );
  }
}
