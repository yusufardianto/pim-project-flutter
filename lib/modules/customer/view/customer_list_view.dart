import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../global_widgets/app_button.dart';
import '../../../global_widgets/app_card.dart';
import '../../../global_widgets/app_empty_state.dart';
import '../../../global_widgets/app_search_bar.dart';
import '../controller/customer_controller.dart';
import '../model/customer_model.dart';

/// Halaman Daftar Customer / Toko pada modul Customer.
///
/// Fitur utama:
/// - Kotak pencarian real-time berdasarkan Nama Customer atau Kota.
/// - Daftar kartu toko (`AppCard`) berisi thumbnail foto, nama 18sp Bold,
///   chip kota `#BEDEFF`, alamat lengkap, kontak PIC, dan tombol langsung
///   **"Kunjungi / Check-In"**.
/// - Extended FAB **"+ Tambah Customer"** berwarna Deep Maroon (`#930031`).
class CustomerListView extends GetView<CustomerController> {
  const CustomerListView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          // Area Pencarian di bagian atas
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: AppSearchBar(
              hintText: 'Cari nama toko atau kota...',
              onChanged: controller.updateSearchQuery,
              onCleared: () => controller.updateSearchQuery(''),
            ),
          ),

          // Daftar Customer
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value && controller.customers.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const CircularProgressIndicator(color: AppColors.primary),
                      const SizedBox(height: 16),
                      Text(
                        'Memuat daftar customer...',
                        style: AppTheme.bodyText,
                      ),
                    ],
                  ),
                );
              }

              final items = controller.filteredCustomers;

              if (items.isEmpty) {
                final isSearching = controller.searchQuery.value.trim().isNotEmpty;
                return AppEmptyState(
                  icon: isSearching
                      ? Icons.search_off_rounded
                      : Icons.storefront_outlined,
                  title: isSearching
                      ? 'Customer Tidak Ditemukan'
                      : 'Belum Ada Data Customer',
                  message: isSearching
                      ? 'Tidak ada toko atau kota yang cocok dengan '
                          '"${controller.searchQuery.value.trim()}".'
                      : 'Tekan tombol "+ Tambah Customer" di bawah untuk '
                          'mendaftarkan toko baru.',
                  actionLabel: isSearching ? null : 'Tambah Customer',
                  actionIcon: isSearching ? null : Icons.add_rounded,
                  onAction: isSearching
                      ? null
                      : controller.openCreateCustomerForm,
                );
              }

              return RefreshIndicator(
                color: AppColors.primary,
                onRefresh: controller.fetchCustomers,
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 14),
                  itemBuilder: (context, index) {
                    return _CustomerItemCard(
                      customer: items[index],
                      onVisitTap: () =>
                          controller.startVisitForCustomer(items[index]),
                    );
                  },
                ),
              );
            }),
          ),
        ],
      ),

      // Extended FAB "+ Tambah Customer" (#930031, teks putih, area sentuh lega)
      floatingActionButton: SizedBox(
        height: 54,
        child: FloatingActionButton.extended(
          heroTag: 'fab_add_customer',
          onPressed: controller.openCreateCustomerForm,
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.onPrimary,
          elevation: 3,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          label: Text(
            '+ Tambah Customer',
            style: GoogleFonts.openSans(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.onPrimary,
            ),
          ),
        ),
      ),
    );
  }
}

/// Kartu satuan untuk menampilkan detail ringkas satu customer + tombol aksi.
class _CustomerItemCard extends StatelessWidget {
  const _CustomerItemCard({
    required this.customer,
    required this.onVisitTap,
  });

  final CustomerModel customer;
  final VoidCallback onVisitTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Thumbnail foto toko (mendukung URL & file lokal)
              _CustomerPhotoThumbnail(photoUrl: customer.photoUrl),
              const SizedBox(width: 14),

              // Informasi utama toko
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Nama Customer (18sp Bold)
                    Text(
                      customer.name,
                      style: AppTheme.cardTitle,
                    ),
                    const SizedBox(height: 6),

                    // Chip Kota lembut #BEDEFF + teks gelap #0B3559
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.infoSurface,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.location_city_rounded,
                            size: 16,
                            color: AppColors.onInfoSurface,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            customer.city,
                            style: GoogleFonts.openSans(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.onInfoSurface,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Alamat lengkap
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 2),
                child: Icon(
                  Icons.place_outlined,
                  size: 20,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  customer.address,
                  style: AppTheme.bodyText.copyWith(fontSize: 15.5),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Contact Person dengan ikon orang + label "PIC: ..."
          Row(
            children: [
              const Icon(
                Icons.person_outline_rounded,
                size: 20,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'PIC: ${customer.contactPerson}',
                  style: AppTheme.bodyText.copyWith(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Tombol aksi langsung: Kunjungi / Check-In
          AppButton(
            label: 'Kunjungi / Check-In',
            icon: Icons.location_on_rounded,
            variant: AppButtonVariant.secondary,
            onPressed: onVisitTap,
          ),
        ],
      ),
    );
  }
}

/// Thumbnail foto toko (76x76) yang mendukung file lokal, URL jaringan, atau
/// placeholder ikon toko berlatar lembut `#BEDEFF`.
class _CustomerPhotoThumbnail extends StatelessWidget {
  const _CustomerPhotoThumbnail({this.photoUrl});

  final String? photoUrl;

  @override
  Widget build(BuildContext context) {
    final path = photoUrl?.trim();
    Widget content = _buildPlaceholder();

    if (path != null && path.isNotEmpty) {
      if (path.startsWith('http://') || path.startsWith('https://')) {
        content = Image.network(
          path,
          width: 76,
          height: 76,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _buildPlaceholder(),
        );
      } else {
        final file = File(path);
        if (file.existsSync()) {
          content = Image.file(
            file,
            width: 76,
            height: 76,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => _buildPlaceholder(),
          );
        }
      }
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: SizedBox(
        width: 76,
        height: 76,
        child: content,
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      width: 76,
      height: 76,
      color: AppColors.infoSurface,
      child: const Icon(
        Icons.storefront_rounded,
        size: 36,
        color: AppColors.onInfoSurface,
      ),
    );
  }
}
