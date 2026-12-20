import 'package:flutter_test/flutter_test.dart';
import 'package:sales_tracker/core/services/media_service.dart';
import 'package:sales_tracker/core/services/mock_api_service.dart';
import 'package:sales_tracker/modules/customer/controller/customer_controller.dart';

void main() {
  group('CustomerController', () {
    late MockApiService apiService;
    late CustomerController controller;

    setUp(() {
      apiService = MockApiService(simulatedDelay: Duration.zero);
      controller = CustomerController(
        apiService: apiService,
        mediaService: MediaService(),
      );
    });

    tearDown(() {
      controller.onClose();
    });

    test('fetchCustomers memuat 4 customer Surabaya dan filter real-time bekerja', () async {
      await controller.fetchCustomers();
      expect(controller.customers.length, 4);
      expect(controller.filteredCustomers.length, 4);

      // Cari berdasarkan nama toko
      controller.updateSearchQuery('Kencana');
      expect(controller.filteredCustomers.length, 1);
      expect(controller.filteredCustomers.first.name, 'Apotek Kencana Farma');

      // Cari berdasarkan kota
      controller.updateSearchQuery('surabaya');
      expect(controller.filteredCustomers.length, 4);

      // Cari yang tidak cocok
      controller.updateSearchQuery('Bandung');
      expect(controller.filteredCustomers, isEmpty);
    });
  });
}
