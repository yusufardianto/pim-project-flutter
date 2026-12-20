import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/date_utils.dart';
import '../../../global_widgets/app_badge.dart';
import '../../../global_widgets/app_button.dart';
import '../../../global_widgets/app_card.dart';
import '../../../global_widgets/app_feedback.dart';
import '../../../global_widgets/app_text_field.dart';
import '../../customer/model/customer_model.dart';
import '../controller/visit_controller.dart';
import '../model/visit_item_model.dart';
import '../model/visit_model.dart';
import 'widgets/customer_picker_sheet.dart';
import 'widgets/product_picker_sheet.dart';

/// Halaman Kunjungan Sales dengan 2 kondisi layar yang sangat tegas:
/// - **Kondisi A**: Belum ada kunjungan aktif -> Halaman Mulai Check-In.
/// - **Kondisi B**: Kunjungan sedang aktif -> Halaman Input Kunjungan & Check-Out.
class VisitView extends GetView<VisitController> {
  const VisitView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Obx(() {
        if (controller.isInitializing.value) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircularProgressIndicator(color: AppColors.primary),
                const SizedBox(height: 16),
                Text(
                  'Memuat status kunjungan...',
                  style: AppTheme.bodyText,
                ),
              ],
            ),
          );
        }

        final activeVisit = controller.activeVisit.value;
        if (activeVisit == null) {
          return _CheckInSection(controller: controller);
        }

        return _ActiveVisitSection(
          controller: controller,
          visit: activeVisit,
        );
      }),
    );
  }
}

// =============================================================================
// KONDISI A: BELUM ADA KUNJUNGAN AKTIF (HALAMAN MULAI CHECK-IN)
// =============================================================================

class _CheckInSection extends StatelessWidget {
  const _CheckInSection({required this.controller});

  final VisitController controller;

  Future<void> _openCustomerPicker(BuildContext context) async {
    await controller.refreshCustomers();
    if (!context.mounted) return;

    final picked = await CustomerPickerSheet.show(
      context,
      customers: controller.customers,
      selectedCustomerId: controller.selectedCustomer.value?.id,
    );
    if (picked != null) {
      controller.selectCustomer(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        // ---------------------------------------------------------------------
        // Langkah 1: Pilih Customer
        // ---------------------------------------------------------------------
        _StepSectionHeader(
          stepLabel: 'Langkah 1',
          title: 'Pilih Customer Tujuan',
        ),
        const SizedBox(height: 10),
        Obx(() {
          final selected = controller.selectedCustomer.value;
          return AppCard(
            borderColor:
                selected != null ? AppColors.primary : AppColors.borderStrong,
            onTap: () => _openCustomerPicker(context),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: AppColors.infoSurface,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.storefront_rounded,
                    size: 28,
                    color: AppColors.onInfoSurface,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: selected == null
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Belum Ada Customer Dipilih',
                              style: AppTheme.cardTitle.copyWith(fontSize: 17),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Ketuk kotak ini untuk memilih toko tujuan.',
                              style: AppTheme.bodySecondary,
                            ),
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              selected.name,
                              style: AppTheme.cardTitle,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${selected.city} • ${selected.address}',
                              style: AppTheme.bodySecondary,
                            ),
                          ],
                        ),
                ),
                const SizedBox(width: 8),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.expand_more_rounded,
                      size: 28,
                      color: AppColors.primary,
                    ),
                    Text(
                      selected == null ? 'Pilih' : 'Ganti',
                      style: GoogleFonts.openSans(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        }),
        const SizedBox(height: 24),

        // ---------------------------------------------------------------------
        // Langkah 2: Peta Lokasi Google Maps
        // ---------------------------------------------------------------------
        _StepSectionHeader(
          stepLabel: 'Langkah 2',
          title: 'Peta Lokasi Check-In',
        ),
        const SizedBox(height: 10),

        // Peta GoogleMap (~240dp, sudut membulat)
        Obx(() {
          final hasLoc = controller.hasLocation;
          final target = controller.currentLatLng;

          final markers = <Marker>{
            if (hasLoc)
              Marker(
                markerId: const MarkerId('current_location'),
                position: target,
                icon: BitmapDescriptor.defaultMarkerWithHue(
                  BitmapDescriptor.hueOrange,
                ),
                infoWindow: const InfoWindow(title: 'Lokasi Anda Saat Ini'),
              ),
          };

          return Container(
            height: 240,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppTheme.borderRadius),
              border: Border.all(color: AppColors.border, width: 1.2),
            ),
            clipBehavior: Clip.antiAlias,
            child: Stack(
              children: [
                GoogleMap(
                  initialCameraPosition: CameraPosition(
                    target: target,
                    zoom: hasLoc ? 16.5 : 12.5,
                  ),
                  onMapCreated: controller.onMapCreated,
                  markers: markers,
                  myLocationEnabled: hasLoc,
                  myLocationButtonEnabled: false,
                  zoomControlsEnabled: true,
                  gestureRecognizers: <Factory<OneSequenceGestureRecognizer>>{
                    Factory<OneSequenceGestureRecognizer>(
                      () => EagerGestureRecognizer(),
                    ),
                  },
                ),
                if (controller.isLoadingLocation.value)
                  Positioned.fill(
                    child: Container(
                      color: AppColors.background.withValues(alpha: 0.72),
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const CircularProgressIndicator(
                              color: AppColors.primary,
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'Mencari titik GPS Anda...',
                              style: AppTheme.inputLabel,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          );
        }),
        const SizedBox(height: 12),

        // Tombol Perbarui Lokasi
        Obx(
          () => AppButton(
            label: 'Perbarui Lokasi',
            icon: Icons.my_location_rounded,
            variant: AppButtonVariant.secondary,
            isLoading: controller.isLoadingLocation.value,
            loadingLabel: 'Memperbarui GPS...',
            onPressed: () => controller.fetchCurrentLocation(),
          ),
        ),
        const SizedBox(height: 14),

        // Kotak Info Tanggal, Jam & Koordinat (#BEDEFF)
        Obx(() {
          final dateStr =
              AppDateUtils.formatDateTime(controller.currentTime.value);
          final lat = controller.currentLat.value;
          final lng = controller.currentLng.value;
          final coordStr = (lat != null && lng != null)
              ? 'Lat: ${lat.toStringAsFixed(6)}  |  Lng: ${lng.toStringAsFixed(6)}'
              : 'Koordinat belum terkunci. Tekan "Perbarui Lokasi".';

          return AppCard(
            backgroundColor: AppColors.infoSurface,
            borderColor: AppColors.onInfoSurface.withValues(alpha: 0.25),
            showShadow: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.schedule_rounded,
                      size: 22,
                      color: AppColors.onInfoSurface,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        dateStr,
                        style: GoogleFonts.openSans(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.onInfoSurface,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 2),
                      child: Icon(
                        Icons.gps_fixed_rounded,
                        size: 20,
                        color: AppColors.onInfoSurface,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        coordStr,
                        style: GoogleFonts.openSans(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.onInfoSurface,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        }),

        // Kotak Peringatan GPS (#FFF2A7) jika GPS mati / izin ditolak
        Obx(() {
          final error = controller.locationError.value;
          if (error == null) return const SizedBox.shrink();

          return Padding(
            padding: const EdgeInsets.only(top: 14),
            child: AppCard(
              backgroundColor: AppColors.warningSurface,
              borderColor: AppColors.onWarningSurface.withValues(alpha: 0.35),
              showShadow: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.warning_amber_rounded,
                        size: 26,
                        color: AppColors.onWarningSurface,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Lokasi GPS Belum Aktif',
                          style: AppTheme.cardTitle.copyWith(
                            fontSize: 17,
                            color: AppColors.onWarningSurface,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    error,
                    style: AppTheme.bodyText.copyWith(
                      color: AppColors.onWarningSurface,
                    ),
                  ),
                  const SizedBox(height: 12),
                  AppButton(
                    label: 'Buka Pengaturan / Coba Lagi',
                    icon: Icons.settings_rounded,
                    variant: AppButtonVariant.secondary,
                    onPressed: controller.handleLocationRecovery,
                  ),
                ],
              ),
            ),
          );
        }),
        const SizedBox(height: 24),

        // Tombol Utama: CHECK-IN SEKARANG (#930031, min tinggi 54dp)
        Obx(() {
          final CustomerModel? selected = controller.selectedCustomer.value;
          return AppButton(
            label: 'CHECK-IN SEKARANG',
            icon: Icons.login_rounded,
            height: 56,
            isLoading: controller.isCheckingIn.value,
            loadingLabel: 'Mencatat Check-In...',
            onPressed: selected == null
                ? () => AppFeedback.showWarning(
                      title: 'Pilih Customer Dahulu',
                      message:
                          'Silakan pilih toko tujuan pada Langkah 1 sebelum Check-In.',
                    )
                : () => controller.startCheckIn(selected),
          );
        }),
      ],
    );
  }
}

// =============================================================================
// KONDISI B: KUNJUNGAN SEDANG AKTIF (INPUT KUNJUNGAN & CHECK-OUT)
// =============================================================================

class _ActiveVisitSection extends StatelessWidget {
  const _ActiveVisitSection({
    required this.controller,
    required this.visit,
  });

  final VisitController controller;
  final VisitModel visit;

  Future<void> _openAddProductSheet(BuildContext context) async {
    final result = await ProductPickerSheet.show(
      context,
      masterItems: controller.masterItems,
    );
    print("asd asd $result");
    if (result != null) {
      await controller.addOrUpdateItem(result.item, result.qty);
    }
  }

  Future<void> _openEditProductSheet(
    BuildContext context,
    VisitItemModel visitItem,
  ) async {
    final master = controller.findMasterItemByCode(visitItem.itemCode);
    if (master == null) return;

    final result = await ProductPickerSheet.show(
      context,
      masterItems: controller.masterItems,
      initialItem: master,
      initialQty: visitItem.qty,
    );
    if (result != null) {
      await controller.addOrUpdateItem(result.item, result.qty);
    }
  }

  Future<void> _confirmDeleteItem(VisitItemModel visitItem) async {
    final confirmed = await AppFeedback.showConfirmDialog(
      title: 'Hapus Produk?',
      message: 'Hapus ${visitItem.itemName} (${visitItem.qty} ${visitItem.unit}) '
          'dari daftar produk kunjungan ini?',
      confirmLabel: 'Ya, Hapus',
      cancelLabel: 'Batal',
      icon: Icons.delete_outline_rounded,
      isDanger: true,
    );
    if (confirmed) {
      await controller.removeItem(visitItem.itemCode);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 36),
      children: [
        // ---------------------------------------------------------------------
        // Banner Status Mencolok (#FFF2A7, teks gelap #4A3500)
        // ---------------------------------------------------------------------
        AppCard(
          backgroundColor: AppColors.warningSurface,
          borderColor: AppColors.onWarningSurface.withValues(alpha: 0.35),
          showShadow: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 2),
                    child: Icon(
                      Icons.notifications_active_rounded,
                      size: 26,
                      color: AppColors.onWarningSurface,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'KUNJUNGAN SEDANG AKTIF — Jangan lupa Check-Out setelah selesai',
                      style: GoogleFonts.openSans(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.onWarningSurface,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Divider(height: 1, color: AppColors.onWarningSurface),
              const SizedBox(height: 12),
              Text(
                visit.customerName,
                style: AppTheme.cardTitle.copyWith(
                  fontSize: 19,
                  color: AppColors.onWarningSurface,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Check-In: ${AppDateUtils.formatDateTime(visit.checkInAt)}',
                style: GoogleFonts.openSans(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppColors.onWarningSurface,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Koordinat: Lat ${visit.checkInLat.toStringAsFixed(6)}, '
                'Lng ${visit.checkInLng.toStringAsFixed(6)}',
                style: GoogleFonts.openSans(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w500,
                  color: AppColors.onWarningSurface,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // ---------------------------------------------------------------------
        // Bagian 1: Produk Saingan (Free Text)
        // ---------------------------------------------------------------------
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                '1. Produk Saingan di Toko',
                style: AppTheme.cardTitle,
              ),
              const SizedBox(height: 12),
              AppTextField(
                label: 'Catatan Produk Saingan',
                controller: controller.competitorController,
                hintText:
                    'Tulis nama produk saingan yang dijual di toko ini...',
                minLines: 3,
                maxLines: 5,
              ),
              const SizedBox(height: 14),
              Obx(
                () => AppButton(
                  label: 'Simpan Catatan Saingan',
                  icon: Icons.save_outlined,
                  variant: AppButtonVariant.secondary,
                  isLoading: controller.isSavingCompetitor.value,
                  loadingLabel: 'Menyimpan catatan...',
                  onPressed: () => controller.saveCompetitorProducts(
                    controller.competitorController.text,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // ---------------------------------------------------------------------
        // Bagian 2: Produk PIM & Helmigs yang Dijual
        // ---------------------------------------------------------------------
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '2. Produk PIM & Helmigs Dijual',
                      style: AppTheme.cardTitle,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.infoSurface,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${visit.items.length} Item',
                      style: GoogleFonts.openSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.onInfoSurface,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Tombol besar tambah produk
              AppButton(
                label: '+ Tambah Produk PIM / Helmigs',
                icon: Icons.add_shopping_cart_rounded,
                variant: AppButtonVariant.secondary,
                onPressed: () => _openAddProductSheet(context),
              ),
              const SizedBox(height: 16),

              // Daftar produk terjual
              if (visit.items.isEmpty)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceSubtle,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Text(
                    'Belum ada produk PIM / Helmigs yang dicatat. '
                    'Tekan tombol di atas untuk menambahkan.',
                    textAlign: TextAlign.center,
                    style: AppTheme.bodySecondary,
                  ),
                )
              else
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: visit.items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final item = visit.items[index];
                    return _RecordedVisitItemTile(
                      item: item,
                      onEdit: () => _openEditProductSheet(context, item),
                      onDelete: () => _confirmDeleteItem(item),
                    );
                  },
                ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // ---------------------------------------------------------------------
        // Bagian 3: Tombol CHECK-OUT SEKARANG
        // ---------------------------------------------------------------------
        Obx(
          () => AppButton(
            label: 'CHECK-OUT SEKARANG',
            icon: Icons.logout_rounded,
            height: 56,
            variant: AppButtonVariant.primary,
            isLoading: controller.isCheckingOut.value,
            loadingLabel: 'Mengambil GPS Check-Out...',
            onPressed: controller.finishCheckOut,
          ),
        ),
      ],
    );
  }
}

/// Header langkah bernomor yang jelas untuk Kondisi A.
class _StepSectionHeader extends StatelessWidget {
  const _StepSectionHeader({
    required this.stepLabel,
    required this.title,
  });

  final String stepLabel;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            stepLabel,
            style: GoogleFonts.openSans(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: AppColors.onPrimary,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            title,
            style: AppTheme.cardTitle,
          ),
        ),
      ],
    );
  }
}

/// Item produk PIM / HELMIGS yang sudah dicatat pada kunjungan aktif.
class _RecordedVisitItemTile extends StatelessWidget {
  const _RecordedVisitItemTile({
    required this.item,
    required this.onEdit,
    required this.onDelete,
  });

  final VisitItemModel item;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceSubtle,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              item.brand.toUpperCase() == 'HELMIGS'
                  ? const AppBadge.brandHelmigs()
                  : const AppBadge.brandPim(),
              Text(
                item.itemCode,
                style: GoogleFonts.openSans(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            item.itemName,
            style: AppTheme.cardTitle.copyWith(fontSize: 16.5),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.borderStrong),
                ),
                child: Text(
                  'Jumlah: ${item.qty} ${item.unit}',
                  style: GoogleFonts.openSans(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Tombol Ubah & Hapus berlabel jelas
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onEdit,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 46),
                    foregroundColor: AppColors.primary,
                    side: const BorderSide(color: AppColors.primary),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  icon: const Icon(Icons.edit_outlined, size: 20),
                  label: const Text('Ubah Qty'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onDelete,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 46),
                    foregroundColor: AppColors.error,
                    side: const BorderSide(color: AppColors.error),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  icon: const Icon(Icons.delete_outline_rounded, size: 20),
                  label: const Text('Hapus'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
