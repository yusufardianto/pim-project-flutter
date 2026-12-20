import 'package:get/get.dart';

import '../../modules/auth/controller/auth_controller.dart';
import '../../modules/auth/view/login_view.dart';
import '../../modules/auth/view/splash_view.dart';
import '../../modules/customer/controller/customer_controller.dart';
import '../../modules/customer/view/customer_form_view.dart';
import '../../modules/customer/view/customer_list_view.dart';
import '../../modules/dashboard/controller/dashboard_controller.dart';
import '../../modules/dashboard/view/dashboard_view.dart';
import '../../modules/home/controller/home_controller.dart';
import '../../modules/home/view/home_view.dart';
import '../../modules/report/controller/report_controller.dart';
import '../../modules/report/view/report_map_view.dart';
import '../../modules/report/view/report_view.dart';
import '../../modules/visit/controller/visit_controller.dart';
import '../../modules/visit/view/visit_view.dart';
import 'app_routes.dart';

/// Pemetaan antara nama rute ([AppRoutes]) dengan halaman (`View`) dan
/// injeksi controller (`BindingsBuilder`) menggunakan GetX.
abstract final class AppPages {
  /// Rute awal yang dibuka pertama kali saat aplikasi dijalankan.
  static const String initial = AppRoutes.splash;

  /// Daftar seluruh halaman terdaftar pada `GetMaterialApp`.
  static final List<GetPage<dynamic>> pages = [
    GetPage(
      name: AppRoutes.splash,
      page: () => const SplashView(),
    ),
    GetPage(
      name: AppRoutes.login,
      page: () => const LoginView(),
      binding: BindingsBuilder(() {
        Get.lazyPut<AuthController>(() => AuthController());
      }),
    ),
    GetPage(
      name: AppRoutes.home,
      page: () => const HomeView(),
      binding: BindingsBuilder(() {
        Get.lazyPut<HomeController>(() => HomeController());
        Get.lazyPut<DashboardController>(() => DashboardController());
        Get.lazyPut<CustomerController>(() => CustomerController());
        Get.lazyPut<VisitController>(() => VisitController());
        Get.lazyPut<ReportController>(() => ReportController());
      }),
    ),
    GetPage(
      name: AppRoutes.dashboard,
      page: () => const DashboardView(),
      binding: BindingsBuilder(() {
        Get.lazyPut<DashboardController>(() => DashboardController());
      }),
    ),
    GetPage(
      name: AppRoutes.customer,
      page: () => const CustomerListView(),
      binding: BindingsBuilder(() {
        Get.lazyPut<CustomerController>(() => CustomerController());
      }),
    ),
    GetPage(
      name: AppRoutes.customerForm,
      page: () => const CustomerFormView(),
      binding: BindingsBuilder(() {
        if (!Get.isRegistered<CustomerController>()) {
          Get.lazyPut<CustomerController>(() => CustomerController());
        }
      }),
    ),
    GetPage(
      name: AppRoutes.visit,
      page: () => const VisitView(),
      binding: BindingsBuilder(() {
        Get.lazyPut<VisitController>(() => VisitController());
      }),
    ),
    GetPage(
      name: AppRoutes.report,
      page: () => const ReportView(),
      binding: BindingsBuilder(() {
        Get.lazyPut<ReportController>(() => ReportController());
      }),
    ),
    GetPage(
      name: AppRoutes.reportMap,
      page: () => const ReportMapView(),
      binding: BindingsBuilder(() {
        if (!Get.isRegistered<ReportController>()) {
          Get.lazyPut<ReportController>(() => ReportController());
        }
      }),
    ),
  ];
}
