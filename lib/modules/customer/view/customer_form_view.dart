import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/validators.dart';
import '../../../global_widgets/app_button.dart';
import '../../../global_widgets/app_card.dart';
import '../../../global_widgets/app_text_field.dart';
import '../controller/customer_controller.dart';

/// Halaman Formulir Tambah Customer Baru.
///
/// Dirancang lega dan jelas untuk pengguna Senior / Boomers:
/// - Semua label input berada di atas kotak input (`AppTextField`).
/// - Area unggah foto besar dengan preview jelas, tombol "Ganti Foto",
///   serta dua tombol berdampingan **"Ambil Kamera"** dan **"Pilih Galeri"**.
/// - Tombol penuh **"Simpan Customer"** (`#930031`) dengan loading state.
class CustomerFormView extends GetView<CustomerController> {
  const CustomerFormView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Tambah Customer'),
        leadingWidth: 96,
        leading: TextButton.icon(
          onPressed: () => Get.back(),
          icon: const Icon(
            Icons.arrow_back_rounded,
            size: 22,
            color: AppColors.textPrimary,
          ),
          label: Text(
            'Kembali',
            style: GoogleFonts.openSans(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
          child: Form(
            key: controller.formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 1. Nama Customer (wajib)
                AppTextField(
                  label: 'Nama Customer / Toko',
                  controller: controller.nameController,
                  hintText: 'Contoh: Apotek Sehat Sentosa',
                  prefixIcon: Icons.storefront_outlined,
                  isRequired: true,
                  textInputAction: TextInputAction.next,
                  validator: (value) => AppValidators.required(
                    value,
                    fieldName: 'Nama Customer',
                  ),
                ),
                const SizedBox(height: 20),

                // 2. Alamat Lengkap (wajib, multiline)
                AppTextField(
                  label: 'Alamat Lengkap',
                  controller: controller.addressController,
                  hintText: 'Contoh: Jl. Raya Darmo No. 112, Wonokromo',
                  prefixIcon: Icons.place_outlined,
                  isRequired: true,
                  minLines: 3,
                  maxLines: 4,
                  validator: (value) => AppValidators.required(
                    value,
                    fieldName: 'Alamat Lengkap',
                  ),
                ),
                const SizedBox(height: 20),

                // 3. Kota (wajib)
                AppTextField(
                  label: 'Kota',
                  controller: controller.cityController,
                  hintText: 'Contoh: Surabaya',
                  prefixIcon: Icons.location_city_outlined,
                  isRequired: true,
                  textInputAction: TextInputAction.next,
                  validator: (value) => AppValidators.required(
                    value,
                    fieldName: 'Kota',
                  ),
                ),
                const SizedBox(height: 20),

                // 4. Contact Person (wajib)
                AppTextField(
                  label: 'Contact Person (PIC)',
                  controller: controller.contactPersonController,
                  hintText: 'Contoh: Bpk. Hendra Wijaya',
                  prefixIcon: Icons.person_outline_rounded,
                  isRequired: true,
                  textInputAction: TextInputAction.done,
                  validator: (value) => AppValidators.required(
                    value,
                    fieldName: 'Contact Person',
                  ),
                ),
                const SizedBox(height: 24),

                // 5. Area Upload Foto Customer
                _buildPhotoUploadSection(),
                const SizedBox(height: 28),

                // 6. Tombol Simpan Customer (#930031)
                Obx(
                  () => AppButton(
                    label: 'Simpan Customer',
                    icon: Icons.save_rounded,
                    isLoading: controller.isSubmitting.value,
                    loadingLabel: 'Menyimpan customer...',
                    onPressed: controller.saveCustomer,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Bagian unggah & preview foto toko yang besar, jelas, dan mudah disentuh.
  Widget _buildPhotoUploadSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Foto Customer / Tampak Depan Toko',
          style: AppTheme.inputLabel,
        ),
        const SizedBox(height: 8),
        Obx(() {
          final photoPath = controller.selectedPhotoPath.value;
          final hasPhoto = photoPath != null && photoPath.isNotEmpty;

          return AppCard(
            backgroundColor: AppColors.surfaceSubtle,
            showShadow: false,
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (hasPhoto) ...[
                  // Preview foto besar
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.file(
                      File(photoPath),
                      height: 210,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _buildPhotoPlaceholder(
                        'Foto tidak dapat ditampilkan. Silakan pilih ulang.',
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Tombol Ganti Foto & Hapus Foto
                  Row(
                    children: [
                      Expanded(
                        child: AppButton(
                          label: 'Ganti Foto',
                          icon: Icons.cameraswitch_outlined,
                          variant: AppButtonVariant.secondary,
                          onPressed: controller.pickPhotoFromCamera,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: AppButton(
                          label: 'Hapus Foto',
                          icon: Icons.delete_outline_rounded,
                          variant: AppButtonVariant.warning,
                          onPressed: controller.clearSelectedPhoto,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                ] else ...[
                  _buildPhotoPlaceholder(
                    'Belum ada foto toko dipilih.\nAmbil foto baru atau pilih dari galeri.',
                  ),
                  const SizedBox(height: 16),
                ],

                // Dua tombol berdampingan: Ambil Kamera & Pilih Galeri
                Row(
                  children: [
                    Expanded(
                      child: AppButton(
                        label: 'Ambil Kamera',
                        icon: Icons.camera_alt_outlined,
                        variant: AppButtonVariant.secondary,
                        onPressed: controller.pickPhotoFromCamera,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: AppButton(
                        label: 'Pilih Galeri',
                        icon: Icons.photo_library_outlined,
                        variant: AppButtonVariant.secondary,
                        onPressed: controller.pickPhotoFromGallery,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buildPhotoPlaceholder(String message) {
    return Container(
      height: 160,
      decoration: BoxDecoration(
        color: AppColors.infoSurface.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: AppColors.onInfoSurface.withValues(alpha: 0.25),
          width: 1.2,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.add_a_photo_outlined,
            size: 44,
            color: AppColors.onInfoSurface,
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              message,
              textAlign: TextAlign.center,
              style: AppTheme.bodyText.copyWith(
                fontSize: 15,
                color: AppColors.onInfoSurface,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
