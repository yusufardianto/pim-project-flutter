import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:sales_tracker/core/utils/date_utils.dart';
import 'package:sales_tracker/core/utils/distance_utils.dart';
import 'package:sales_tracker/core/utils/validators.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID', null);
  });

  group('DistanceUtils', () {
    test('formatDistance memformat meter dan kilometer sesuai standar Indonesia', () {
      expect(DistanceUtils.formatDistance(350), '350 m');
      expect(DistanceUtils.formatDistance(1250), '1,25 km');
    });

    test('calculateDistanceInMeters mengembalikan 0 untuk titik yang sama', () {
      final meters = DistanceUtils.calculateDistanceInMeters(
        startLat: -6.200000,
        startLng: 106.816666,
        endLat: -6.200000,
        endLng: 106.816666,
      );
      expect(meters, 0.0);
    });
  });

  group('AppDateUtils', () {
    test('formatDateTime memformat tanggal dan jam Bahasa Indonesia', () {
      final sampleDate = DateTime(2026, 12, 21, 9, 15);
      final formatted = AppDateUtils.formatDateTime(sampleDate);
      expect(formatted, 'Senin, 21 Des 2026 • 09:15 WIB');
    });
  });

  group('AppValidators', () {
    test('required menolak string kosong', () {
      expect(AppValidators.required('', fieldName: 'Nama Toko'), isNotNull);
      expect(AppValidators.required('Toko Maju', fieldName: 'Nama Toko'), isNull);
    });

    test('email memvalidasi format email', () {
      expect(AppValidators.email('bukan-email'), isNotNull);
      expect(AppValidators.email('sales@pim.co.id'), isNull);
    });

    test('positiveNumber menolak 0 dan negatif, menerima > 0', () {
      expect(AppValidators.positiveNumber('0'), isNotNull);
      expect(AppValidators.positiveNumber('-5'), isNotNull);
      expect(AppValidators.positiveNumber('abc'), isNotNull);
      expect(AppValidators.positiveNumber('12,5'), isNull);
    });
  });
}
