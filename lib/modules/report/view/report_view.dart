import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/date_utils.dart';
import '../../../global_widgets/app_badge.dart';
import '../../../global_widgets/app_button.dart';
import '../../../global_widgets/app_card.dart';
import '../../../global_widgets/app_empty_state.dart';
import '../controller/report_controller.dart';
import '../model/visit_report_item_model.dart';

/// Halaman Laporan Check-In/Out & Jarak Antar Kunjungan.
///
/// Menampilkan:
/// - Filter rentang tanggal (chip cepat & Pilih Tanggal).
/// - Kartu ringkasan berlatar `#BEDEFF` berisi **Total Kunjungan**, **Total
///   Jarak Tempuh**, serta tombol **"Lihat Peta Rute"**.
/// - Daftar kronologis kunjungan (`A`, `B`, `C`, ...) diselingi pill jarak
///   mencolok berlatar `#FFF2A7`.
class ReportView extends GetView<ReportController> {
  const ReportView({super.key});

  Future<void> _pickCustomDateRange(BuildContext context) async {
    final now = DateTime.now();
    final initialStart = controller.startDate.value.isBefore(DateTime(2020))
        ? now.subtract(const Duration(days: 29))
        : controller.startDate.value;
    final initialEnd = controller.endDate.value.isAfter(now)
        ? now
        : controller.endDate.value;

    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020, 1, 1),
      lastDate: DateTime(now.year + 1, 12, 31),
      initialDateRange: DateTimeRange(start: initialStart, end: initialEnd),
      helpText: 'Pilih Rentang Tanggal Laporan',
      cancelText: 'Batal',
      confirmText: 'Terapkan',
      saveText: 'Terapkan',
      builder: (ctx, child) {
        return Theme(
          data: Theme.of(ctx).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: AppColors.onPrimary,
              surface: AppColors.background,
              onSurface: AppColors.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      await controller.applyCustomDateRange(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: controller.fetchVisitsReport,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 36),
          children: [
            // 1. Filter Rentang Tanggal
            _buildFilterCard(context),
            const SizedBox(height: 16),

            // 2. Kartu Ringkasan (#BEDEFF) + Daftar Kronologis
            Obx(() {
              if (controller.isLoading.value &&
                  controller.reportItems.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 64),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const CircularProgressIndicator(
                          color: AppColors.primary,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Memuat laporan kunjungan...',
                          style: AppTheme.bodyText,
                        ),
                      ],
                    ),
                  ),
                );
              }

              final items = controller.reportItems;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildSummaryCard(),
                  const SizedBox(height: 20),
                  if (items.isEmpty)
                    AppEmptyState(
                      icon: Icons.route_outlined,
                      title: 'Belum Ada Kunjungan',
                      message:
                          'Tidak ada catatan kunjungan pada periode '
                          '"${controller.periodLabel}".',
                      actionLabel: 'Lihat Semua Periode',
                      actionIcon: Icons.date_range_rounded,
                      onAction: () =>
                          controller.applyPreset(ReportDatePreset.all),
                    )
                  else ...[
                    Text(
                      'Urutan Kunjungan (Kronologis)',
                      style: AppTheme.cardTitle,
                    ),
                    const SizedBox(height: 12),
                    ...items.map((item) => _buildTimelineEntry(item)),
                  ],
                ],
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterCard(BuildContext context) {
    return Obx(() {
      final preset = controller.selectedPreset.value;
      return AppCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.calendar_month_rounded,
                  size: 22,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Periode: ${controller.periodLabel}',
                    style: AppTheme.cardTitle.copyWith(fontSize: 16.5),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _ReportFilterChip(
                  label: 'Hari Ini',
                  isActive: preset == ReportDatePreset.today,
                  onTap: () => controller.applyPreset(ReportDatePreset.today),
                ),
                _ReportFilterChip(
                  label: '7 Hari',
                  isActive: preset == ReportDatePreset.last7Days,
                  onTap: () =>
                      controller.applyPreset(ReportDatePreset.last7Days),
                ),
                _ReportFilterChip(
                  label: '30 Hari',
                  isActive: preset == ReportDatePreset.last30Days,
                  onTap: () =>
                      controller.applyPreset(ReportDatePreset.last30Days),
                ),
                _ReportFilterChip(
                  label: 'Semua',
                  isActive: preset == ReportDatePreset.all,
                  onTap: () => controller.applyPreset(ReportDatePreset.all),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: OutlinedButton.icon(
                onPressed: () => _pickCustomDateRange(context),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  side: const BorderSide(color: AppColors.primary, width: 1.5),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                icon: const Icon(Icons.date_range_rounded, size: 22),
                label: Text(
                  'Pilih Tanggal',
                  style: GoogleFonts.openSans(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    });
  }

  /// Kartu Ringkasan berlatar `#BEDEFF` dengan teks gelap & tombol "Lihat Peta Rute".
  Widget _buildSummaryCard() {
    return AppCard(
      backgroundColor: AppColors.infoSurface,
      borderColor: AppColors.onInfoSurface.withValues(alpha: 0.25),
      showShadow: false,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: _SummaryMetricBox(
                  label: 'Total Kunjungan',
                  value: '${controller.totalVisits} Toko',
                  icon: Icons.storefront_rounded,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _SummaryMetricBox(
                  label: 'Total Jarak Tempuh',
                  value: controller.formattedTotalDistance,
                  icon: Icons.route_rounded,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          AppButton(
            label: 'Lihat Peta Rute',
            icon: Icons.map_rounded,
            onPressed: controller.openRouteMap,
          ),
          const SizedBox(height: 10),
          // Tombol Unduh PDF & Bagikan ke WA / Sosmed
          Obx(
            () {
              final busy = controller.isExportingPdf;
              return Row(
                children: [
                  Expanded(
                    child: AppButton(
                      label: 'Unduh PDF',
                      icon: Icons.picture_as_pdf_rounded,
                      variant: AppButtonVariant.secondary,
                      isLoading: controller.isDownloadingPdf.value,
                      loadingLabel: 'Membuat...',
                      onPressed: busy ? null : controller.downloadPdfReport,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: AppButton(
                      label: 'Bagikan PDF',
                      icon: Icons.share_rounded,
                      variant: AppButtonVariant.secondary,
                      isLoading: controller.isSharingPdf.value,
                      loadingLabel: 'Menyiapkan...',
                      onPressed: busy ? null : controller.sharePdfReport,
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  /// Satu entri kronologis: pill jarak `#FFF2A7` (jika bukan A) + card kunjungan.
  Widget _buildTimelineEntry(VisitReportItemModel item) {
    final visit = item.visit;
    final hasPrevDistance = item.distanceFromPreviousMeters != null &&
        item.previousSequenceLabel != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Konektor / Pill Jarak mencolok (#FFF2A7) di antara card
        if (hasPrevDistance)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: AppColors.warningSurface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.onWarningSurface.withValues(alpha: 0.35),
                    width: 1.2,
                  ),
                ),
                child: Text(
                  '↓ Jarak dari Kunjungan ${item.previousSequenceLabel} ke '
                  '${item.sequenceLabel}: ${item.formattedDistanceFromPrevious}',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.openSans(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.onWarningSurface,
                  ),
                ),
              ),
            ),
          )
        else
          const SizedBox(height: 4),

        // Kartu detail kunjungan
        AppCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Baris atas: Badge Huruf Urutan + Nama Customer & Kota + Status
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      item.sequenceLabel,
                      style: GoogleFonts.openSans(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: AppColors.onPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          visit.customerName,
                          style: AppTheme.cardTitle,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          visit.customerCity,
                          style: AppTheme.bodySecondary.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  visit.isActive
                      ? const AppBadge.visitActive(label: 'Aktif')
                      : const AppBadge.visitCompleted(label: 'Selesai'),
                ],
              ),
              const SizedBox(height: 14),
              const Divider(height: 1),
              const SizedBox(height: 12),

              // Waktu Check-In, Check-Out, Alamat & Koordinat
              if (visit.customerAddress.trim().isNotEmpty) ...[
                _InfoRow(
                  icon: Icons.place_outlined,
                  label: 'Alamat',
                  value: '${visit.customerAddress}, ${visit.customerCity}',
                ),
                const SizedBox(height: 8),
              ],
              _InfoRow(
                icon: Icons.login_rounded,
                label: 'Check-In',
                value: AppDateUtils.formatDateTime(visit.checkInAt),
              ),
              const SizedBox(height: 8),
              _InfoRow(
                icon: Icons.logout_rounded,
                label: 'Check-Out',
                value: visit.checkOutAt != null
                    ? AppDateUtils.formatDateTime(visit.checkOutAt!)
                    : 'Belum Check-Out (Masih Aktif)',
              ),
              const SizedBox(height: 8),

              // Koordinat Check-In
              _InfoRow(
                icon: Icons.gps_fixed_rounded,
                label: 'Koordinat',
                value:
                    'Lat ${visit.checkInLat.toStringAsFixed(6)}, '
                    'Lng ${visit.checkInLng.toStringAsFixed(6)}',
              ),
              const SizedBox(height: 12),

              // Ringkasan item terjual
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surfaceSubtle,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.border),
                ),
                child: Text(
                  'Produk Terjual: ${visit.items.length} jenis produk '
                  '(Total ${visit.totalQty} unit)',
                  style: GoogleFonts.openSans(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),

              // Catatan produk saingan jika ada
              if (visit.competitorProducts.trim().isNotEmpty) ...[
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.warningSurface.withValues(alpha: 0.55),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: AppColors.onWarningSurface.withValues(alpha: 0.25),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Catatan Produk Saingan:',
                        style: GoogleFonts.openSans(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.onWarningSurface,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        visit.competitorProducts,
                        style: GoogleFonts.openSans(
                          fontSize: 15,
                          color: AppColors.onWarningSurface,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _SummaryMetricBox extends StatelessWidget {
  const _SummaryMetricBox({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.background.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: AppColors.onInfoSurface),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  style: GoogleFonts.openSans(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.onInfoSurface,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: AppTheme.metricNumber.copyWith(
              fontSize: 22,
              color: AppColors.onInfoSurface,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(icon, size: 19, color: AppColors.textSecondary),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: RichText(
            text: TextSpan(
              text: '$label: ',
              style: GoogleFonts.openSans(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
              children: [
                TextSpan(
                  text: value,
                  style: GoogleFonts.openSans(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ReportFilterChip extends StatelessWidget {
  const _ReportFilterChip({
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  final String label;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: isActive ? AppColors.infoSurface : AppColors.background,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isActive
                ? AppColors.onInfoSurface.withValues(alpha: 0.45)
                : AppColors.borderStrong,
            width: isActive ? 1.5 : 1,
          ),
        ),
        child: Text(
          label,
          style: GoogleFonts.openSans(
            fontSize: 15,
            fontWeight: isActive ? FontWeight.w700 : FontWeight.w600,
            color: isActive ? AppColors.onInfoSurface : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}
