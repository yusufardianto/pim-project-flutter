import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_theme.dart';
import 'app_button.dart';

/// Komponen tampilan saat data masih kosong atau hasil pencarian tidak ditemukan.
///
/// Menampilkan ikon besar dalam lingkaran lembut, judul yang jelas (18sp Bold),
/// pesan penjelasan (16sp), serta tombol aksi opsional.
class AppEmptyState extends StatelessWidget {
  const AppEmptyState({
    super.key,
    required this.title,
    required this.message,
    this.icon = Icons.inbox_outlined,
    this.actionLabel,
    this.actionIcon,
    this.onAction,
  });

  /// Judul utama status kosong (contoh: `'Belum Ada Kunjungan Hari Ini'`).
  final String title;

  /// Penjelasan singkat dan ramah untuk pengguna.
  final String message;

  /// Ikon besar yang menggambarkan konteks data kosong.
  final IconData icon;

  /// Label tombol aksi opsional (jika diisi bersama [onAction], tombol tampil).
  final String? actionLabel;

  /// Ikon opsional untuk tombol aksi.
  final IconData? actionIcon;

  /// Callback ketika tombol aksi ditekan.
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Lingkaran lembut #BEDEFF dengan ikon gelap kontras tinggi
            Container(
              width: 84,
              height: 84,
              decoration: const BoxDecoration(
                color: AppColors.infoSurface,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 42,
                color: AppColors.onInfoSurface,
              ),
            ),
            const SizedBox(height: 20),

            // Judul minimal 18sp Bold
            Text(
              title,
              textAlign: TextAlign.center,
              style: AppTheme.cardTitle,
            ),
            const SizedBox(height: 8),

            // Pesan penjelasan 16sp
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppTheme.bodyText.copyWith(
                color: AppColors.textSecondary,
              ),
            ),

            // Tombol aksi opsional
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 24),
              AppButton(
                label: actionLabel!,
                icon: actionIcon,
                onPressed: onAction,
                isFullWidth: false,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
