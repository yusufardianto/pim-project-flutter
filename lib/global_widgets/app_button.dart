import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_theme.dart';

/// Varian tampilan tombol pada [AppButton].
enum AppButtonVariant {
  /// Tombol aksi utama: latar Deep Maroon (#930031), teks Putih (#FFFFFF).
  primary,

  /// Tombol aksi sekunder: latar Putih, garis tepi & teks Deep Maroon (#930031).
  secondary,

  /// Tombol peringatan: latar Soft Butter Yellow (#FFF2A7), teks Gelap (#4A3500).
  warning,

  /// Tombol aksi berbahaya (misal hapus / batalkan): latar Merah (#C53030), teks Putih.
  danger,
}

/// Komponen tombol standar aplikasi **Sales Tracker**.
///
/// Dirancang khusus agar nyaman untuk pengguna Senior / Boomers:
/// - Tinggi minimal `52dp` sehingga mudah disentuh.
/// - Radius `12dp` dan teks minimal `16sp` Bold.
/// - Mendukung indikator loading (`isLoading`) serta kombinasi ikon + label teks.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.icon,
    this.isLoading = false,
    this.loadingLabel,
    this.isFullWidth = true,
    this.height = AppTheme.minButtonHeight,
  });

  /// Teks label tombol dalam Bahasa Indonesia yang jelas.
  final String label;

  /// Callback saat tombol ditekan. Isi `null` untuk menonaktifkan tombol.
  final VoidCallback? onPressed;

  /// Varian warna tombol (default: [AppButtonVariant.primary]).
  final AppButtonVariant variant;

  /// Ikon opsional di sebelah kiri label.
  final IconData? icon;

  /// Jika `true`, tombol menampilkan loading spinner dan tidak bisa ditekan.
  final bool isLoading;

  /// Teks opsional saat sedang loading (default: `'Memproses...'`).
  final String? loadingLabel;

  /// Jika `true`, tombol melebar memenuhi lebar parent (default: `true`).
  final bool isFullWidth;

  /// Tinggi tombol (dijaga minimal `52dp` demi kenyamanan sentuh).
  final double height;

  @override
  Widget build(BuildContext context) {
    final effectiveHeight =
        height < AppTheme.minButtonHeight ? AppTheme.minButtonHeight : height;
    final effectiveOnPressed = isLoading ? null : onPressed;

    final colors = _resolveColors();

    final Widget child = isLoading
        ? Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  valueColor: AlwaysStoppedAnimation<Color>(colors.foreground),
                ),
              ),
              const SizedBox(width: 10),
              Flexible(
                child: Text(
                  loadingLabel ?? 'Memproses...',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.openSans(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: colors.foreground,
                  ),
                ),
              ),
            ],
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 22, color: colors.foreground),
                const SizedBox(width: 10),
              ],
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.openSans(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: colors.foreground,
                  ),
                ),
              ),
            ],
          );

    final buttonStyle = ButtonStyle(
      backgroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled) && !isLoading) {
          return AppColors.border;
        }
        return colors.background;
      }),
      foregroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled) && !isLoading) {
          return AppColors.textSecondary;
        }
        return colors.foreground;
      }),
      side: WidgetStateProperty.resolveWith((states) {
        if (colors.border == null) return BorderSide.none;
        if (states.contains(WidgetState.disabled) && !isLoading) {
          return const BorderSide(color: AppColors.border, width: 1.5);
        }
        return BorderSide(color: colors.border!, width: 1.5);
      }),
      minimumSize: WidgetStateProperty.all(
        Size(isFullWidth ? double.infinity : 0, effectiveHeight),
      ),
      padding: WidgetStateProperty.all(
        const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      ),
      elevation: WidgetStateProperty.all(0),
      shape: WidgetStateProperty.all(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.borderRadius),
        ),
      ),
    );

    return SizedBox(
      width: isFullWidth ? double.infinity : null,
      height: effectiveHeight,
      child: ElevatedButton(
        onPressed: effectiveOnPressed,
        style: buttonStyle,
        child: child,
      ),
    );
  }

  /// Menentukan warna background, teks, dan border berdasarkan [variant].
  ({Color background, Color foreground, Color? border}) _resolveColors() {
    switch (variant) {
      case AppButtonVariant.primary:
        return (
          background: AppColors.primary,
          foreground: AppColors.onPrimary,
          border: null,
        );
      case AppButtonVariant.secondary:
        return (
          background: AppColors.background,
          foreground: AppColors.primary,
          border: AppColors.primary,
        );
      case AppButtonVariant.warning:
        return (
          background: AppColors.warningSurface,
          foreground: AppColors.onWarningSurface,
          border: AppColors.onWarningSurface.withValues(alpha: 0.35),
        );
      case AppButtonVariant.danger:
        return (
          background: AppColors.error,
          foreground: AppColors.onPrimary,
          border: null,
        );
    }
  }
}
