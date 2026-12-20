import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../global_widgets/app_badge.dart';
import '../../../global_widgets/app_card.dart';
import '../../../global_widgets/app_empty_state.dart';
import '../controller/dashboard_controller.dart';
import '../model/top_product_model.dart';

/// Halaman Dashboard — menampilkan **Top 5 Produk Terjual Paling Banyak**
/// lengkap dengan filter rentang tanggal, grafik batang (`fl_chart`), dan
/// daftar peringkat #1–#5 yang lega dan mudah dibaca pengguna Senior / Boomers.
class DashboardView extends GetView<DashboardController> {
  const DashboardView({super.key});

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
      helpText: 'Pilih Rentang Tanggal',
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
        onRefresh: controller.fetchTopProducts,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
          children: [
            // 1. Header Periode & Filter Cepat
            _buildPeriodHeader(context),
            const SizedBox(height: 18),

            // 2. Konten Grafik & Daftar Peringkat 1-5
            Obx(() {
              if (controller.isLoading.value &&
                  controller.topProducts.isEmpty) {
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
                          'Memuat data produk terlaris...',
                          style: AppTheme.bodyText,
                        ),
                      ],
                    ),
                  ),
                );
              }

              final products = controller.topProducts;
              if (products.isEmpty) {
                return AppEmptyState(
                  icon: Icons.bar_chart_rounded,
                  title: 'Belum Ada Penjualan',
                  message:
                      'Tidak ada data produk terjual pada periode '
                      '"${controller.periodLabel}".',
                  actionLabel: 'Lihat Semua Periode',
                  actionIcon: Icons.date_range_rounded,
                  onAction: () =>
                      controller.applyPreset(DashboardDatePreset.all),
                );
              }

              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Kartu Grafik Batang Top 5
                  _TopProductsBarChartCard(products: products),
                  const SizedBox(height: 20),

                  // Judul Daftar Peringkat
                  Text(
                    'Daftar Peringkat 1–${products.length}',
                    style: AppTheme.cardTitle,
                  ),
                  const SizedBox(height: 12),

                  // Daftar Card Peringkat
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: products.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      return _RankingProductCard(
                        rank: index + 1,
                        product: products[index],
                      );
                    },
                  ),
                ],
              );
            }),
          ],
        ),
      ),
    );
  }

  /// Header filter periode cepat + tombol "Pilih Tanggal" + info periode aktif.
  Widget _buildPeriodHeader(BuildContext context) {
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

            // Chip filter cepat
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _PeriodFilterChip(
                  label: 'Hari Ini',
                  isActive: preset == DashboardDatePreset.today,
                  onTap: () =>
                      controller.applyPreset(DashboardDatePreset.today),
                ),
                _PeriodFilterChip(
                  label: '7 Hari',
                  isActive: preset == DashboardDatePreset.last7Days,
                  onTap: () =>
                      controller.applyPreset(DashboardDatePreset.last7Days),
                ),
                _PeriodFilterChip(
                  label: '30 Hari',
                  isActive: preset == DashboardDatePreset.last30Days,
                  onTap: () =>
                      controller.applyPreset(DashboardDatePreset.last30Days),
                ),
                _PeriodFilterChip(
                  label: 'Semua',
                  isActive: preset == DashboardDatePreset.all,
                  onTap: () => controller.applyPreset(DashboardDatePreset.all),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Tombol Pilih Tanggal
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
}

/// Chip filter periode (aktif: `#BEDEFF` teks gelap tebal; tidak aktif: putih border abu).
class _PeriodFilterChip extends StatelessWidget {
  const _PeriodFilterChip({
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

/// Kartu Grafik Batang Top 5 Produk menggunakan `fl_chart`.
class _TopProductsBarChartCard extends StatelessWidget {
  const _TopProductsBarChartCard({required this.products});

  final List<TopProductModel> products;

  @override
  Widget build(BuildContext context) {
    final maxQty = products
        .map((e) => e.totalQty)
        .fold<int>(0, (prev, el) => el > prev ? el : prev);
    final double chartMaxY = maxQty <= 0 ? 10 : (maxQty * 1.25).ceilToDouble();
    final double yInterval = (chartMaxY / 4).ceilToDouble().clamp(1, 100000);

    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Top 5 Produk Terjual Paling Banyak',
            style: AppTheme.cardTitle,
          ),
          const SizedBox(height: 6),
          Text(
            'Ketuk batang grafik untuk melihat detail nama produk & jumlah.',
            style: AppTheme.bodySecondary.copyWith(fontSize: 14),
          ),
          const SizedBox(height: 12),

          // Legenda warna bar (#930031 untuk #1, #FFA500 untuk #2-#5)
          const Wrap(
            spacing: 16,
            runSpacing: 6,
            children: [
              _LegendItem(color: AppColors.primary, label: 'Peringkat #1'),
              _LegendItem(
                color: AppColors.secondary,
                label: 'Peringkat #2 – #5',
              ),
            ],
          ),
          const SizedBox(height: 20),

          SizedBox(
            height: 240,
            child: BarChart(
              BarChartData(
                maxY: chartMaxY,
                alignment: BarChartAlignment.spaceAround,
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: yInterval,
                  getDrawingHorizontalLine: (_) => const FlLine(
                    color: AppColors.border,
                    strokeWidth: 1,
                  ),
                ),
                borderData: FlBorderData(
                  show: true,
                  border: const Border(
                    bottom: BorderSide(color: AppColors.borderStrong, width: 1),
                    left: BorderSide(color: AppColors.borderStrong, width: 1),
                  ),
                ),
                barTouchData: BarTouchData(
                  enabled: true,
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipColor: (_) => AppColors.textPrimary,
                    tooltipRoundedRadius: 10,
                    tooltipPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                      final product = products[group.x.toInt()];
                      return BarTooltipItem(
                        '#${group.x + 1} ${product.itemName}\n',
                        GoogleFonts.openSans(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.onPrimary,
                        ),
                        children: [
                          TextSpan(
                            text: '${product.totalQty} ${product.unit}',
                            style: GoogleFonts.openSans(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppColors.warningSurface,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 40,
                      interval: yInterval,
                      getTitlesWidget: (value, meta) {
                        if (value == meta.max) return const SizedBox.shrink();
                        return Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: Text(
                            value.toInt().toString(),
                            style: GoogleFonts.openSans(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 48,
                      getTitlesWidget: (value, meta) {
                        final idx = value.toInt();
                        if (idx < 0 || idx >= products.length) {
                          return const SizedBox.shrink();
                        }
                        final item = products[idx];
                        return Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '#${idx + 1}',
                                style: GoogleFonts.openSans(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: idx == 0
                                      ? AppColors.primary
                                      : AppColors.textPrimary,
                                ),
                              ),
                              Text(
                                '${item.totalQty} ${item.unit}',
                                style: GoogleFonts.openSans(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ),
                barGroups: List.generate(products.length, (index) {
                  final item = products[index];
                  final isFirst = index == 0;
                  return BarChartGroupData(
                    x: index,
                    barRods: [
                      BarChartRodData(
                        toY: item.totalQty.toDouble(),
                        width: 30,
                        color: isFirst
                            ? AppColors.primary
                            : AppColors.secondary,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(8),
                        ),
                      ),
                    ],
                  );
                }),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: GoogleFonts.openSans(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}

/// Kartu satuan pada daftar peringkat #1–#5 di bawah grafik.
class _RankingProductCard extends StatelessWidget {
  const _RankingProductCard({
    required this.rank,
    required this.product,
  });

  final int rank;
  final TopProductModel product;

  @override
  Widget build(BuildContext context) {
    final isFirst = rank == 1;

    return AppCard(
      padding: const EdgeInsets.all(14),
      borderColor: isFirst ? AppColors.primary : AppColors.border,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Badge bulat nomor ranking (#930031 untuk #1, #BEDEFF untuk lainnya)
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: isFirst ? AppColors.primary : AppColors.infoSurface,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              '#$rank',
              style: GoogleFonts.openSans(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: isFirst
                    ? AppColors.onPrimary
                    : AppColors.onInfoSurface,
              ),
            ),
          ),
          const SizedBox(width: 12),

          // Nama produk, kode item, & badge brand
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.itemName,
                  style: GoogleFonts.openSans(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    product.brand.toUpperCase() == 'HELMIGS'
                        ? const AppBadge.brandHelmigs()
                        : const AppBadge.brandPim(),
                    Text(
                      product.itemCode,
                      style: GoogleFonts.openSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),

          // Total terjual besar (misal "48 BTL")
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${product.totalQty}',
                style: AppTheme.metricNumber.copyWith(
                  fontSize: 22,
                  color: isFirst ? AppColors.primary : AppColors.textPrimary,
                ),
              ),
              Text(
                product.unit,
                style: GoogleFonts.openSans(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
