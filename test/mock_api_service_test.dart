import 'package:flutter_test/flutter_test.dart';
import 'package:sales_tracker/core/services/mock_api_service.dart';
import 'package:sales_tracker/core/utils/distance_utils.dart';
import 'package:sales_tracker/modules/auth/model/user_model.dart';
import 'package:sales_tracker/modules/customer/model/customer_model.dart';
import 'package:sales_tracker/modules/dashboard/model/top_product_model.dart';
import 'package:sales_tracker/modules/visit/model/master_item_model.dart';
import 'package:sales_tracker/modules/visit/model/visit_item_model.dart';
import 'package:sales_tracker/modules/visit/model/visit_model.dart';

void main() {
  group('Models JSON & copyWith', () {
    test('UserModel, CustomerModel, MasterItemModel, VisitItemModel, VisitModel, TopProductModel round-trip', () {
      const user = UserModel(
        id: 'u1',
        name: 'Budi',
        email: 'sales@demo.com',
        role: 'sales',
      );
      expect(UserModel.fromJson(user.toJson()).copyWith(name: 'Andi').name, 'Andi');

      final customer = CustomerModel(
        id: 'c1',
        name: 'Apotek Maju',
        address: 'Jl. Darmo',
        city: 'Surabaya',
        contactPerson: 'Pak Agus',
        createdBy: 'u1',
        createdAt: DateTime(2026, 12, 19),
      );
      expect(CustomerModel.fromJson(customer.toJson()).city, 'Surabaya');

      const master = MasterItemModel(
        code: 'J1.2.ALK.03',
        name: 'ALKOHOL 70% @1000 ML',
        unit: 'BTL',
        brand: 'PIM',
      );
      expect(MasterItemModel.fromJson(master.toJson()).code, 'J1.2.ALK.03');

      const visitItem = VisitItemModel(
        id: 'vi1',
        visitId: 'v1',
        itemCode: 'J1.2.ALK.03',
        itemName: 'ALKOHOL 70% @1000 ML',
        unit: 'BTL',
        brand: 'PIM',
        qty: 10,
      );
      expect(VisitItemModel.fromJson(visitItem.toJson()).qty, 10);

      final visit = VisitModel(
        id: 'v1',
        userId: 'u1',
        customerId: 'c1',
        customerName: 'Apotek Maju',
        customerCity: 'Surabaya',
        checkInAt: DateTime(2026, 12, 19, 8, 30),
        checkInLat: -7.2892,
        checkInLng: 112.7344,
        items: const [visitItem],
      );
      final parsedVisit = VisitModel.fromJson(visit.toJson());
      expect(parsedVisit.isActive, isTrue);
      expect(parsedVisit.totalQty, 10);

      const top = TopProductModel(
        itemCode: 'J1.2.ALK.03',
        itemName: 'ALKOHOL 70% @1000 ML',
        brand: 'PIM',
        unit: 'BTL',
        totalQty: 55,
      );
      expect(TopProductModel.fromJson(top.toJson()).totalQty, 55);
    });
  });

  group('MockApiService', () {
    late MockApiService api;

    setUp(() {
      api = MockApiService(simulatedDelay: Duration.zero);
    });

    test('login menerima akun demo sales@demo.com / 123456 dan menolak kredensial salah', () async {
      final user = await api.login(
        email: MockApiService.demoEmail,
        password: MockApiService.demoPassword,
      );
      expect(user.email, 'sales@demo.com');
      expect(await api.getCurrentUser(), isNotNull);

      await api.logout();
      expect(await api.getCurrentUser(), isNull);

      expect(
        () => api.login(email: 'salah@demo.com', password: '000'),
        throwsException,
      );
    });

    test('seed memiliki tepat 8 Master Item sesuai daftar resmi', () async {
      final items = await api.getMasterItems();
      expect(items.length, 8);
      expect(items.map((e) => e.code).toList(), [
        'J1.2.ALK.03',
        'J4.2.PCT.02',
        'J4.2.PCD.02',
        'J4.2.PLD.02',
        'J5.6.PCT.01',
        'J1.2.ALK.01',
        'J4.2.PPA.02',
        'J4.2.PMM.02',
      ]);
    });

    test('seed memiliki 4 customer Surabaya dan 3 kunjungan selesai berjarak 1–4 km', () async {
      final customers = await api.getCustomers();
      expect(customers.length, 4);
      expect(customers.every((c) => c.city == 'Surabaya'), isTrue);

      final today = DateTime.now();
      final visits = await api.getVisitsReport(today, today);
      expect(visits.length, 3);
      expect(visits.every((v) => !v.isActive), isTrue);

      // Pastikan jarak antar kunjungan berada di kisaran realistis 1–4 km
      for (var i = 0; i < visits.length - 1; i++) {
        final meters = DistanceUtils.calculateDistanceInMeters(
          startLat: visits[i].checkInLat,
          startLng: visits[i].checkInLng,
          endLat: visits[i + 1].checkInLat,
          endLng: visits[i + 1].checkInLng,
        );
        expect(meters, greaterThanOrEqualTo(1000));
        expect(meters, lessThanOrEqualTo(4000));
      }

      // Pastikan Top 5 produk langsung terisi dan terurut menurun
      final top5 = await api.getTop5Products(today, today);
      expect(top5.length, 5);
      for (var i = 0; i < top5.length - 1; i++) {
        expect(top5[i].totalQty, greaterThanOrEqualTo(top5[i + 1].totalQty));
      }
    });

    test('alur check-in, update kompetitor, upsert & delete item, dan check-out berjalan', () async {
      await api.login(
        email: MockApiService.demoEmail,
        password: MockApiService.demoPassword,
      );

      final customers = await api.getCustomers();
      final masterItems = await api.getMasterItems();

      final active = await api.checkIn(
        customer: customers.last,
        lat: -7.2830,
        lng: 112.6900,
      );
      expect((await api.getActiveVisit())?.id, active.id);

      final withComp = await api.updateCompetitorProducts(
        visitId: active.id,
        competitorProducts: 'Produk X diskon 10%',
      );
      expect(withComp.competitorProducts, 'Produk X diskon 10%');

      final withItem = await api.upsertVisitItem(
        visitId: active.id,
        item: masterItems.first,
        qty: 5,
      );
      expect(withItem.items.length, 1);
      expect(withItem.items.first.qty, 5);

      // Update qty item yang sama (upsert)
      final updatedItem = await api.upsertVisitItem(
        visitId: active.id,
        item: masterItems.first,
        qty: 12,
      );
      expect(updatedItem.items.length, 1);
      expect(updatedItem.items.first.qty, 12);

      // Hapus item
      final afterDelete = await api.deleteVisitItem(
        visitId: active.id,
        visitItemId: updatedItem.items.first.id,
      );
      expect(afterDelete.items, isEmpty);

      // Check-out
      final finished = await api.checkOut(
        visitId: active.id,
        lat: -7.2831,
        lng: 112.6901,
      );
      expect(finished.isActive, isFalse);
      expect(await api.getActiveVisit(), isNull);
    });
  });
}
