/// Konfigurasi koneksi backend **Supabase** untuk aplikasi **Sales Tracker**.
///
/// KEAMANAN:
/// - Hanya gunakan **Project URL** dan **Publishable / Anon Key** di sisi aplikasi
///   mobile (JANGAN pernah menaruh `service_role` key di dalam kode Flutter).
/// - Untuk build produksi/staging, Anda dapat menimpa nilai default lewat flag:
///   `flutter run --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...`
abstract final class SupabaseConfig {
  /// Base URL project Supabase (tanpa akhiran `/rest/v1/`).
  static const String supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://jjvatjxrtuunywbqfkpq.supabase.co',
  );

  /// Anon Key (Publishable Key) dari Dashboard Supabase > Project Settings > API.
  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImpqdmF0anhydHV1bnl3YnFma3BxIiwicm9sZSI6ImFub24iLCJpYXQiOjE3OTc2OTIwNjYsImV4cCI6MjExMzI2ODA2Nn0.PJIvb1oSvFVO0t5-lniHKP6mH7lSMFWFSIWl2vuB-Jc',
  );

  /// Nama Storage bucket untuk menyimpan foto tampak depan toko/customer.
  static const String customerPhotosBucket = 'customer-photos';
}
