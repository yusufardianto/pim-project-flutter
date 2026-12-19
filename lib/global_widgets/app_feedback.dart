import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_theme.dart';
import 'app_button.dart';

/// Wrapper notifikasi (`Get.snackbar`) dan dialog konfirmasi (`Get.dialog`)
/// dengan kontras tinggi dan ukuran huruf besar agar mudah dibaca pengguna
/// Senior / Boomers.
abstract final class AppFeedback {
  // ---------------------------------------------------------------------------
  // 1. Snackbar (Notifikasi Singkat)
  // ---------------------------------------------------------------------------

  /// Menampilkan notifikasi sukses (latar hijau lembut, teks hijau gelap).
  static void showSuccess({
    required String title,
    required String message,
  }) {
    _showSnackbar(
      title: title,
      message: message,
      backgroundColor: AppColors.successSurface,
      textColor: AppColors.onSuccessSurface,
      icon: Icons.check_circle_rounded,
    );
  }

  /// Menampilkan notifikasi kesalahan (latar merah lembut, teks merah gelap).
  static void showError({
    required String title,
    required String message,
  }) {
    _showSnackbar(
      title: title,
      message: message,
      backgroundColor: AppColors.errorSurface,
      textColor: AppColors.onErrorSurface,
      icon: Icons.error_rounded,
    );
  }

  /// Menampilkan notifikasi peringatan (latar kuning lembut `#FFF2A7`, teks `#4A3500`).
  static void showWarning({
    required String title,
    required String message,
  }) {
    _showSnackbar(
      title: title,
      message: message,
      backgroundColor: AppColors.warningSurface,
      textColor: AppColors.onWarningSurface,
      icon: Icons.warning_amber_rounded,
    );
  }

  /// Menampilkan notifikasi informasi (latar biru lembut `#BEDEFF`, teks `#0B3559`).
  static void showInfo({
    required String title,
    required String message,
  }) {
    _showSnackbar(
      title: title,
      message: message,
      backgroundColor: AppColors.infoSurface,
      textColor: AppColors.onInfoSurface,
      icon: Icons.info_rounded,
    );
  }

  static void _showSnackbar({
    required String title,
    required String message,
    required Color backgroundColor,
    required Color textColor,
    required IconData icon,
  }) {
    // Tutup snackbar sebelumnya jika masih tampil agar tidak bertumpuk
    if (Get.isSnackbarOpen) {
      Get.closeCurrentSnackbar();
    }

    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.TOP,
      backgroundColor: backgroundColor,
      colorText: textColor,
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      borderRadius: AppTheme.borderRadius,
      borderColor: textColor.withValues(alpha: 0.3),
      borderWidth: 1.2,
      duration: const Duration(seconds: 4),
      icon: Icon(icon, color: textColor, size: 28),
      titleText: Text(
        title,
        style: GoogleFonts.openSans(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: textColor,
        ),
      ),
      messageText: Text(
        message,
        style: GoogleFonts.openSans(
          fontSize: 15,
          fontWeight: FontWeight.w500,
          color: textColor,
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 2. Dialog Konfirmasi
  // ---------------------------------------------------------------------------

  /// Menampilkan dialog konfirmasi yang tegas dan mudah dibaca.
  ///
  /// Mengembalikan `true` jika pengguna menekan tombol konfirmasi, atau `false`
  /// jika pengguna membatalkan / menutup dialog.
  static Future<bool> showConfirmDialog({
    required String title,
    required String message,
    String confirmLabel = 'Ya, Lanjutkan',
    String cancelLabel = 'Batal',
    IconData icon = Icons.help_outline_rounded,
    bool isDanger = false,
  }) async {
    final result = await Get.dialog<bool>(
      Dialog(
        backgroundColor: AppColors.background,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Ikon + Judul
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: isDanger
                          ? AppColors.errorSurface
                          : AppColors.warningSurface,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      icon,
                      size: 26,
                      color: isDanger
                          ? AppColors.onErrorSurface
                          : AppColors.onWarningSurface,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      title,
                      style: AppTheme.cardTitle,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Isi pesan 16sp
              Text(
                message,
                style: AppTheme.bodyText,
              ),
              const SizedBox(height: 24),

              // Tombol aksi bertumpuk vertikal agar area sentuh lega & mudah dibaca
              AppButton(
                label: confirmLabel,
                icon: isDanger
                    ? Icons.delete_outline_rounded
                    : Icons.check_rounded,
                variant: isDanger
                    ? AppButtonVariant.danger
                    : AppButtonVariant.primary,
                onPressed: () => Get.back(result: true),
              ),
              const SizedBox(height: 12),
              AppButton(
                label: cancelLabel,
                icon: Icons.close_rounded,
                variant: AppButtonVariant.secondary,
                onPressed: () => Get.back(result: false),
              ),
            ],
          ),
        ),
      ),
      barrierDismissible: false,
    );

    return result ?? false;
  }
}
