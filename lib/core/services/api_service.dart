import '../../modules/auth/model/user_model.dart';
import '../../modules/customer/model/customer_model.dart';
import '../../modules/dashboard/model/top_product_model.dart';
import '../../modules/visit/model/master_item_model.dart';
import '../../modules/visit/model/visit_model.dart';

/// Kontrak abstrak lapisan layanan data (API / Backend) aplikasi **Sales Tracker**.
///
/// Dengan memisahkan kontrak ini dari implementasinya:
/// - Selama pengembangan UI & uji coba, kita memakai `MockApiService`.
/// - Saat siap terhubung ke **Supabase**, cukup buat `SupabaseApiService`
///   yang mengimplementasikan kelas ini dan ganti registrasinya di `InitialBinding`,
///   tanpa perlu mengubah satu baris pun di Controller maupun View.
abstract class ApiService {
  // ---------------------------------------------------------------------------
  // 1. Autentikasi (Auth)
  // ---------------------------------------------------------------------------

  /// Masuk menggunakan [email] dan [password], mengembalikan data [UserModel].
  Future<UserModel> login({
    required String email,
    required String password,
  });

  /// Keluar dari sesi aktif pengguna.
  Future<void> logout();

  /// Mengambil pengguna yang sedang login (`null` jika belum login).
  Future<UserModel?> getCurrentUser();

  // ---------------------------------------------------------------------------
  // 2. Pelanggan / Toko (Customer)
  // ---------------------------------------------------------------------------

  /// Mengambil daftar pelanggan. Mendukung pencarian opsional lewat [query].
  Future<List<CustomerModel>> getCustomers({String? query});

  /// Menambahkan pelanggan baru dan mengembalikan data yang tersimpan.
  Future<CustomerModel> createCustomer({
    required String name,
    required String address,
    required String city,
    required String contactPerson,
    String? photoUrl,
  });

  // ---------------------------------------------------------------------------
  // 3. Master Item & Kunjungan (Visit)
  // ---------------------------------------------------------------------------

  /// Mengambil daftar master produk. Mendukung filter [query] dan [brand].
  Future<List<MasterItemModel>> getMasterItems({
    String? query,
    String? brand,
  });

  /// Mengambil kunjungan yang masih aktif (belum Check-Out), atau `null`.
  Future<VisitModel?> getActiveVisit();

  /// Memulai kunjungan (Check-In) di lokasi pelanggan dengan koordinat GPS.
  Future<VisitModel> checkIn({
    required CustomerModel customer,
    required double lat,
    required double lng,
  });

  /// Memperbarui catatan produk kompetitor pada kunjungan tertentu.
  Future<VisitModel> updateCompetitorProducts({
    required String visitId,
    required String competitorProducts,
  });

  /// Menambahkan item baru atau memperbarui qty item yang sudah ada di kunjungan.
  Future<VisitModel> upsertVisitItem({
    required String visitId,
    required MasterItemModel item,
    required int qty,
  });

  /// Menghapus satu item produk dari daftar kunjungan.
  Future<VisitModel> deleteVisitItem({
    required String visitId,
    required String visitItemId,
  });

  /// Mengakhiri kunjungan (Check-Out) dengan koordinat GPS saat selesai.
  Future<VisitModel> checkOut({
    required String visitId,
    required double lat,
    required double lng,
  });

  // ---------------------------------------------------------------------------
  // 4. Dashboard & Laporan (Report)
  // ---------------------------------------------------------------------------

  /// Mengambil 5 produk dengan total qty tertinggi pada rentang [start]..[end].
  Future<List<TopProductModel>> getTop5Products(DateTime start, DateTime end);

  /// Mengambil daftar kunjungan dalam rentang [start]..[end] untuk laporan rute.
  Future<List<VisitModel>> getVisitsReport(DateTime start, DateTime end);
}
