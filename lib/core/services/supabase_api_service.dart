import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../modules/auth/model/user_model.dart';
import '../../modules/customer/model/customer_model.dart';
import '../../modules/dashboard/model/top_product_model.dart';
import '../../modules/visit/model/master_item_model.dart';
import '../../modules/visit/model/visit_item_model.dart';
import '../../modules/visit/model/visit_model.dart';
import '../config/supabase_config.dart';
import 'api_service.dart';

/// Implementasi produksi [ApiService] yang terhubung ke backend **Supabase**
/// (Auth, PostgreSQL PostgREST, Storage, dan RPC).
///
/// Seluruh error dari `AuthException`, `PostgrestException`, `StorageException`,
/// maupun koneksi internet diterjemahkan ke pesan Bahasa Indonesia yang ramah.
class SupabaseApiService implements ApiService {
  SupabaseApiService({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  /// Query select standar untuk mengambil `visits` beserta relasi `customers`
  /// (`name`, `address`, `city`) dan `visit_items` + `master_items`.
  static const String _visitSelectQuery =
      '*, customers(name, address, city), visit_items(*, master_items(name, unit, brand))';

  // ---------------------------------------------------------------------------
  // 1. Autentikasi (Supabase Auth)
  // ---------------------------------------------------------------------------

  @override
  Future<UserModel> login({
    required String email,
    required String password,
  }) {
    return _guard(() async {
      final response = await _client.auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );

      final user = response.user;
      if (user == null) {
        throw Exception('Gagal masuk. Data pengguna tidak ditemukan.');
      }

      return _mapAuthUser(user);
    });
  }

  @override
  Future<void> logout() {
    return _guard(() async {
      await _client.auth.signOut();
    });
  }

  @override
  Future<UserModel?> getCurrentUser() async {
    final user = _client.auth.currentUser;
    if (user == null) return null;
    return _mapAuthUser(user);
  }

  // ---------------------------------------------------------------------------
  // 2. Pelanggan / Toko (Tabel `customers` + Storage `customer-photos`)
  // ---------------------------------------------------------------------------

  @override
  Future<List<CustomerModel>> getCustomers({String? query}) {
    return _guard(() async {
      final rows = await _client
          .from('customers')
          .select()
          .order('created_at', ascending: false);

      final customers = (rows as List<dynamic>)
          .whereType<Map<String, dynamic>>()
          .map(_mapCustomerRow)
          .toList();

      final keyword = query?.trim().toLowerCase() ?? '';
      if (keyword.isEmpty) return customers;

      return customers.where((c) {
        return c.name.toLowerCase().contains(keyword) ||
            c.address.toLowerCase().contains(keyword) ||
            c.city.toLowerCase().contains(keyword) ||
            c.contactPerson.toLowerCase().contains(keyword);
      }).toList();
    });
  }

  @override
  Future<CustomerModel> createCustomer({
    required String name,
    required String address,
    required String city,
    required String contactPerson,
    String? photoUrl,
  }) {
    return _guard(() async {
      final currentUser = _requireCurrentUser();

      // Jika ada file foto lokal, unggah dulu ke bucket `customer-photos`
      String? uploadedPhotoUrl = photoUrl;
      if (photoUrl != null &&
          photoUrl.trim().isNotEmpty &&
          !photoUrl.startsWith('http://') &&
          !photoUrl.startsWith('https://')) {
        final localFile = File(photoUrl);
        if (localFile.existsSync()) {
          final timestamp = DateTime.now().millisecondsSinceEpoch;
          final storagePath = '${currentUser.id}/$timestamp.jpg';

          await _client.storage
              .from(SupabaseConfig.customerPhotosBucket)
              .upload(
                storagePath,
                localFile,
                fileOptions: const FileOptions(
                  contentType: 'image/jpeg',
                  upsert: true,
                ),
              );

          uploadedPhotoUrl = _client.storage
              .from(SupabaseConfig.customerPhotosBucket)
              .getPublicUrl(storagePath);
        }
      }

      final inserted = await _client
          .from('customers')
          .insert({
            'name': name.trim(),
            'address': address.trim(),
            'city': city.trim(),
            'contact_person': contactPerson.trim(),
            'photo_url': uploadedPhotoUrl,
            'created_by': currentUser.id,
          })
          .select()
          .single();

      return _mapCustomerRow(inserted);
    });
  }

  // ---------------------------------------------------------------------------
  // 3. Master Item (Tabel `master_items`)
  // ---------------------------------------------------------------------------

  @override
  Future<List<MasterItemModel>> getMasterItems({
    String? query,
    String? brand,
  }) {
    return _guard(() async {
      final rows = await _client
          .from('master_items')
          .select()
          .eq('is_active', true)
          .order('code', ascending: true);

      final items = (rows as List<dynamic>)
          .whereType<Map<String, dynamic>>()
          .map(MasterItemModel.fromJson)
          .toList();

      final keyword = query?.trim().toLowerCase() ?? '';
      final brandFilter = brand?.trim().toUpperCase() ?? '';

      return items.where((item) {
        final matchesBrand =
            brandFilter.isEmpty || item.brand.toUpperCase() == brandFilter;
        final matchesQuery = keyword.isEmpty ||
            item.code.toLowerCase().contains(keyword) ||
            item.name.toLowerCase().contains(keyword);
        return matchesBrand && matchesQuery;
      }).toList();
    });
  }

  // ---------------------------------------------------------------------------
  // 4. Kunjungan (Tabel `visits` & `visit_items`)
  // ---------------------------------------------------------------------------

  @override
  Future<VisitModel?> getActiveVisit() {
    return _guard(() async {
      final currentUser = _client.auth.currentUser;
      if (currentUser == null) return null;

      final row = await _client
          .from('visits')
          .select(_visitSelectQuery)
          .eq('user_id', currentUser.id)
          .isFilter('check_out_at', null)
          .order('check_in_at', ascending: false)
          .limit(1)
          .maybeSingle();

      if (row == null) return null;
      return _mapVisitRow(row);
    });
  }

  @override
  Future<VisitModel> checkIn({
    required CustomerModel customer,
    required double lat,
    required double lng,
  }) {
    return _guard(() async {
      final currentUser = _requireCurrentUser();

      final inserted = await _client
          .from('visits')
          .insert({
            'user_id': currentUser.id,
            'customer_id': customer.id,
            'check_in_at': DateTime.now().toUtc().toIso8601String(),
            'check_in_lat': lat,
            'check_in_lng': lng,
          })
          .select(_visitSelectQuery)
          .single();

      return _mapVisitRow(inserted);
    });
  }

  @override
  Future<VisitModel> updateCompetitorProducts({
    required String visitId,
    required String competitorProducts,
  }) {
    return _guard(() async {
      final updated = await _client
          .from('visits')
          .update({
            'competitor_products': competitorProducts.trim(),
            'updated_at': DateTime.now().toUtc().toIso8601String(),
          })
          .eq('id', visitId)
          .select(_visitSelectQuery)
          .single();

      return _mapVisitRow(updated);
    });
  }

  @override
  Future<VisitModel> upsertVisitItem({
    required String visitId,
    required MasterItemModel item,
    required int qty,
  }) {
    return _guard(() async {
      if (qty <= 0) {
        throw Exception('Jumlah produk harus lebih dari 0.');
      }

      await _client.from('visit_items').upsert(
        {
          'visit_id': visitId,
          'item_code': item.code,
          'qty': qty,
        },
        onConflict: 'visit_id,item_code',
      );

      return _getVisitById(visitId);
    });
  }

  @override
  Future<VisitModel> deleteVisitItem({
    required String visitId,
    required String visitItemId,
  }) {
    return _guard(() async {
      // Hapus berdasarkan id baris atau fallback ke item_code agar fleksibel
      final deleted = await _client
          .from('visit_items')
          .delete()
          .eq('visit_id', visitId)
          .eq('id', visitItemId)
          .select('id');

      if ((deleted as List<dynamic>).isEmpty) {
        await _client
            .from('visit_items')
            .delete()
            .eq('visit_id', visitId)
            .eq('item_code', visitItemId);
      }

      return _getVisitById(visitId);
    });
  }

  @override
  Future<VisitModel> checkOut({
    required String visitId,
    required double lat,
    required double lng,
  }) {
    return _guard(() async {
      final nowUtc = DateTime.now().toUtc().toIso8601String();
      final updated = await _client
          .from('visits')
          .update({
            'check_out_at': nowUtc,
            'check_out_lat': lat,
            'check_out_lng': lng,
            'updated_at': nowUtc,
          })
          .eq('id', visitId)
          .select(_visitSelectQuery)
          .single();

      return _mapVisitRow(updated);
    });
  }

  // ---------------------------------------------------------------------------
  // 5. Dashboard Top 5 (RPC `get_top_5_products`) & Laporan Rute
  // ---------------------------------------------------------------------------

  @override
  Future<List<TopProductModel>> getTop5Products(DateTime start, DateTime end) {
    return _guard(() async {
      final startOfDayUtc =
          DateTime(start.year, start.month, start.day).toUtc().toIso8601String();
      final endOfDayUtc = DateTime(
        end.year,
        end.month,
        end.day,
        23,
        59,
        59,
        999,
      ).toUtc().toIso8601String();

      final response = await _client.rpc(
        'get_top_5_products',
        params: {
          'p_start': startOfDayUtc,
          'p_end': endOfDayUtc,
        },
      );

      if (response is! List) return const [];
      return response
          .whereType<Map<String, dynamic>>()
          .map(TopProductModel.fromJson)
          .toList();
    });
  }

  @override
  Future<List<VisitModel>> getVisitsReport(DateTime start, DateTime end) {
    return _guard(() async {
      final startOfDayUtc =
          DateTime(start.year, start.month, start.day).toUtc().toIso8601String();
      final endOfDayUtc = DateTime(
        end.year,
        end.month,
        end.day,
        23,
        59,
        59,
        999,
      ).toUtc().toIso8601String();

      final rows = await _client
          .from('visits')
          .select(_visitSelectQuery)
          .gte('check_in_at', startOfDayUtc)
          .lte('check_in_at', endOfDayUtc)
          .order('check_in_at', ascending: true);

      return (rows as List<dynamic>)
          .whereType<Map<String, dynamic>>()
          .map(_mapVisitRow)
          .toList();
    });
  }

  // ---------------------------------------------------------------------------
  // Helper Mapping & Error Handling Bahasa Indonesia
  // ---------------------------------------------------------------------------

  User _requireCurrentUser() {
    final user = _client.auth.currentUser;
    if (user == null) {
      throw Exception('Sesi login Anda telah berakhir. Silakan masuk kembali.');
    }
    return user;
  }

  Future<VisitModel> _getVisitById(String visitId) async {
    final row = await _client
        .from('visits')
        .select(_visitSelectQuery)
        .eq('id', visitId)
        .single();
    return _mapVisitRow(row);
  }

  UserModel _mapAuthUser(User user) {
    final email = user.email ?? '';
    final metadataName = user.userMetadata?['name']?.toString().trim();
    final fallbackName = email.contains('@') ? email.split('@').first : 'Sales';
    final role = user.userMetadata?['role']?.toString().trim();

    return UserModel(
      id: user.id,
      name: (metadataName != null && metadataName.isNotEmpty)
          ? metadataName
          : fallbackName,
      email: email,
      role: (role != null && role.isNotEmpty) ? role : 'sales',
    );
  }

  CustomerModel _mapCustomerRow(Map<String, dynamic> row) {
    final model = CustomerModel.fromJson(row);
    return model.copyWith(createdAt: model.createdAt.toLocal());
  }

  /// Memetakan baris `visits` hasil join Supabase (`customers` & `visit_items`
  /// dengan nested `master_items`) menjadi [VisitModel].
  VisitModel _mapVisitRow(Map<String, dynamic> row) {
    final customerData = row['customers'] as Map<String, dynamic>?;
    final rawVisitItems = row['visit_items'] as List<dynamic>? ?? const [];

    final parsedItems = rawVisitItems
        .whereType<Map<String, dynamic>>()
        .map((itemRow) {
          final master = itemRow['master_items'] as Map<String, dynamic>?;
          return VisitItemModel(
            id: (itemRow['id'] ?? '').toString(),
            visitId: (itemRow['visit_id'] ?? row['id'] ?? '').toString(),
            itemCode: (itemRow['item_code'] ?? '').toString(),
            itemName: (master?['name'] ?? itemRow['item_name'] ?? '').toString(),
            unit: (master?['unit'] ?? itemRow['unit'] ?? '').toString(),
            brand: (master?['brand'] ?? itemRow['brand'] ?? 'PIM').toString(),
            qty: (itemRow['qty'] as num?)?.toInt() ?? 0,
          );
        })
        .toList();

    final parsedCheckIn =
        DateTime.tryParse(row['check_in_at']?.toString() ?? '')?.toLocal() ??
            DateTime.now();
    final parsedCheckOut = row['check_out_at'] == null
        ? null
        : DateTime.tryParse(row['check_out_at'].toString())?.toLocal();

    return VisitModel(
      id: (row['id'] ?? '').toString(),
      userId: (row['user_id'] ?? '').toString(),
      customerId: (row['customer_id'] ?? '').toString(),
      customerName: (customerData?['name'] ?? row['customer_name'] ?? '-')
          .toString(),
      customerAddress:
          (customerData?['address'] ?? row['customer_address'] ?? '')
              .toString(),
      customerCity:
          (customerData?['city'] ?? row['customer_city'] ?? '').toString(),
      checkInAt: parsedCheckIn,
      checkInLat: (row['check_in_lat'] as num?)?.toDouble() ?? 0.0,
      checkInLng: (row['check_in_lng'] as num?)?.toDouble() ?? 0.0,
      checkOutAt: parsedCheckOut,
      checkOutLat: (row['check_out_lat'] as num?)?.toDouble(),
      checkOutLng: (row['check_out_lng'] as num?)?.toDouble(),
      competitorProducts: (row['competitor_products'] ?? '').toString(),
      items: parsedItems,
    );
  }

  /// Menangkap seluruh pengecualian Supabase dan mengubahnya menjadi pesan
  /// Bahasa Indonesia yang jelas dan mudah dipahami pengguna.
  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on AuthException catch (e) {
      throw Exception(_translateAuthError(e));
    } on StorageException catch (e) {
      throw Exception(_translateStorageError(e));
    } on PostgrestException catch (e) {
      throw Exception(_translatePostgrestError(e));
    } on SocketException {
      throw Exception(
        'Tidak ada koneksi internet. Periksa sinyal atau Wi-Fi Anda lalu coba lagi.',
      );
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception('Terjadi kesalahan tak terduga. Silakan coba lagi.');
    }
  }

  String _translateAuthError(AuthException e) {
    final msg = e.message.toLowerCase();
    if (msg.contains('invalid login credentials') ||
        msg.contains('invalid email or password')) {
      return 'Email atau kata sandi salah. Mohon periksa kembali.';
    }
    if (msg.contains('email not confirmed')) {
      return 'Email akun Anda belum dikonfirmasi. Hubungi admin.';
    }
    if (msg.contains('network') || msg.contains('socket')) {
      return 'Gagal terhubung ke server. Periksa koneksi internet Anda.';
    }
    if (msg.contains('too many requests')) {
      return 'Terlalu banyak percobaan masuk. Tunggu beberapa saat lalu coba lagi.';
    }
    return 'Gagal autentikasi: ${e.message}';
  }

  String _translateStorageError(StorageException e) {
    final msg = e.message.toLowerCase();
    if (msg.contains('bucket not found')) {
      return 'Folder penyimpanan foto (customer-photos) belum tersedia di server.';
    }
    if (msg.contains('row-level security') || msg.contains('unauthorized')) {
      return 'Anda tidak memiliki izin untuk mengunggah foto. Silakan masuk ulang.';
    }
    return 'Gagal mengunggah foto ke server: ${e.message}';
  }

  String _translatePostgrestError(PostgrestException e) {
    final msg = e.message.toLowerCase();
    if (e.code == '42501' || msg.contains('row-level security')) {
      return 'Akses ditolak oleh server. Pastikan Anda sudah masuk dengan akun yang benar.';
    }
    if (e.code == '23505' || msg.contains('duplicate key')) {
      return 'Data yang sama sudah pernah tersimpan sebelumnya.';
    }
    if (e.code == '23503' || msg.contains('foreign key')) {
      return 'Data referensi tidak ditemukan di server.';
    }
    if (e.code == 'PGRST116') {
      return 'Data yang dicari tidak ditemukan.';
    }
    return 'Gagal memproses data di server: ${e.message}';
  }
}
