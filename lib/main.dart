import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/config/app_config.dart';
import 'core/config/initial_binding.dart';
import 'core/config/supabase_config.dart';
import 'core/routes/app_pages.dart';
import 'core/routes/app_routes.dart';
import 'core/theme/app_theme.dart';

/// Titik masuk utama aplikasi **Sales Tracker**.
///
/// Urutan inisialisasi:
/// 1. Inisialisasi binding Flutter & format tanggal Bahasa Indonesia (`id_ID`).
/// 2. Inisialisasi backend **Supabase** menggunakan URL & Publishable/Anon Key.
/// 3. Menjalankan [SalesTrackerApp] yang membuka [AppRoutes.splash] (Splash
///    Screen shimmer + cek sesi persisten otomatis ke Home atau Login).
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Inisialisasi data locale Bahasa Indonesia untuk paket `intl`
  await initializeDateFormatting(AppConfig.defaultLocaleCode, null);

  // 2. Inisialisasi Supabase sebelum runApp()
  await Supabase.initialize(
    url: SupabaseConfig.supabaseUrl,
    publishableKey: SupabaseConfig.supabaseAnonKey,
  );

  runApp(const SalesTrackerApp());
}

/// Root widget aplikasi menggunakan `GetMaterialApp` dari GetX.
class SalesTrackerApp extends StatelessWidget {
  const SalesTrackerApp({
    super.key,
    this.initialRoute = AppRoutes.splash,
  });

  /// Rute awal aplikasi (default: [AppRoutes.splash]).
  final String initialRoute;

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: AppConfig.appName,
      debugShowCheckedModeBanner: false,

      // Tema resmi Senior/Boomers-friendly (dominan putih bersih & Open Sans)
      theme: AppTheme.lightTheme,

      // Konfigurasi bahasa & locale Indonesia
      locale: const Locale('id', 'ID'),
      fallbackLocale: const Locale('id', 'ID'),

      // Registrasi service global (SupabaseApiService, LocationService, MediaService)
      initialBinding: InitialBinding(),

      // Manajemen navigasi GetX
      initialRoute: initialRoute,
      getPages: AppPages.pages,
      defaultTransition: Transition.cupertino,
    );
  }
}
