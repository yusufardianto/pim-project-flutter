import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_theme.dart';

/// Komponen kartu (card) serbaguna untuk aplikasi **Sales Tracker**.
///
/// Secara default menampilkan latar putih bersih (`#FFFFFF`), garis tepi halus
/// (`#E2E8F0`), dan bayangan sangat tipis agar layar tetap lega.
///
/// Mendukung pewarnaan latar khusus (tint) sesuai aturan desain:
/// - Info / surface lembut: `AppColors.infoSurface` (`#BEDEFF`)
/// - Highlight kunjungan aktif / box catatan: `AppColors.warningSurface` (`#FFF2A7`)
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.backgroundColor = AppColors.surface,
    this.borderColor,
    this.padding = const EdgeInsets.all(16),
    this.margin = EdgeInsets.zero,
    this.borderRadius = AppTheme.borderRadius,
    this.onTap,
    this.showShadow = true,
  });

  /// Isi konten di dalam card.
  final Widget child;

  /// Warna latar belakang card (default: putih bersih `#FFFFFF`).
  final Color backgroundColor;

  /// Warna garis tepi opsional (default: `#E2E8F0`).
  final Color? borderColor;

  /// Jarak dalam (padding) konten card (default: `16dp` di semua sisi).
  final EdgeInsetsGeometry padding;

  /// Jarak luar (margin) card.
  final EdgeInsetsGeometry margin;

  /// Radius sudut card (default: `12dp`).
  final double borderRadius;

  /// Callback opsional jika card dapat ditekan oleh pengguna.
  final VoidCallback? onTap;

  /// Menampilkan bayangan halus untuk memisahkan card dari latar belakang.
  final bool showShadow;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(borderRadius);
    final effectiveBorderColor = borderColor ?? AppColors.border;

    return Container(
      margin: margin,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: radius,
        border: Border.all(color: effectiveBorderColor, width: 1),
        boxShadow: showShadow
            ? const [
                BoxShadow(
                  color: AppColors.shadow,
                  blurRadius: 8,
                  offset: Offset(0, 2),
                ),
              ]
            : null,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        child: onTap != null
            ? InkWell(
                onTap: onTap,
                borderRadius: radius,
                child: Padding(
                  padding: padding,
                  child: child,
                ),
              )
            : Padding(
                padding: padding,
                child: child,
              ),
      ),
    );
  }
}
