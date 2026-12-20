import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/services/api_service.dart';
import '../../../core/services/pdf_report_service.dart';
import '../../../core/utils/date_utils.dart';
import '../../../core/utils/distance_utils.dart';
import '../../../global_widgets/app_feedback.dart';
import '../model/visit_report_item_model.dart';

/// Preset filter cepat rentang tanggal pada modul Laporan.
enum ReportDatePreset {
  today,
  last7Days,
  last30Days,
  all,
  custom,
}

/// Controller modul Laporan Check-In/Out & Jarak Antar Kunjungan.
///
/// Bertanggung jawab untuk:
/// - Mengambil daftar kunjungan dalam rentang tanggal dari [ApiService].
/// - Mengurutkan kunjungan secara kronologis (`checkInAt ASC`).
/// - Menghitung jarak antar titik Check-In berurutan (A -> B -> C ...) dengan
///   rumus Haversine ([DistanceUtils]) serta total jarak tempuh.
class ReportController extends GetxController {
  ReportController({
    ApiService? apiService,
    PdfReportService? pdfReportService,
  })  : _apiService = apiService ?? Get.find<ApiService>(),
        _pdfReportService = pdfReportService ?? PdfReportService();

  final ApiService _apiService;
  final PdfReportService _pdfReportService;

  late final Rx<DateTime> startDate;
  late final Rx<DateTime> endDate;

  /// Default 30 hari agar data dummy langsung tampil saat membuka tab Laporan.
  final Rx<ReportDatePreset> selectedPreset = ReportDatePreset.last30Days.obs;

  /// Daftar kunjungan berurutan (A, B, C, ...) lengkap dengan jarak antar titik.
  final RxList<VisitReportItemModel> reportItems = <VisitReportItemModel>[].obs;

  /// Total jarak tempuh gabungan antar seluruh kunjungan (dalam meter).
  final RxDouble totalDistanceMeters = 0.0.obs;

  /// Status loading saat memuat laporan.
  final RxBool isLoading = false.obs;

  /// Status loading terpisah untuk tombol Unduh PDF dan Bagikan PDF.
  final RxBool isDownloadingPdf = false.obs;
  final RxBool isSharingPdf = false.obs;

  /// Bernilai `true` jika salah satu proses export PDF sedang berjalan.
  bool get isExportingPdf => isDownloadingPdf.value || isSharingPdf.value;

  /// Jumlah total kunjungan pada periode terpilih.
  int get totalVisits => reportItems.length;

  /// Total jarak tempuh dalam format Bahasa Indonesia (misal `"5,37 km"`).
  String get formattedTotalDistance =>
      DistanceUtils.formatDistance(totalDistanceMeters.value);

  /// Label periode yang tampil pada header laporan.
  String get periodLabel {
    if (selectedPreset.value == ReportDatePreset.all) {
      return 'Semua Periode';
    }
    final start = AppDateUtils.formatDateShort(startDate.value);
    final end = AppDateUtils.formatDateShort(endDate.value);
    return start == end ? start : '$start – $end';
  }

  @override
  void onInit() {
    super.onInit();
    final now = DateTime.now();
    final todayEnd = DateTime(now.year, now.month, now.day, 23, 59, 59);
    final defaultStart =
        DateTime(now.year, now.month, now.day).subtract(const Duration(days: 29));

    startDate = defaultStart.obs;
    endDate = todayEnd.obs;

    fetchVisitsReport();
  }

  /// Menerapkan preset cepat filter tanggal.
  Future<void> applyPreset(ReportDatePreset preset) async {
    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);
    final todayEnd = DateTime(now.year, now.month, now.day, 23, 59, 59);

    selectedPreset.value = preset;
    switch (preset) {
      case ReportDatePreset.today:
        startDate.value = todayStart;
        endDate.value = todayEnd;
        break;
      case ReportDatePreset.last7Days:
        startDate.value = todayStart.subtract(const Duration(days: 6));
        endDate.value = todayEnd;
        break;
      case ReportDatePreset.last30Days:
        startDate.value = todayStart.subtract(const Duration(days: 29));
        endDate.value = todayEnd;
        break;
      case ReportDatePreset.all:
        startDate.value = DateTime(2020, 1, 1);
        endDate.value = todayEnd;
        break;
      case ReportDatePreset.custom:
        break;
    }

    await fetchVisitsReport();
  }

  /// Menerapkan rentang tanggal khusus dari `showDateRangePicker`.
  Future<void> applyCustomDateRange(DateTimeRange range) async {
    selectedPreset.value = ReportDatePreset.custom;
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
    await fetchVisitsReport();
  }

  /// Mengambil laporan kunjungan, mengurutkan kronologis `checkInAt ASC`, dan
  /// menghitung jarak Haversine berurutan (A -> B -> C ...).
  Future<void> fetchVisitsReport() async {
    isLoading.value = true;
    try {
      final rawVisits = await _apiService.getVisitsReport(
        startDate.value,
        endDate.value,
      );

      // Pastikan urutan kronologis checkInAt ASC
      final sorted = List.of(rawVisits)
        ..sort((a, b) => a.checkInAt.compareTo(b.checkInAt));

      final builtItems = <VisitReportItemModel>[];
      var accumulatedMeters = 0.0;

      for (var i = 0; i < sorted.length; i++) {
        final current = sorted[i];
        final seqLabel = VisitReportItemModel.indexToSequenceLabel(i);

        double? distanceFromPrev;
        String? prevLabel;

        if (i > 0) {
          final prev = sorted[i - 1];
          prevLabel = VisitReportItemModel.indexToSequenceLabel(i - 1);
          distanceFromPrev = DistanceUtils.calculateDistanceInMeters(
            startLat: prev.checkInLat,
            startLng: prev.checkInLng,
            endLat: current.checkInLat,
            endLng: current.checkInLng,
          );
          accumulatedMeters += distanceFromPrev;
        }

        builtItems.add(
          VisitReportItemModel(
            visit: current,
            sequenceLabel: seqLabel,
            previousSequenceLabel: prevLabel,
            distanceFromPreviousMeters: distanceFromPrev,
          ),
        );
      }

      reportItems.assignAll(builtItems);
      totalDistanceMeters.value = accumulatedMeters;
    } catch (error) {
      final message = error.toString().replaceFirst('Exception: ', '');
      AppFeedback.showError(
        title: 'Gagal Memuat Laporan',
        message: message,
      );
    } finally {
      isLoading.value = false;
    }
  }

  /// Membuka halaman peta rute penuh ([ReportMapView]).
  void openRouteMap() {
    if (reportItems.isEmpty) {
      AppFeedback.showInfo(
        title: 'Belum Ada Titik Kunjungan',
        message: 'Tidak ada data kunjungan pada periode ini untuk ditampilkan di peta.',
      );
      return;
    }
    Get.toNamed(AppRoutes.reportMap);
  }

  /// Membuat dokumen PDF tabel laporan lalu membuka pratinjau Unduh / Cetak.
  Future<void> downloadPdfReport() async {
    await _exportPdf(shareDirectly: false);
  }

  /// Membuat dokumen PDF tabel laporan lalu membuka Share Sheet (WA / Sosmed).
  Future<void> sharePdfReport() async {
    await _exportPdf(shareDirectly: true);
  }

  Future<void> _exportPdf({required bool shareDirectly}) async {
    if (reportItems.isEmpty) {
      AppFeedback.showInfo(
        title: 'Belum Ada Data Laporan',
        message: 'Tidak ada kunjungan pada periode ini untuk dibuatkan PDF.',
      );
      return;
    }

    if (shareDirectly) {
      isSharingPdf.value = true;
    } else {
      isDownloadingPdf.value = true;
    }

    try {
      final user = await _apiService.getCurrentUser();
      final salesName = user?.name ?? 'Sales';
      final fileName = _pdfReportService.buildFileName();

      final pdfBytes = await _pdfReportService.generateVisitsReportPdf(
        items: reportItems.toList(),
        periodLabel: periodLabel,
        totalDistanceLabel: formattedTotalDistance,
        salesName: salesName,
      );

      if (shareDirectly) {
        await _pdfReportService.sharePdf(
          pdfBytes: pdfBytes,
          fileName: fileName,
          shareText:
              'Laporan Kunjungan Sales ($salesName) — Periode: $periodLabel',
        );
      } else {
        final savedFile = await _pdfReportService.savePdfToDevice(
          pdfBytes: pdfBytes,
          fileName: fileName,
        );
        AppFeedback.showSuccess(
          title: 'PDF Berhasil Diunduh',
          message: 'File tersimpan di:\n${savedFile.path}',
        );
      }
    } on MissingPluginException {
      AppFeedback.showError(
        title: 'Perlu Build Ulang Aplikasi',
        message: 'Plugin PDF belum termuat. Mohon hentikan aplikasi lalu '
            'jalankan ulang "flutter run" (bukan Hot Reload).',
      );
    } catch (error) {
      final message = error.toString().replaceFirst('Exception: ', '');
      AppFeedback.showError(
        title: 'Gagal Membuat PDF',
        message: message,
      );
    } finally {
      isDownloadingPdf.value = false;
      isSharingPdf.value = false;
    }
  }
}
