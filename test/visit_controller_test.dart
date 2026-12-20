import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sales_tracker/core/services/location_service.dart';
import 'package:sales_tracker/core/services/mock_api_service.dart';
import 'package:sales_tracker/modules/visit/controller/visit_controller.dart';

class _FakeLocationService extends LocationService {
  @override
  Future<Position> getCurrentPosition() async {
    return Position(
      latitude: -7.2830,
      longitude: 112.6900,
      timestamp: DateTime(2026, 12, 19, 11, 0),
      accuracy: 10.0,
      altitude: 0.0,
      altitudeAccuracy: 0.0,
      heading: 0.0,
      headingAccuracy: 0.0,
      speed: 0.0,
      speedAccuracy: 0.0,
    );
  }
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  tearDown(() {
    Get.reset();
  });

  group('VisitController', () {
    testWidgets(
      'alur lengkap initialize, check-in, simpan saingan, tambah/ubah/hapus item',
      (tester) async {
        await tester.pumpWidget(
          const GetMaterialApp(home: Scaffold(body: SizedBox())),
        );

        final api = MockApiService(simulatedDelay: Duration.zero);
        final location = _FakeLocationService();
        final controller = VisitController(
          apiService: api,
          locationService: location,
        );

        await controller.initializeVisitData();
        expect(controller.activeVisit.value, isNull);
        expect(controller.customers.length, 4);
        expect(controller.masterItems.length, 8);
        expect(controller.hasLocation, isTrue);

        // Check-In
        final customer = controller.customers.first;
        await controller.startCheckIn(customer);
        await tester.pump();
        expect(controller.activeVisit.value, isNotNull);
        expect(controller.activeVisit.value!.customerId, customer.id);

        // Simpan produk saingan
        await controller.saveCompetitorProducts('Sirup kompetitor promo 5%');
        await tester.pump();
        expect(
          controller.activeVisit.value!.competitorProducts,
          'Sirup kompetitor promo 5%',
        );

        // Tambah item
        final item = controller.masterItems.first;
        final added = await controller.addOrUpdateItem(item, 6);
        await tester.pump();
        expect(added, isTrue);
        expect(controller.activeVisit.value!.items.length, 1);
        expect(controller.activeVisit.value!.items.first.qty, 6);

        // Ubah qty item yang sama
        final updated = await controller.addOrUpdateItem(item, 15);
        await tester.pump();
        expect(updated, isTrue);
        expect(controller.activeVisit.value!.items.first.qty, 15);

        // Hapus item berdasarkan itemCode
        await controller.removeItem(item.code);
        await tester.pump();
        expect(controller.activeVisit.value!.items, isEmpty);

        // Bersihkan timer snackbar & controller
        controller.onClose();
        await tester.pump(const Duration(seconds: 5));
      },
    );
  });
}
