import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../core/services/api_service.dart';
import '../../../core/services/location_service.dart';
import '../../../core/utils/date_utils.dart';
import '../../../global_widgets/app_feedback.dart';
import '../../customer/controller/customer_controller.dart';
import '../../customer/model/customer_model.dart';
import '../model/master_item_model.dart';
import '../model/visit_item_model.dart';
import '../model/visit_model.dart';

/// Controller modul Kunjungan Sales ([VisitView]).
///
/// Mengelola seluruh siklus kunjungan lapangan:
/// 1. Mengecek apakah ada kunjungan aktif (`checkOutAt == null`).
/// 2. Mengambil & memantau lokasi GPS saat ini + mengendalikan `GoogleMapController`.
/// 3. Memulai Check-In dengan customer terpilih, waktu, dan koordinat GPS.
/// 4. Menyimpan catatan produk saingan (free text).
/// 5. Menambah, mengubah, dan menghapus produk PIM & HELMIGS terjual beserta `qty`.
/// 6. Mengakhiri kunjungan (Check-Out) dengan pengambilan ulang koordinat GPS
///    terbaru dan dialog konfirmasi jam & koordinat.
class VisitController extends GetxController {
  VisitController({
    ApiService? apiService,
    LocationService? locationService,
  })  : _apiService = apiService ?? Get.find<ApiService>(),
        _locationService = locationService ?? Get.find<LocationService>();

  final ApiService _apiService;
  final LocationService _locationService;

  /// Koordinat default kota Surabaya saat GPS belum terkunci.
  static const LatLng defaultSurabayaLatLng = LatLng(-7.2575, 112.7521);

  // ---------------------------------------------------------------------------
  // State Kunjungan & Referensi Data
  // ---------------------------------------------------------------------------

  /// Kunjungan yang sedang aktif (`null` jika belum Check-In).
  final Rxn<VisitModel> activeVisit = Rxn<VisitModel>();

  /// Status loading awal saat memuat kunjungan aktif & daftar referensi.
  final RxBool isInitializing = false.obs;

  /// Daftar customer untuk picker Langkah 1 (Kondisi A).
  final RxList<CustomerModel> customers = <CustomerModel>[].obs;

  /// Daftar master item PIM & HELMIGS untuk picker produk (Kondisi B).
  final RxList<MasterItemModel> masterItems = <MasterItemModel>[].obs;

  /// Customer yang sedang dipilih pada halaman Check-In (Kondisi A).
  final Rxn<CustomerModel> selectedCustomer = Rxn<CustomerModel>();

  /// Waktu sekarang yang diperbarui berkala untuk kotak info Check-In.
  final Rx<DateTime> currentTime = DateTime.now().obs;
  Timer? _clockTimer;
  Worker? _customerSelectionWorker;

  // ---------------------------------------------------------------------------
  // State Lokasi GPS & Google Maps
  // ---------------------------------------------------------------------------

  final RxnDouble currentLat = RxnDouble();
  final RxnDouble currentLng = RxnDouble();
  final RxBool isLoadingLocation = false.obs;
  final RxnString locationError = RxnString();
  final Rxn<LocationFailureType> locationFailureType =
      Rxn<LocationFailureType>();

  GoogleMapController? mapController;

  /// Apakah koordinat GPS saat ini sudah tersedia.
  bool get hasLocation => currentLat.value != null && currentLng.value != null;

  /// Koordinat GPS saat ini sebagai `LatLng` (fallback Surabaya untuk kamera).
  LatLng get currentLatLng => hasLocation
      ? LatLng(currentLat.value!, currentLng.value!)
      : defaultSurabayaLatLng;

  // ---------------------------------------------------------------------------
  // State Form & Aksi Kunjungan Aktif
  // ---------------------------------------------------------------------------

  final TextEditingController competitorController = TextEditingController();
  final RxBool isCheckingIn = false.obs;
  final RxBool isSavingCompetitor = false.obs;
  final RxBool isSavingItem = false.obs;
  final RxBool isCheckingOut = false.obs;

  @override
  void onInit() {
    super.onInit();
    _startClock();
    _bindExternalCustomerSelection();
    initializeVisitData();
  }

  void _startClock() {
    _clockTimer = Timer.periodic(const Duration(seconds: 15), (_) {
      currentTime.value = DateTime.now();
    });
  }

  /// Menghubungkan pilihan customer dari tombol "Kunjungi / Check-In" di
  /// `CustomerListView` maupun dari `Get.arguments`.
  void _bindExternalCustomerSelection() {
    final arg = Get.arguments;
    if (arg is CustomerModel) {
      selectedCustomer.value = arg;
    }

    if (Get.isRegistered<CustomerController>()) {
      final customerCtrl = Get.find<CustomerController>();
      if (customerCtrl.selectedCustomerForVisit.value != null) {
        selectedCustomer.value = customerCtrl.selectedCustomerForVisit.value;
      }

      _customerSelectionWorker = ever<CustomerModel?>(
        customerCtrl.selectedCustomerForVisit,
        (customer) {
          if (customer != null && activeVisit.value == null) {
            selectedCustomer.value = customer;
          }
        },
      );
    }
  }

  /// Memuat status kunjungan aktif, daftar customer, master item, dan GPS awal.
  Future<void> initializeVisitData() async {
    isInitializing.value = true;
    try {
      final results = await Future.wait<dynamic>([
        _apiService.getActiveVisit(),
        _apiService.getCustomers(),
        _apiService.getMasterItems(),
      ]);

      final active = results[0] as VisitModel?;
      final loadedCustomers = results[1] as List<CustomerModel>;
      final loadedMasterItems = results[2] as List<MasterItemModel>;

      activeVisit.value = active;
      customers.assignAll(loadedCustomers);
      masterItems.assignAll(loadedMasterItems);

      if (active != null) {
        competitorController.text = active.competitorProducts;
      }
    } catch (error) {
      final message = error.toString().replaceFirst('Exception: ', '');
      AppFeedback.showError(
        title: 'Gagal Memuat Data Kunjungan',
        message: message,
      );
    } finally {
      isInitializing.value = false;
    }

    // Ambil lokasi GPS secara paralel tanpa memblokir tampilan awal
    await fetchCurrentLocation(silent: true);
  }

  /// Menyegarkan daftar customer (misal setelah user menambah customer baru).
  Future<void> refreshCustomers() async {
    try {
      final loaded = await _apiService.getCustomers();
      customers.assignAll(loaded);
    } catch (_) {
      // Abaikan jika gagal menyegarkan secara diam-diam
    }
  }

  // ---------------------------------------------------------------------------
  // Pengelolaan Lokasi GPS & Google Maps
  // ---------------------------------------------------------------------------

  /// Dipanggil saat widget `GoogleMap` selesai dibuat.
  void onMapCreated(GoogleMapController controller) {
    mapController = controller;
    if (hasLocation) {
      _moveCameraToCurrentLocation();
    }
  }

  /// Mengambil koordinat GPS terbaru dari [LocationService].
  Future<bool> fetchCurrentLocation({bool silent = false}) async {
    isLoadingLocation.value = true;
    locationError.value = null;
    locationFailureType.value = null;

    try {
      final position = await _locationService.getCurrentPosition();
      currentLat.value = position.latitude;
      currentLng.value = position.longitude;
      currentTime.value = DateTime.now();

      await _moveCameraToCurrentLocation();
      return true;
    } on LocationServiceException catch (e) {
      locationError.value = e.message;
      locationFailureType.value = e.type;
      if (!silent) {
        AppFeedback.showWarning(
          title: 'Lokasi GPS Belum Tersedia',
          message: e.message,
        );
      }
      return false;
    } catch (_) {
      const msg = 'Gagal mengambil lokasi GPS. Silakan coba lagi.';
      locationError.value = msg;
      locationFailureType.value = LocationFailureType.unknown;
      if (!silent) {
        AppFeedback.showError(title: 'Gagal Lokasi', message: msg);
      }
      return false;
    } finally {
      isLoadingLocation.value = false;
    }
  }

  /// Menangani tombol "Buka Pengaturan / Coba Lagi" pada banner peringatan GPS.
  Future<void> handleLocationRecovery() async {
    final type = locationFailureType.value;
    if (type == LocationFailureType.serviceDisabled) {
      await _locationService.openLocationSettings();
    } else if (type == LocationFailureType.permissionDeniedForever) {
      await _locationService.openAppSettings();
    }
    await fetchCurrentLocation();
  }

  Future<void> _moveCameraToCurrentLocation() async {
    final ctrl = mapController;
    if (ctrl == null || !hasLocation) return;
    try {
      await ctrl.animateCamera(
        CameraUpdate.newLatLngZoom(currentLatLng, 16.5),
      );
    } catch (_) {
      // Abaikan jika mapController sudah tidak terpasang
    }
  }

  /// Memilih customer untuk Check-In.
  void selectCustomer(CustomerModel customer) {
    selectedCustomer.value = customer;
  }

  // ---------------------------------------------------------------------------
  // Aksi Kunjungan (Check-In, Produk Saingan, Item Terjual, Check-Out)
  // ---------------------------------------------------------------------------

  /// Memulai kunjungan (Check-In) untuk [customer] menggunakan koordinat GPS.
  Future<void> startCheckIn(CustomerModel customer) async {
    // Pastikan koordinat GPS terbaru tersedia sebelum Check-In
    if (!hasLocation) {
      final ok = await fetchCurrentLocation();
      if (!ok || !hasLocation) return;
    }

    isCheckingIn.value = true;
    try {
      final visit = await _apiService.checkIn(
        customer: customer,
        lat: currentLat.value!,
        lng: currentLng.value!,
      );

      activeVisit.value = visit;
      competitorController.text = visit.competitorProducts;

      AppFeedback.showSuccess(
        title: 'Check-In Berhasil',
        message: 'Kunjungan di ${visit.customerName} telah dimulai.',
      );
    } catch (error) {
      final message = error.toString().replaceFirst('Exception: ', '');
      AppFeedback.showError(
        title: 'Gagal Check-In',
        message: message,
      );
    } finally {
      isCheckingIn.value = false;
    }
  }

  /// Menyimpan catatan produk saingan (free text) untuk kunjungan aktif.
  Future<void> saveCompetitorProducts(String text) async {
    final visit = activeVisit.value;
    if (visit == null) return;

    FocusManager.instance.primaryFocus?.unfocus();
    isSavingCompetitor.value = true;
    try {
      final updated = await _apiService.updateCompetitorProducts(
        visitId: visit.id,
        competitorProducts: text,
      );
      activeVisit.value = updated;
      competitorController.text = updated.competitorProducts;

      AppFeedback.showSuccess(
        title: 'Catatan Tersimpan',
        message: 'Catatan produk saingan berhasil disimpan.',
      );
    } catch (error) {
      final message = error.toString().replaceFirst('Exception: ', '');
      AppFeedback.showError(
        title: 'Gagal Menyimpan Catatan',
        message: message,
      );
    } finally {
      isSavingCompetitor.value = false;
    }
  }

  /// Menambah atau memperbarui produk PIM / HELMIGS terjual dengan `qty > 0`.
  Future<bool> addOrUpdateItem(MasterItemModel masterItem, int qty) async {
    final visit = activeVisit.value;
    if (visit == null) return false;

    if (qty <= 0) {
      AppFeedback.showWarning(
        title: 'Jumlah Tidak Valid',
        message: 'Jumlah produk (Qty) harus lebih dari 0.',
      );
      return false;
    }

    isSavingItem.value = true;
    try {
      final updated = await _apiService.upsertVisitItem(
        visitId: visit.id,
        item: masterItem,
        qty: qty,
      );
      activeVisit.value = updated;

      AppFeedback.showSuccess(
        title: 'Produk Tersimpan',
        message: '${masterItem.name} ($qty ${masterItem.unit}) berhasil dicatat.',
      );
      return true;
    } catch (error) {
      final message = error.toString().replaceFirst('Exception: ', '');
      print("asd asd $message");
      AppFeedback.showError(
        title: 'Gagal Menyimpan Produk',
        message: message,
      );
      return false;
    } finally {
      isSavingItem.value = false;
    }
  }

  /// Menghapus produk terjual dari kunjungan aktif berdasarkan [itemCode].
  Future<void> removeItem(String itemCode) async {
    final visit = activeVisit.value;
    if (visit == null) return;

    VisitItemModel? target;
    for (final item in visit.items) {
      if (item.itemCode == itemCode) {
        target = item;
        break;
      }
    }
    if (target == null) return;

    isSavingItem.value = true;
    try {
      final updated = await _apiService.deleteVisitItem(
        visitId: visit.id,
        visitItemId: target.id,
      );
      activeVisit.value = updated;

      AppFeedback.showInfo(
        title: 'Produk Dihapus',
        message: '${target.itemName} dihapus dari daftar kunjungan.',
      );
    } catch (error) {
      final message = error.toString().replaceFirst('Exception: ', '');
      AppFeedback.showError(
        title: 'Gagal Menghapus Produk',
        message: message,
      );
    } finally {
      isSavingItem.value = false;
    }
  }

  /// Mengambil ulang koordinat GPS terbaru, menampilkan dialog konfirmasi
  /// jam & koordinat Check-Out, lalu menyelesaikan kunjungan ke [ApiService].
  Future<void> finishCheckOut() async {
    final visit = activeVisit.value;
    if (visit == null) return;

    isCheckingOut.value = true;
    try {
      // 1. Ambil ulang koordinat GPS terbaru
      final locationOk = await fetchCurrentLocation();
      if (!locationOk || !hasLocation) {
        return;
      }

      final lat = currentLat.value!;
      final lng = currentLng.value!;
      final checkOutTime = DateTime.now();

      // 2. Tampilkan dialog konfirmasi berisi jam & koordinat Check-Out
      final confirmed = await AppFeedback.showConfirmDialog(
        title: 'Konfirmasi Check-Out',
        message: 'Selesaikan kunjungan di ${visit.customerName}?\n\n'
            'Waktu Check-Out:\n${AppDateUtils.formatDateTime(checkOutTime)}\n\n'
            'Koordinat GPS:\n'
            'Lat: ${lat.toStringAsFixed(6)}\n'
            'Lng: ${lng.toStringAsFixed(6)}',
        confirmLabel: 'Ya, Check-Out Sekarang',
        cancelLabel: 'Batal',
        icon: Icons.logout_rounded,
      );

      if (!confirmed) return;

      // 3. Simpan Check-Out ke ApiService
      await _apiService.checkOut(
        visitId: visit.id,
        lat: lat,
        lng: lng,
      );

      activeVisit.value = null;
      selectedCustomer.value = null;
      competitorController.clear();

      if (Get.isRegistered<CustomerController>()) {
        Get.find<CustomerController>().selectedCustomerForVisit.value = null;
      }

      AppFeedback.showSuccess(
        title: 'Check-Out Berhasil',
        message: 'Kunjungan di ${visit.customerName} telah selesai dicatat.',
      );
    } catch (error) {
      final message = error.toString().replaceFirst('Exception: ', '');
      AppFeedback.showError(
        title: 'Gagal Check-Out',
        message: message,
      );
    } finally {
      isCheckingOut.value = false;
    }
  }

  /// Mencari [MasterItemModel] berdasarkan kode barang (untuk mode edit qty).
  MasterItemModel? findMasterItemByCode(String itemCode) {
    for (final item in masterItems) {
      if (item.code == itemCode) return item;
    }
    return null;
  }

  @override
  void onClose() {
    _clockTimer?.cancel();
    _customerSelectionWorker?.dispose();
    competitorController.dispose();
    mapController?.dispose();
    super.onClose();
  }
}
