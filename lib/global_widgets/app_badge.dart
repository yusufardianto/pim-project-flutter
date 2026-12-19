import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../core/theme/app_colors.dart';

/// Jenis tampilan badge yang sudah dipastikan kontras warnanya.
enum AppBadgeType {
  /// Brand PIM / Info: latar `#BEDEFF`, teks gelap `#0B3559`.
  pim,

  /// Brand HELMIGS / Aksen sekunder: latar `#FFA500`, teks gelap `#1A1A1A`.
  /// (TIDAK PERNAH menggunakan teks putih di atas oranye).
  helmigs,

  /// Kunjungan aktif / Peringatan: latar `#FFF2A7`, teks gelap `#4A3500`.
  activeVisit,

  /// Kunjungan selesai / Sukses: latar `#DCFCE7`, teks gelap `#14532D`.
  completed,

  /// Kunjungan dibatalkan / Gagal: latar `#FEE2E2`, teks gelap `#7F1D1D`.
  cancelled,

  /// Penanda penting: latar `#930031`, teks putih `#FFFFFF`.
  primary,
}

/// Komponen badge/label ringkas untuk menampilkan brand (PIM / HELMIGS)
/// maupun status kunjungan sales.
///
/// Contoh penggunaan:
/// ```dart
/// AppBadge.brandPim()
/// AppBadge.brandHelmigs()
/// AppBadge(label: 'Sedang Berkunjung', type: AppBadgeType.activeVisit, icon: Icons.location_on)
/// ```
class AppBadge extends StatelessWidget {
  const AppBadge({
    super.key,
    required this.label,
    required this.type,
    this.icon,
  });

  /// Shortcut siap pakai untuk badge brand **PIM**.
  const AppBadge.brandPim({
    super.key,
    this.label = 'PIM',
    this.icon,
  }) : type = AppBadgeType.pim;

  /// Shortcut siap pakai untuk badge brand **HELMIGS**.
  const AppBadge.brandHelmigs({
    super.key,
    this.label = 'HELMIGS',
    this.icon,
  }) : type = AppBadgeType.helmigs;

  /// Shortcut siap pakai untuk status kunjungan sedang berlangsung.
  const AppBadge.visitActive({
    super.key,
    this.label = 'Sedang Berkunjung',
    this.icon = Icons.timelapse_rounded,
  }) : type = AppBadgeType.activeVisit;

  /// Shortcut siap pakai untuk status kunjungan selesai.
  const AppBadge.visitCompleted({
    super.key,
    this.label = 'Selesai',
    this.icon = Icons.check_circle_outline_rounded,
  }) : type = AppBadgeType.completed;

  /// Shortcut siap pakai untuk status kunjungan batal / belum selesai.
  const AppBadge.visitCancelled({
    super.key,
    this.label = 'Dibatalkan',
    this.icon = Icons.cancel_outlined,
  }) : type = AppBadgeType.cancelled;

  /// Teks yang tampil di dalam badge.
  final String label;

  /// Jenis warna badge yang menentukan pasangan warna latar & teks kontras.
  final AppBadgeType type;

  /// Ikon opsional di sebelah kiri label.
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final palette = _resolvePalette();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: palette.background,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: palette.foreground.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 16, color: palette.foreground),
            const SizedBox(width: 6),
          ],
          Text(
            label,
            style: GoogleFonts.openSans(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: palette.foreground,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }

  ({Color background, Color foreground}) _resolvePalette() {
    switch (type) {
      case AppBadgeType.pim:
        return (
          background: AppColors.infoSurface,
          foreground: AppColors.onInfoSurface,
        );
      case AppBadgeType.helmigs:
        return (
          background: AppColors.secondary,
          foreground: AppColors.onSecondary,
        );
      case AppBadgeType.activeVisit:
        return (
          background: AppColors.warningSurface,
          foreground: AppColors.onWarningSurface,
        );
      case AppBadgeType.completed:
        return (
          background: AppColors.successSurface,
          foreground: AppColors.onSuccessSurface,
        );
      case AppBadgeType.cancelled:
        return (
          background: AppColors.errorSurface,
          foreground: AppColors.onErrorSurface,
        );
      case AppBadgeType.primary:
        return (
          background: AppColors.primary,
          foreground: AppColors.onPrimary,
        );
    }
  }
}
