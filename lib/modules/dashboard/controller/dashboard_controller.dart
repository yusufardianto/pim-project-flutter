import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/services/api_service.dart';
import '../../../core/utils/date_utils.dart';
import '../../../global_widgets/app_feedback.dart';
import '../model/top_product_model.dart';

/// Preset filter cepat rentang tanggal pada Dashboard.
enum DashboardDatePreset {
  today,
  last7Days,
  last30Days,
  all,
  custom,
}

/// Controller modul Dashboard (Top 5 Produk Terjual Paling Banyak).
///
/// Mengelola rentang tanggal filter, preset cepat (`Hari Ini`, `7 Hari`,
/// `30 Hari`, `Semua`), dan pengambilan agregasi Top 5 dari [ApiService].
class DashboardController extends GetxController {
  DashboardController({ApiService? apiService})
      : _apiService = apiService ?? Get.find<ApiService>();

  final ApiService _apiService;

  /// Rentang tanggal aktif untuk query Top 5 produk.
  late final Rx<DateTime> startDate;
  late final Rx<DateTime> endDate;

  /// Preset filter yang sedang aktif.
  final Rx<DashboardDatePreset> selectedPreset =
      DashboardDatePreset.last30Days.obs;

  /// Daftar maksimal 5 produk dengan jumlah terjual tertinggi.
  final RxList<TopProductModel> topProducts = <TopProductModel>[].obs;

  /// Status loading saat memuat data grafik & peringkat.
  final RxBool isLoading = false.obs;

  /// Label periode yang mudah dibaca di header Dashboard.
  String get periodLabel {
    if (selectedPreset.value == DashboardDatePreset.all) {
      return 'Semua Periode';
    }
    final start = AppDateUtils.formatDateShort(startDate.value);
    final end = AppDateUtils.formatDateShort(endDate.value);
    if (start == end) {
      return start;
    }
    return '$start – $end';
  }

  /// Total akumulasi qty dari Top 5 produk pada periode aktif.
  int get totalTopQty =>
      topProducts.fold(0, (sum, item) => sum + item.totalQty);

  @override
  void onInit() {
    super.onInit();
    final now = DateTime.now();
    final todayEnd = DateTime(now.year, now.month, now.day, 23, 59, 59);
    final defaultStart =
        DateTime(now.year, now.month, now.day).subtract(const Duration(days: 29));

    startDate = defaultStart.obs;
    endDate = todayEnd.obs;

    fetchTopProducts();
  }

  /// Menerapkan salah satu preset cepat (`Hari Ini`, `7 Hari`, `30 Hari`, `Semua`).
  Future<void> applyPreset(DashboardDatePreset preset) async {
    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);
    final todayEnd = DateTime(now.year, now.month, now.day, 23, 59, 59);

    selectedPreset.value = preset;
    switch (preset) {
      case DashboardDatePreset.today:
        startDate.value = todayStart;
        endDate.value = todayEnd;
        break;
      case DashboardDatePreset.last7Days:
        startDate.value = todayStart.subtract(const Duration(days: 6));
        endDate.value = todayEnd;
        break;
      case DashboardDatePreset.last30Days:
        startDate.value = todayStart.subtract(const Duration(days: 29));
        endDate.value = todayEnd;
        break;
      case DashboardDatePreset.all:
        startDate.value = DateTime(2020, 1, 1);
        endDate.value = todayEnd;
        break;
      case DashboardDatePreset.custom:
        break;
    }

    await fetchTopProducts();
  }

  /// Menerapkan rentang tanggal khusus hasil pilihan dari `showDateRangePicker`.
  Future<void> applyCustomDateRange(DateTimeRange range) async {
    selectedPreset.value = DashboardDatePreset.custom;
    startDate.value =
        DateTime(range.start.year, range.start.month, range.start.day);
    endDate.value = DateTime(
      range.end.year,
      range.end.month,
      range.end.day,
      23,
      59,
      59,
    );
    await fetchTopProducts();
  }

  /// Memuat Top 5 produk terjual dari [ApiService].
  Future<void> fetchTopProducts() async {
    isLoading.value = true;
    try {
      final result = await _apiService.getTop5Products(
        startDate.value,
        endDate.value,
      );
      topProducts.assignAll(result);
    } catch (error) {
      final message = error.toString().replaceFirst('Exception: ', '');
      AppFeedback.showError(
        title: 'Gagal Memuat Dashboard',
        message: message,
      );
    } finally {
      isLoading.value = false;
    }
  }
}
