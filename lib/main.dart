import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'core/config/app_config.dart';
import 'core/routes/app_pages.dart';
import 'core/theme/app_theme.dart';

/// Titik masuk utama aplikasi **Sales Tracker**.
///
/// Menginisialisasi format tanggal Bahasa Indonesia (`id_ID`) sebelum
/// menjalankan widget utama [SalesTrackerApp].
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inisialisasi data locale Bahasa Indonesia untuk paket `intl`
  await initializeDateFormatting(AppConfig.defaultLocaleCode, null);

  runApp(const SalesTrackerApp());
}

/// Root widget aplikasi menggunakan `GetMaterialApp` dari GetX.
class SalesTrackerApp extends StatelessWidget {
  const SalesTrackerApp({super.key});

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

      // Manajemen navigasi GetX
      initialRoute: AppPages.initial,
      getPages: AppPages.pages,
      defaultTransition: Transition.cupertino,
    );
  }
}
