import 'package:get/get.dart';

/// Controller modul Dashboard (kerangka Tahap 1).
class DashboardController extends GetxController {
  /// Tanggal hari ini untuk ditampilkan pada header beranda.
  final Rx<DateTime> today = DateTime.now().obs;
}
