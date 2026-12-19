import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/theme/app_colors.dart';
import '../../../global_widgets/app_empty_state.dart';
import '../controller/report_controller.dart';

/// Halaman Laporan Kunjungan & Penjualan (kerangka Tahap 1).
class ReportView extends GetView<ReportController> {
  const ReportView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Laporan')),
      body: const AppEmptyState(
        icon: Icons.assessment_outlined,
        title: 'Laporan Belum Tersedia',
        message: 'Modul ringkasan & grafik laporan akan dibangun pada tahap berikutnya.',
      ),
    );
  }
}
