import 'package:get/get.dart';

import '../services/api_service.dart';
import '../services/location_service.dart';
import '../services/media_service.dart';
import '../services/supabase_api_service.dart';

/// Binding global yang dijalankan sekali saat `GetMaterialApp` pertama kali
/// dibuat.
///
/// Seluruh layanan inti (API Supabase, GPS, Kamera/Galeri) didaftarkan dengan
/// `permanent: true` sehingga setiap Controller dapat langsung memanggil
/// `Get.find<ApiService>()`, `Get.find<LocationService>()`, atau
/// `Get.find<MediaService>()`.
///
/// Catatan: `MockApiService` tetap tersimpan di `lib/core/services/` sebagai
/// referensi atau fallback saat pengujian offline.
class InitialBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<ApiService>(SupabaseApiService(), permanent: true);
    Get.put<LocationService>(LocationService(), permanent: true);
    Get.put<MediaService>(MediaService(), permanent: true);
  }
}
