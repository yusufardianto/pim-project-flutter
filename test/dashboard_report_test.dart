import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:sales_tracker/core/services/mock_api_service.dart';
import 'package:sales_tracker/core/services/pdf_report_service.dart';
import 'package:sales_tracker/modules/dashboard/controller/dashboard_controller.dart';
import 'package:sales_tracker/modules/report/controller/report_controller.dart';
import 'package:sales_tracker/modules/report/model/visit_report_item_model.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID', null);
  });

  group('DashboardController', () {
    test('memuat Top 5 produk terurut menurun & mendukung preset filter', () async {
      final api = MockApiService(simulatedDelay: Duration.zero);
      final controller = DashboardController(apiService: api);
      controller.onInit();

      await controller.applyPreset(DashboardDatePreset.today);
      expect(controller.topProducts.length, 5);
      for (var i = 0; i < controller.topProducts.length - 1; i++) {
        expect(
          controller.topProducts[i].totalQty,
          greaterThanOrEqualTo(controller.topProducts[i + 1].totalQty),
        );
      }

      await controller.applyPreset(DashboardDatePreset.all);
      expect(controller.periodLabel, 'Semua Periode');
      expect(controller.topProducts.length, 5);
    });
  });

  group('ReportController', () {
    test('mengurutkan A, B, C kronologis dan menghitung jarak Haversine antar kunjungan', () async {
      final api = MockApiService(simulatedDelay: Duration.zero);
      final controller = ReportController(apiService: api);
      controller.onInit();

      await controller.applyPreset(ReportDatePreset.last30Days);
      expect(controller.totalVisits, 3);
      expect(controller.reportItems.map((e) => e.sequenceLabel).toList(), [
        'A',
        'B',
        'C',
      ]);

      // Kunjungan pertama (A) tidak punya jarak sebelumnya
      expect(controller.reportItems[0].distanceFromPreviousMeters, isNull);

      // Kunjungan B dan C memiliki jarak positif (1–4 km)
      expect(controller.reportItems[1].previousSequenceLabel, 'A');
      expect(controller.reportItems[1].distanceFromPreviousMeters, greaterThan(1000));
      expect(controller.reportItems[2].previousSequenceLabel, 'B');
      expect(controller.reportItems[2].distanceFromPreviousMeters, greaterThan(1000));

      // Total jarak tempuh adalah penjumlahan A->B dan B->C
      final expectedTotal = controller.reportItems[1].distanceFromPreviousMeters! +
          controller.reportItems[2].distanceFromPreviousMeters!;
      expect(controller.totalDistanceMeters.value, closeTo(expectedTotal, 0.01));
    });

    test('VisitReportItemModel.indexToSequenceLabel mendukung A..Z dan AA', () {
      expect(VisitReportItemModel.indexToSequenceLabel(0), 'A');
      expect(VisitReportItemModel.indexToSequenceLabel(2), 'C');
      expect(VisitReportItemModel.indexToSequenceLabel(25), 'Z');
      expect(VisitReportItemModel.indexToSequenceLabel(26), 'AA');
    });

    test('PdfReportService menghasilkan dokumen PDF tabel yang valid', () async {
      final api = MockApiService(simulatedDelay: Duration.zero);
      final controller = ReportController(apiService: api);
      controller.onInit();
      await controller.applyPreset(ReportDatePreset.last30Days);

      final pdfService = PdfReportService();
      final bytes = await pdfService.generateVisitsReportPdf(
        items: controller.reportItems.toList(),
        periodLabel: controller.periodLabel,
        totalDistanceLabel: controller.formattedTotalDistance,
        salesName: 'Budi Santoso',
      );

      expect(bytes.length, greaterThan(500));
      // Validasi header standar file PDF (%PDF-)
      expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
    });
  });
}
