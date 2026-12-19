import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// Konfigurasi tema global aplikasi **Sales Tracker**.
///
/// Mengatur:
/// - Skema warna resmi dari [AppColors] dengan dominasi putih bersih.
/// - Tipografi berbasis `GoogleFonts.openSansTextTheme()` dengan ukuran font
///   besar dan mudah dibaca untuk pengguna Senior / Boomers:
///   - Teks isi & input minimal `16sp`
///   - Label input minimal `15sp` SemiBold (ditempatkan di atas kotak input)
///   - Judul card minimal `18sp` Bold
///   - Judul halaman minimal `22sp` Bold
///   - Angka metrik `20–26sp` Bold
/// - Ukuran area sentuh lega: tinggi tombol minimal `52dp`, radius `12dp`,
///   dan padding nyaman (`16–20dp`).
abstract final class AppTheme {
  /// Radius sudut standar untuk tombol, input, dan card.
  static const double borderRadius = 12.0;

  /// Tinggi minimum tombol agar mudah disentuh tanpa salah pencet.
  static const double minButtonHeight = 52.0;

  /// Padding halaman standar.
  static const EdgeInsets pagePadding = EdgeInsets.symmetric(
    horizontal: 16,
    vertical: 16,
  );

  // ---------------------------------------------------------------------------
  // Gaya Teks Kustom (Reusable di seluruh modul)
  // ---------------------------------------------------------------------------

  /// Judul halaman utama (minimal 22sp Bold).
  static TextStyle get pageTitle => GoogleFonts.openSans(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
        height: 1.3,
      );

  /// Judul di dalam card atau section (minimal 18sp Bold).
  static TextStyle get cardTitle => GoogleFonts.openSans(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
        height: 1.35,
      );

  /// Label di atas kotak input (minimal 15sp SemiBold).
  static TextStyle get inputLabel => GoogleFonts.openSans(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
        height: 1.35,
      );

  /// Teks isi utama & isi kotak input (minimal 16sp Regular).
  static TextStyle get bodyText => GoogleFonts.openSans(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        color: AppColors.textPrimary,
        height: 1.45,
      );

  /// Teks keterangan / subjudul (15sp Regular, warna sekunder).
  static TextStyle get bodySecondary => GoogleFonts.openSans(
        fontSize: 15,
        fontWeight: FontWeight.w400,
        color: AppColors.textSecondary,
        height: 1.4,
      );

  /// Angka metrik besar di Dashboard (24sp Bold, dalam rentang 20–26sp).
  static TextStyle get metricNumber => GoogleFonts.openSans(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
        height: 1.2,
      );

  // ---------------------------------------------------------------------------
  // ThemeData Utama (Light Mode)
  // ---------------------------------------------------------------------------

  /// Tema utama aplikasi (Light Theme dengan dominasi putih bersih).
  static ThemeData get lightTheme {
    final baseTextTheme = GoogleFonts.openSansTextTheme();

    final textTheme = baseTextTheme.copyWith(
      headlineLarge: GoogleFonts.openSans(
        fontSize: 26,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
      ),
      headlineMedium: pageTitle,
      headlineSmall: GoogleFonts.openSans(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
      ),
      titleLarge: cardTitle,
      titleMedium: GoogleFonts.openSans(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
      ),
      titleSmall: inputLabel,
      bodyLarge: bodyText,
      bodyMedium: bodyText,
      bodySmall: bodySecondary,
      labelLarge: GoogleFonts.openSans(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
      ),
      labelMedium: GoogleFonts.openSans(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: const ColorScheme.light(
        primary: AppColors.primary,
        onPrimary: AppColors.onPrimary,
        secondary: AppColors.secondary,
        onSecondary: AppColors.onSecondary,
        surface: AppColors.surface,
        onSurface: AppColors.textPrimary,
        error: AppColors.error,
        onError: AppColors.onPrimary,
        outline: AppColors.border,
      ),
      textTheme: textTheme,

      // AppBar: latar putih bersih, garis bawah tipis, teks judul 22sp Bold
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        centerTitle: false,
        titleTextStyle: pageTitle,
        iconTheme: const IconThemeData(
          color: AppColors.textPrimary,
          size: 26,
        ),
        shape: const Border(
          bottom: BorderSide(color: AppColors.border, width: 1),
        ),
      ),

      // Tombol Utama (ElevatedButton): Deep Maroon + teks putih, min tinggi 52dp
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.onPrimary,
          disabledBackgroundColor: AppColors.border,
          disabledForegroundColor: AppColors.textSecondary,
          minimumSize: const Size(double.infinity, minButtonHeight),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius),
          ),
          textStyle: GoogleFonts.openSans(
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),

      // Tombol Sekunder (OutlinedButton): latar putih, border maroon tegas
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          backgroundColor: AppColors.background,
          foregroundColor: AppColors.primary,
          minimumSize: const Size(double.infinity, minButtonHeight),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          side: const BorderSide(color: AppColors.primary, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius),
          ),
          textStyle: GoogleFonts.openSans(
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),

      // Tombol Teks (TextButton)
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.primary,
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          textStyle: GoogleFonts.openSans(
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),

      // Kotak Input (InputDecoration): font 16sp, border tegas, padding lega
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.background,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        hintStyle: GoogleFonts.openSans(
          fontSize: 16,
          color: AppColors.textHint,
        ),
        errorStyle: GoogleFonts.openSans(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: AppColors.error,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(borderRadius),
          borderSide: const BorderSide(color: AppColors.borderStrong, width: 1.2),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(borderRadius),
          borderSide: const BorderSide(color: AppColors.borderStrong, width: 1.2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(borderRadius),
          borderSide: const BorderSide(color: AppColors.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(borderRadius),
          borderSide: const BorderSide(color: AppColors.error, width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(borderRadius),
          borderSide: const BorderSide(color: AppColors.error, width: 2),
        ),
      ),

      // Card: latar putih, border halus #E2E8F0, radius 12dp
      cardTheme: CardTheme(
        color: AppColors.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(borderRadius),
          side: const BorderSide(color: AppColors.border, width: 1),
        ),
      ),

      // Divider: garis pemisah halus
      dividerTheme: const DividerThemeData(
        color: AppColors.border,
        thickness: 1,
        space: 24,
      ),

      // NavigationBar / BottomNavigationBar: tab aktif maroon, label selalu tampil
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: AppColors.background,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textSecondary,
        type: BottomNavigationBarType.fixed,
        elevation: 4,
        selectedLabelStyle: GoogleFonts.openSans(
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
        unselectedLabelStyle: GoogleFonts.openSans(
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
      ),

      // Chip: latar aktif #BEDEFF dengan teks gelap #0B3559
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.background,
        selectedColor: AppColors.infoSurface,
        labelStyle: GoogleFonts.openSans(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
        secondaryLabelStyle: GoogleFonts.openSans(
          fontSize: 15,
          fontWeight: FontWeight.w700,
          color: AppColors.onInfoSurface,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        side: const BorderSide(color: AppColors.borderStrong),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(borderRadius),
        ),
      ),
    );
  }
}
