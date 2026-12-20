import '../../modules/auth/model/user_model.dart';
import '../../modules/customer/model/customer_model.dart';
import '../../modules/dashboard/model/top_product_model.dart';
import '../../modules/visit/model/master_item_model.dart';
import '../../modules/visit/model/visit_item_model.dart';
import '../../modules/visit/model/visit_model.dart';
import 'api_service.dart';

/// Implementasi tiruan (in-memory) dari [ApiService] untuk pengembangan & uji UI.
///
/// Sudah dilengkapi:
/// - Akun demo (`sales@demo.com` / `123456`)
/// - 8 Master Item resmi brand PIM
/// - 4 Customer dummy di area Surabaya
/// - 3 Kunjungan selesai berurutan dengan jarak 1–4 km dan item order realistis
///   agar Dashboard Top 5 & Laporan Rute langsung hidup saat dijalankan.
class MockApiService implements ApiService {
  MockApiService({this.simulatedDelay = const Duration(milliseconds: 300)}) {
    _seedInitialData();
  }

  /// Jeda simulasi jaringan agar indikator loading di UI bisa diuji secara nyata.
  /// Pada unit test dapat diisi `Duration.zero`.
  final Duration simulatedDelay;

  /// Kredensial akun demo resmi.
  static const String demoEmail = 'sales@demo.com';
  static const String demoPassword = '123456';

  static const UserModel _demoUser = UserModel(
    id: 'user-sales-01',
    name: 'Budi Santoso',
    email: demoEmail,
    role: 'sales',
  );

  UserModel? _currentUser;
  final List<CustomerModel> _customers = [];
  final List<MasterItemModel> _masterItems = [];
  final List<VisitModel> _visits = [];
  int _sequence = 100;

  String _nextId(String prefix) {
    _sequence += 1;
    return '$prefix-$_sequence';
  }

  Future<void> _delay() async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
  }

  // ---------------------------------------------------------------------------
  // Seed Data Awal
  // ---------------------------------------------------------------------------

  void _seedInitialData() {
    // 1. Seed 8 Master Item resmi
    _masterItems.addAll(const [
      MasterItemModel(
        code: 'J1.2.ALK.03',
        name: 'ALKOHOL 70% @1000 ML',
        unit: 'BTL',
        brand: 'PIM',
      ),
      MasterItemModel(
        code: 'J4.2.PCT.02',
        name: 'PARACETAMOL SIRUP OGB @60 ML - 48 BTL',
        unit: 'BTL',
        brand: 'PIM',
      ),
      MasterItemModel(
        code: 'J4.2.PCD.02',
        name: 'PIMTRAKOL RASA CHERRY @60 ML - 48 BTL',
        unit: 'BTL',
        brand: 'PIM',
      ),
      MasterItemModel(
        code: 'J4.2.PLD.02',
        name: 'PIMTRAKOL RASA LEMON @60 ML - 48 BTL',
        unit: 'BTL',
        brand: 'PIM',
      ),
      MasterItemModel(
        code: 'J5.6.PCT.01',
        name: 'PARACETAMOL 500 MG 10 STRIP @10 KAP',
        unit: 'DOS',
        brand: 'PIM',
      ),
      MasterItemModel(
        code: 'J1.2.ALK.01',
        name: 'ALKOHOL 70% @100 ML',
        unit: 'BTL',
        brand: 'PIM',
      ),
      MasterItemModel(
        code: 'J4.2.PPA.02',
        name: 'PIMACOLIN PLUS RASA APEL @60 ML',
        unit: 'BTL',
        brand: 'PIM',
      ),
      MasterItemModel(
        code: 'J4.2.PMM.02',
        name: 'PIMACOLIN RASA MILK @60 ML',
        unit: 'BTL',
        brand: 'PIM',
      ),
    ]);

    final now = DateTime.now();
    final todayBase = DateTime(now.year, now.month, now.day);

    // 2. Seed 4 Dummy Customer di Surabaya
    _customers.addAll([
      CustomerModel(
        id: 'cust-01',
        name: 'Apotek Sehat Sentosa',
        address: 'Jl. Raya Darmo No. 112, Wonokromo',
        city: 'Surabaya',
        contactPerson: 'Bpk. Hendra Wijaya',
        createdBy: _demoUser.id,
        createdAt: todayBase.subtract(const Duration(days: 14)),
      ),
      CustomerModel(
        id: 'cust-02',
        name: 'Apotek Kencana Farma',
        address: 'Jl. Basuki Rahmat No. 78, Genteng',
        city: 'Surabaya',
        contactPerson: 'Ibu Ratna Dewi',
        createdBy: _demoUser.id,
        createdAt: todayBase.subtract(const Duration(days: 10)),
      ),
      CustomerModel(
        id: 'cust-03',
        name: 'Toko Obat Sumber Waras',
        address: 'Jl. Kertajaya No. 145, Gubeng',
        city: 'Surabaya',
        contactPerson: 'Bpk. Agus Prasetyo',
        createdBy: _demoUser.id,
        createdAt: todayBase.subtract(const Duration(days: 7)),
      ),
      CustomerModel(
        id: 'cust-04',
        name: 'Apotek Mitra Keluarga',
        address: 'Jl. HR. Muhammad No. 54, Dukuh Pakis',
        city: 'Surabaya',
        contactPerson: 'Ibu Sri Wahyuni',
        createdBy: _demoUser.id,
        createdAt: todayBase.subtract(const Duration(days: 3)),
      ),
    ]);

    // 3. Seed 3 Dummy Kunjungan selesai berurutan di Surabaya (jarak 1–4 km)
    //    - Darmo (-7.2892, 112.7344) -> Basuki Rahmat (-7.2654, 112.7418) : ~2,77 km
    //    - Basuki Rahmat -> Kertajaya (-7.2788, 112.7612)                 : ~2,60 km
    _visits.addAll([
      VisitModel(
        id: 'visit-01',
        userId: _demoUser.id,
        customerId: 'cust-01',
        customerName: 'Apotek Sehat Sentosa',
        customerAddress: 'Jl. Raya Darmo No. 112, Wonokromo',
        customerCity: 'Surabaya',
        checkInAt: todayBase.add(const Duration(hours: 8, minutes: 30)),
        checkInLat: -7.2892,
        checkInLng: 112.7344,
        checkOutAt: todayBase.add(const Duration(hours: 9, minutes: 5)),
        checkOutLat: -7.2890,
        checkOutLng: 112.7346,
        competitorProducts: 'Obat batuk sirup merek lain promo beli 10 gratis 1',
        items: const [
          VisitItemModel(
            id: 'vi-01',
            visitId: 'visit-01',
            itemCode: 'J4.2.PCD.02',
            itemName: 'PIMTRAKOL RASA CHERRY @60 ML - 48 BTL',
            unit: 'BTL',
            brand: 'PIM',
            qty: 24,
          ),
          VisitItemModel(
            id: 'vi-02',
            visitId: 'visit-01',
            itemCode: 'J1.2.ALK.01',
            itemName: 'ALKOHOL 70% @100 ML',
            unit: 'BTL',
            brand: 'PIM',
            qty: 30,
          ),
          VisitItemModel(
            id: 'vi-03',
            visitId: 'visit-01',
            itemCode: 'J5.6.PCT.01',
            itemName: 'PARACETAMOL 500 MG 10 STRIP @10 KAP',
            unit: 'DOS',
            brand: 'PIM',
            qty: 12,
          ),
        ],
      ),
      VisitModel(
        id: 'visit-02',
        userId: _demoUser.id,
        customerId: 'cust-02',
        customerName: 'Apotek Kencana Farma',
        customerAddress: 'Jl. Basuki Rahmat No. 78, Genteng',
        customerCity: 'Surabaya',
        checkInAt: todayBase.add(const Duration(hours: 9, minutes: 25)),
        checkInLat: -7.2654,
        checkInLng: 112.7418,
        checkOutAt: todayBase.add(const Duration(hours: 10, minutes: 0)),
        checkOutLat: -7.2652,
        checkOutLng: 112.7420,
        competitorProducts: 'Paracetamol sirup kompetitor diskon 5%',
        items: const [
          VisitItemModel(
            id: 'vi-04',
            visitId: 'visit-02',
            itemCode: 'J4.2.PCD.02',
            itemName: 'PIMTRAKOL RASA CHERRY @60 ML - 48 BTL',
            unit: 'BTL',
            brand: 'PIM',
            qty: 18,
          ),
          VisitItemModel(
            id: 'vi-05',
            visitId: 'visit-02',
            itemCode: 'J4.2.PLD.02',
            itemName: 'PIMTRAKOL RASA LEMON @60 ML - 48 BTL',
            unit: 'BTL',
            brand: 'PIM',
            qty: 20,
          ),
          VisitItemModel(
            id: 'vi-06',
            visitId: 'visit-02',
            itemCode: 'J4.2.PCT.02',
            itemName: 'PARACETAMOL SIRUP OGB @60 ML - 48 BTL',
            unit: 'BTL',
            brand: 'PIM',
            qty: 15,
          ),
        ],
      ),
      VisitModel(
        id: 'visit-03',
        userId: _demoUser.id,
        customerId: 'cust-03',
        customerName: 'Toko Obat Sumber Waras',
        customerAddress: 'Jl. Kertajaya No. 145, Gubeng',
        customerCity: 'Surabaya',
        checkInAt: todayBase.add(const Duration(hours: 10, minutes: 20)),
        checkInLat: -7.2788,
        checkInLng: 112.7612,
        checkOutAt: todayBase.add(const Duration(hours: 10, minutes: 55)),
        checkOutLat: -7.2786,
        checkOutLng: 112.7614,
        competitorProducts: 'Alkohol 100 ml merek lokal stok penuh',
        items: const [
          VisitItemModel(
            id: 'vi-07',
            visitId: 'visit-03',
            itemCode: 'J1.2.ALK.01',
            itemName: 'ALKOHOL 70% @100 ML',
            unit: 'BTL',
            brand: 'PIM',
            qty: 25,
          ),
          VisitItemModel(
            id: 'vi-08',
            visitId: 'visit-03',
            itemCode: 'J4.2.PPA.02',
            itemName: 'PIMACOLIN PLUS RASA APEL @60 ML',
            unit: 'BTL',
            brand: 'PIM',
            qty: 16,
          ),
          VisitItemModel(
            id: 'vi-09',
            visitId: 'visit-03',
            itemCode: 'J1.2.ALK.03',
            itemName: 'ALKOHOL 70% @1000 ML',
            unit: 'BTL',
            brand: 'PIM',
            qty: 10,
          ),
        ],
      ),
    ]);
  }

  // ---------------------------------------------------------------------------
  // 1. Autentikasi
  // ---------------------------------------------------------------------------

  @override
  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    await _delay();

    final normalizedEmail = email.trim().toLowerCase();
    if (normalizedEmail == demoEmail && password == demoPassword) {
      _currentUser = _demoUser;
      return _demoUser;
    }

    throw Exception(
      'Email atau kata sandi salah. Gunakan akun demo: $demoEmail / $demoPassword',
    );
  }

  @override
  Future<void> logout() async {
    await _delay();
    _currentUser = null;
  }

  @override
  Future<UserModel?> getCurrentUser() async {
    return _currentUser;
  }

  // ---------------------------------------------------------------------------
  // 2. Pelanggan / Customer
  // ---------------------------------------------------------------------------

  @override
  Future<List<CustomerModel>> getCustomers({String? query}) async {
    await _delay();

    final keyword = query?.trim().toLowerCase() ?? '';
    if (keyword.isEmpty) {
      return List<CustomerModel>.unmodifiable(_customers);
    }

    return _customers.where((customer) {
      return customer.name.toLowerCase().contains(keyword) ||
          customer.address.toLowerCase().contains(keyword) ||
          customer.city.toLowerCase().contains(keyword) ||
          customer.contactPerson.toLowerCase().contains(keyword);
    }).toList();
  }

  @override
  Future<CustomerModel> createCustomer({
    required String name,
    required String address,
    required String city,
    required String contactPerson,
    String? photoUrl,
  }) async {
    await _delay();

    final created = CustomerModel(
      id: _nextId('cust'),
      name: name.trim(),
      address: address.trim(),
      city: city.trim(),
      contactPerson: contactPerson.trim(),
      photoUrl: photoUrl,
      createdBy: _currentUser?.id ?? _demoUser.id,
      createdAt: DateTime.now(),
    );

    _customers.insert(0, created);
    return created;
  }

  // ---------------------------------------------------------------------------
  // 3. Master Item & Kunjungan
  // ---------------------------------------------------------------------------

  @override
  Future<List<MasterItemModel>> getMasterItems({
    String? query,
    String? brand,
  }) async {
    await _delay();

    final keyword = query?.trim().toLowerCase() ?? '';
    final brandFilter = brand?.trim().toUpperCase() ?? '';

    return _masterItems.where((item) {
      final matchesBrand =
          brandFilter.isEmpty || item.brand.toUpperCase() == brandFilter;
      final matchesQuery = keyword.isEmpty ||
          item.code.toLowerCase().contains(keyword) ||
          item.name.toLowerCase().contains(keyword);
      return matchesBrand && matchesQuery;
    }).toList();
  }

  @override
  Future<VisitModel?> getActiveVisit() async {
    await _delay();
    for (final visit in _visits) {
      if (visit.isActive) return visit;
    }
    return null;
  }

  @override
  Future<VisitModel> checkIn({
    required CustomerModel customer,
    required double lat,
    required double lng,
  }) async {
    await _delay();

    // Pastikan tidak ada kunjungan lain yang masih aktif
    final existingActive = _visits.where((v) => v.isActive).toList();
    if (existingActive.isNotEmpty) {
      throw Exception(
        'Anda masih memiliki kunjungan aktif di ${existingActive.first.customerName}. '
        'Selesaikan Check-Out terlebih dahulu.',
      );
    }

    final visit = VisitModel(
      id: _nextId('visit'),
      userId: _currentUser?.id ?? _demoUser.id,
      customerId: customer.id,
      customerName: customer.name,
      customerAddress: customer.address,
      customerCity: customer.city,
      checkInAt: DateTime.now(),
      checkInLat: lat,
      checkInLng: lng,
      items: const [],
    );

    _visits.add(visit);
    return visit;
  }

  @override
  Future<VisitModel> updateCompetitorProducts({
    required String visitId,
    required String competitorProducts,
  }) async {
    await _delay();

    final index = _findVisitIndex(visitId);
    final updated = _visits[index].copyWith(
      competitorProducts: competitorProducts.trim(),
    );
    _visits[index] = updated;
    return updated;
  }

  @override
  Future<VisitModel> upsertVisitItem({
    required String visitId,
    required MasterItemModel item,
    required int qty,
  }) async {
    await _delay();

    if (qty <= 0) {
      throw Exception('Jumlah produk harus lebih dari 0.');
    }

    final index = _findVisitIndex(visitId);
    final visit = _visits[index];
    final updatedItems = List<VisitItemModel>.from(visit.items);

    final existingItemIdx =
        updatedItems.indexWhere((vi) => vi.itemCode == item.code);

    if (existingItemIdx >= 0) {
      updatedItems[existingItemIdx] =
          updatedItems[existingItemIdx].copyWith(qty: qty);
    } else {
      updatedItems.add(
        VisitItemModel(
          id: _nextId('vi'),
          visitId: visitId,
          itemCode: item.code,
          itemName: item.name,
          unit: item.unit,
          brand: item.brand,
          qty: qty,
        ),
      );
    }

    final updatedVisit = visit.copyWith(items: updatedItems);
    _visits[index] = updatedVisit;
    return updatedVisit;
  }

  @override
  Future<VisitModel> deleteVisitItem({
    required String visitId,
    required String visitItemId,
  }) async {
    await _delay();

    final index = _findVisitIndex(visitId);
    final visit = _visits[index];
    final updatedItems =
        visit.items.where((vi) => vi.id != visitItemId).toList();

    final updatedVisit = visit.copyWith(items: updatedItems);
    _visits[index] = updatedVisit;
    return updatedVisit;
  }

  @override
  Future<VisitModel> checkOut({
    required String visitId,
    required double lat,
    required double lng,
  }) async {
    await _delay();

    final index = _findVisitIndex(visitId);
    final updated = _visits[index].copyWith(
      checkOutAt: DateTime.now(),
      checkOutLat: lat,
      checkOutLng: lng,
    );
    _visits[index] = updated;
    return updated;
  }

  // ---------------------------------------------------------------------------
  // 4. Dashboard & Laporan
  // ---------------------------------------------------------------------------

  @override
  Future<List<TopProductModel>> getTop5Products(
    DateTime start,
    DateTime end,
  ) async {
    await _delay();

    final visitsInRange = _filterVisitsByDateRange(start, end);
    final Map<String, TopProductModel> aggregated = {};

    for (final visit in visitsInRange) {
      for (final item in visit.items) {
        final existing = aggregated[item.itemCode];
        if (existing == null) {
          aggregated[item.itemCode] = TopProductModel(
            itemCode: item.itemCode,
            itemName: item.itemName,
            brand: item.brand,
            unit: item.unit,
            totalQty: item.qty,
          );
        } else {
          aggregated[item.itemCode] = existing.copyWith(
            totalQty: existing.totalQty + item.qty,
          );
        }
      }
    }

    final sorted = aggregated.values.toList()
      ..sort((a, b) => b.totalQty.compareTo(a.totalQty));

    return sorted.take(5).toList();
  }

  @override
  Future<List<VisitModel>> getVisitsReport(DateTime start, DateTime end) async {
    await _delay();

    final visitsInRange = _filterVisitsByDateRange(start, end);
    visitsInRange.sort((a, b) => a.checkInAt.compareTo(b.checkInAt));
    return visitsInRange;
  }

  // ---------------------------------------------------------------------------
  // Helper Internal
  // ---------------------------------------------------------------------------

  int _findVisitIndex(String visitId) {
    final index = _visits.indexWhere((v) => v.id == visitId);
    if (index < 0) {
      throw Exception('Data kunjungan tidak ditemukan.');
    }
    return index;
  }

  List<VisitModel> _filterVisitsByDateRange(DateTime start, DateTime end) {
    final startBoundary = DateTime(start.year, start.month, start.day);
    final endBoundary = DateTime(end.year, end.month, end.day, 23, 59, 59, 999);

    return _visits.where((visit) {
      return !visit.checkInAt.isBefore(startBoundary) &&
          !visit.checkInAt.isAfter(endBoundary);
    }).toList();
  }
}
