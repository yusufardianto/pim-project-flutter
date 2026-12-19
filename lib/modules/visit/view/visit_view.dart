import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/theme/app_colors.dart';
import '../../../global_widgets/app_empty_state.dart';
import '../controller/visit_controller.dart';

/// Halaman Kunjungan Sales (kerangka Tahap 1).
class VisitView extends GetView<VisitController> {
  const VisitView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Kunjungan Hari Ini')),
      body: const AppEmptyState(
        icon: Icons.location_on_outlined,
        title: 'Belum Ada Kunjungan',
        message: 'Modul check-in, peta GPS, dan foto bukti akan dibangun pada tahap berikutnya.',
      ),
    );
  }
}
