import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/theme/app_colors.dart';
import '../../../global_widgets/app_empty_state.dart';
import '../controller/customer_controller.dart';

/// Halaman Daftar Pelanggan / Toko (kerangka Tahap 1).
class CustomerView extends GetView<CustomerController> {
  const CustomerView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Daftar Pelanggan')),
      body: const AppEmptyState(
        icon: Icons.storefront_outlined,
        title: 'Data Pelanggan Belum Tersedia',
        message: 'Modul daftar toko & pelanggan akan dikembangkan pada tahap berikutnya.',
      ),
    );
  }
}
