import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../customer/view/customer_list_view.dart';
import '../../dashboard/view/dashboard_view.dart';
import '../../report/view/report_view.dart';
import '../../visit/view/visit_view.dart';
import '../controller/home_controller.dart';

/// Halaman wadah utama aplikasi **Sales Tracker**.
///
/// Menampilkan:
/// - **AppBar putih bersih** berisi sapaan nama sales dan tombol **Keluar**
///   (ikon + label teks Bahasa Indonesia yang jelas) dengan dialog konfirmasi.
/// - **Bottom Navigation Bar** yang tegas & mudah dibaca dengan 4 tab wajib:
///   `Dashboard`, `Customer`, `Kunjungan`, dan `Laporan` (ikon besar + label
///   teks selalu tampil, warna aktif `#930031`).
class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  static const List<Widget> _pages = [
    DashboardView(),
    CustomerListView(),
    VisitView(),
    ReportView(),
  ];

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.background,
          toolbarHeight: 68,
          titleSpacing: 16,
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Halo, ${controller.salesDisplayName}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTheme.pageTitle.copyWith(fontSize: 20),
              ),
              const SizedBox(height: 2),
              Text(
                controller.activeTabTitle,
                style: AppTheme.bodySecondary.copyWith(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          actions: [
            // Tombol Keluar: wajib menyertakan ikon + label teks jelas
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: TextButton.icon(
                onPressed: controller.confirmAndLogout,
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                    side: const BorderSide(
                      color: AppColors.border,
                      width: 1,
                    ),
                  ),
                ),
                icon: const Icon(Icons.logout_rounded, size: 22),
                label: Text(
                  'Keluar',
                  style: GoogleFonts.openSans(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ),
          ],
        ),
        body: IndexedStack(
          index: controller.currentIndex.value,
          children: _pages,
        ),
        bottomNavigationBar: Container(
          decoration: const BoxDecoration(
            color: AppColors.background,
            border: Border(
              top: BorderSide(color: AppColors.border, width: 1.5),
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.shadow,
                blurRadius: 8,
                offset: Offset(0, -2),
              ),
            ],
          ),
          child: SafeArea(
            top: false,
            child: BottomNavigationBar(
              currentIndex: controller.currentIndex.value,
              onTap: controller.changeTab,
              type: BottomNavigationBarType.fixed,
              backgroundColor: AppColors.background,
              selectedItemColor: AppColors.primary,
              unselectedItemColor: AppColors.textSecondary,
              showSelectedLabels: true,
              showUnselectedLabels: true,
              elevation: 0,
              iconSize: 28,
              selectedFontSize: 14,
              unselectedFontSize: 13.5,
              selectedLabelStyle: GoogleFonts.openSans(
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
              unselectedLabelStyle: GoogleFonts.openSans(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
              ),
              items: const [
                BottomNavigationBarItem(
                  icon: Padding(
                    padding: EdgeInsets.only(bottom: 4),
                    child: Icon(Icons.dashboard_outlined),
                  ),
                  activeIcon: Padding(
                    padding: EdgeInsets.only(bottom: 4),
                    child: Icon(Icons.dashboard_rounded),
                  ),
                  label: 'Dashboard',
                ),
                BottomNavigationBarItem(
                  icon: Padding(
                    padding: EdgeInsets.only(bottom: 4),
                    child: Icon(Icons.storefront_outlined),
                  ),
                  activeIcon: Padding(
                    padding: EdgeInsets.only(bottom: 4),
                    child: Icon(Icons.storefront_rounded),
                  ),
                  label: 'Customer',
                ),
                BottomNavigationBarItem(
                  icon: Padding(
                    padding: EdgeInsets.only(bottom: 4),
                    child: Icon(Icons.location_on_outlined),
                  ),
                  activeIcon: Padding(
                    padding: EdgeInsets.only(bottom: 4),
                    child: Icon(Icons.location_on_rounded),
                  ),
                  label: 'Kunjungan',
                ),
                BottomNavigationBarItem(
                  icon: Padding(
                    padding: EdgeInsets.only(bottom: 4),
                    child: Icon(Icons.assessment_outlined),
                  ),
                  activeIcon: Padding(
                    padding: EdgeInsets.only(bottom: 4),
                    child: Icon(Icons.assessment_rounded),
                  ),
                  label: 'Laporan',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
