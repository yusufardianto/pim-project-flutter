import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/theme/app_colors.dart';
import '../../customer/view/customer_view.dart';
import '../../dashboard/view/dashboard_view.dart';
import '../../report/view/report_view.dart';
import '../../visit/view/visit_view.dart';
import '../controller/home_controller.dart';

/// Halaman wadah utama aplikasi **Sales Tracker** dengan navigasi bawah
/// (BottomNavigationBar) yang selalu menampilkan ikon + label teks Bahasa Indonesia.
class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  static const List<Widget> _pages = [
    DashboardView(),
    CustomerView(),
    VisitView(),
    ReportView(),
  ];

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Scaffold(
        backgroundColor: AppColors.background,
        body: IndexedStack(
          index: controller.currentIndex.value,
          children: _pages,
        ),
        bottomNavigationBar: Container(
          decoration: const BoxDecoration(
            border: Border(
              top: BorderSide(color: AppColors.border, width: 1),
            ),
          ),
          child: BottomNavigationBar(
            currentIndex: controller.currentIndex.value,
            onTap: controller.changeTab,
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.dashboard_outlined, size: 26),
                activeIcon: Icon(Icons.dashboard_rounded, size: 26),
                label: 'Beranda',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.storefront_outlined, size: 26),
                activeIcon: Icon(Icons.storefront_rounded, size: 26),
                label: 'Pelanggan',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.location_on_outlined, size: 26),
                activeIcon: Icon(Icons.location_on_rounded, size: 26),
                label: 'Kunjungan',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.assessment_outlined, size: 26),
                activeIcon: Icon(Icons.assessment_rounded, size: 26),
                label: 'Laporan',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
