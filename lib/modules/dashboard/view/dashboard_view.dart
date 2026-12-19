import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/date_utils.dart';
import '../../../global_widgets/app_badge.dart';
import '../../../global_widgets/app_card.dart';
import '../controller/dashboard_controller.dart';

/// Halaman Beranda / Dashboard (kerangka Tahap 1).
///
/// Menampilkan pratinjau komponen fondasi tema, warna resmi, dan format tanggal
/// Bahasa Indonesia.
class DashboardView extends GetView<DashboardController> {
  const DashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Sales Tracker'),
      ),
      body: ListView(
        padding: AppTheme.pagePadding,
        children: [
          Obx(
            () => Text(
              AppDateUtils.formatDateTime(controller.today.value),
              style: AppTheme.bodySecondary,
            ),
          ),
          const SizedBox(height: 16),
          AppCard(
            backgroundColor: AppColors.warningSurface,
            borderColor: AppColors.onWarningSurface.withValues(alpha: 0.25),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    AppBadge.brandPim(),
                    AppBadge.brandHelmigs(),
                    AppBadge.visitActive(),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  'Fondasi Aplikasi Siap Digunakan',
                  style: AppTheme.cardTitle.copyWith(
                    color: AppColors.onWarningSurface,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Tema ramah senior, komponen global, utilitas jarak & tanggal, '
                  'serta navigasi GetX telah terpasang dengan rapi.',
                  style: AppTheme.bodyText.copyWith(
                    color: AppColors.onWarningSurface,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
