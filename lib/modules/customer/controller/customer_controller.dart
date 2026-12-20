import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/services/api_service.dart';
import '../../../core/services/media_service.dart';
import '../../../global_widgets/app_feedback.dart';
import '../../home/controller/home_controller.dart';
import '../model/customer_model.dart';

/// Controller modul Customer (daftar toko, pencarian real-time, dan tambah baru).
///
/// Menggunakan [ApiService] untuk data pelanggan dan [MediaService] untuk
/// pengambilan foto toko dari Kamera atau Galeri.
class CustomerController extends GetxController {
  CustomerController({
    ApiService? apiService,
    MediaService? mediaService,
  })  : _apiService = apiService ?? Get.find<ApiService>(),
        _mediaService = mediaService ?? Get.find<MediaService>();

  final ApiService _apiService;
  final MediaService _mediaService;

  // ---------------------------------------------------------------------------
  // State Daftar & Pencarian Customer
  // ---------------------------------------------------------------------------

  /// Seluruh daftar customer yang dimuat dari [ApiService].
  final RxList<CustomerModel> customers = <CustomerModel>[].obs;

  /// Kata kunci pencarian real-time (mencocokkan Nama Customer atau Kota).
  final RxString searchQuery = ''.obs;

  /// Status loading saat mengambil daftar customer.
  final RxBool isLoading = false.obs;

  /// Customer yang dipilih untuk langsung melakukan Check-In / Kunjungan.
  final Rxn<CustomerModel> selectedCustomerForVisit = Rxn<CustomerModel>();

  /// Daftar customer hasil filter real-time berdasarkan Nama Customer atau Kota.
  List<CustomerModel> get filteredCustomers {
    final keyword = searchQuery.value.trim().toLowerCase();
    if (keyword.isEmpty) {
      return customers;
    }

    return customers.where((customer) {
      final matchesName = customer.name.toLowerCase().contains(keyword);
      final matchesCity = customer.city.toLowerCase().contains(keyword);
      return matchesName || matchesCity;
    }).toList();
  }

  // ---------------------------------------------------------------------------
  // State Form Tambah Customer Baru
  // ---------------------------------------------------------------------------

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController addressController = TextEditingController();
  final TextEditingController cityController = TextEditingController();
  final TextEditingController contactPersonController = TextEditingController();

  /// Path file lokal foto toko yang dipilih dari Kamera atau Galeri.
  final RxnString selectedPhotoPath = RxnString();

  /// Status loading saat menyimpan customer baru.
  final RxBool isSubmitting = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchCustomers();
  }

  /// Mengambil daftar customer terbaru dari [ApiService].
  Future<void> fetchCustomers() async {
    isLoading.value = true;
    try {
      final result = await _apiService.getCustomers();
      customers.assignAll(result);
    } catch (error) {
      final message = error.toString().replaceFirst('Exception: ', '');
      AppFeedback.showError(
        title: 'Gagal Memuat Customer',
        message: message,
      );
    } finally {
      isLoading.value = false;
    }
  }

  /// Memperbarui kata kunci pencarian secara real-time.
  void updateSearchQuery(String query) {
    searchQuery.value = query;
  }

  /// Menyiapkan form kosong lalu membuka halaman tambah customer.
  void openCreateCustomerForm() {
    resetForm();
    Get.toNamed(AppRoutes.customerForm);
  }

  /// Mengosongkan seluruh input form dan preview foto.
  void resetForm() {
    nameController.clear();
    addressController.clear();
    cityController.clear();
    contactPersonController.clear();
    selectedPhotoPath.value = null;
  }

  /// Mengambil foto toko langsung dari Kamera perangkat.
  Future<void> pickPhotoFromCamera() async {
    try {
      final file = await _mediaService.pickFromCamera();
      if (file != null) {
        selectedPhotoPath.value = file.path;
      }
    } catch (_) {
      AppFeedback.showError(
        title: 'Kamera Tidak Dapat Dibuka',
        message: 'Pastikan izin kamera sudah diaktifkan lalu coba lagi.',
      );
    }
  }

  /// Memilih foto toko dari Galeri perangkat.
  Future<void> pickPhotoFromGallery() async {
    try {
      final file = await _mediaService.pickFromGallery();
      if (file != null) {
        selectedPhotoPath.value = file.path;
      }
    } catch (_) {
      AppFeedback.showError(
        title: 'Galeri Tidak Dapat Dibuka',
        message: 'Gagal memilih foto dari galeri. Silakan coba lagi.',
      );
    }
  }

  /// Menghapus foto yang sudah dipilih pada form.
  void clearSelectedPhoto() {
    selectedPhotoPath.value = null;
  }

  /// Memvalidasi form, menyimpan customer baru ke [ApiService], memperbarui
  /// daftar, lalu kembali ke halaman daftar dengan notifikasi sukses.
  Future<void> saveCustomer() async {
    final isValid = formKey.currentState?.validate() ?? false;
    if (!isValid) return;

    FocusManager.instance.primaryFocus?.unfocus();

    isSubmitting.value = true;
    try {
      final created = await _apiService.createCustomer(
        name: nameController.text,
        address: addressController.text,
        city: cityController.text,
        contactPerson: contactPersonController.text,
        photoUrl: selectedPhotoPath.value,
      );

      customers.insert(0, created);
      resetForm();

      Get.back();
      AppFeedback.showSuccess(
        title: 'Customer Tersimpan',
        message: '${created.name} (${created.city}) berhasil ditambahkan.',
      );
    } catch (error) {
      final message = error.toString().replaceFirst('Exception: ', '');
      AppFeedback.showError(
        title: 'Gagal Menyimpan Customer',
        message: message,
      );
    } finally {
      isSubmitting.value = false;
    }
  }

  /// Memilih customer untuk langsung dikunjungi (Check-In) dan mengarahkan
  /// pengguna ke tab/halaman Kunjungan sambil membawa data customer terpilih.
  void startVisitForCustomer(CustomerModel customer) {
    selectedCustomerForVisit.value = customer;

    if (Get.isRegistered<HomeController>()) {
      // Pindah ke tab Kunjungan (indeks 2 pada HomeView)
      Get.find<HomeController>().changeTab(2);
      AppFeedback.showInfo(
        title: 'Customer Dipilih',
        message: 'Siap melakukan Check-In di ${customer.name} (${customer.city}).',
      );
    } else {
      Get.toNamed(AppRoutes.visit, arguments: customer);
    }
  }

  @override
  void onClose() {
    nameController.dispose();
    addressController.dispose();
    cityController.dispose();
    contactPersonController.dispose();
    super.onClose();
  }
}
