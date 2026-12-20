import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/date_utils.dart';
import '../controller/report_controller.dart';
import '../model/visit_report_item_model.dart';

/// Halaman Peta Rute Kunjungan layar penuh menggunakan Google Maps.
///
/// Menampilkan:
/// - Marker untuk setiap titik Check-In dengan infoWindow berisi
///   `"Kunjungan A - Nama Toko"` & jam Check-In.
/// - Garis `Polyline` berwarna Deep Maroon (`#930031`) dari A -> B -> C dst.
/// - Auto-zoom `LatLngBounds` agar seluruh titik kunjungan terlihat rapi.
/// - Footer putih bersih menampilkan Total Kunjungan & Total Jarak Tempuh.
class ReportMapView extends StatefulWidget {
  const ReportMapView({super.key});

  @override
  State<ReportMapView> createState() => _ReportMapViewState();
}

class _ReportMapViewState extends State<ReportMapView> {
  final ReportController _controller = Get.find<ReportController>();
  GoogleMapController? _mapController;

  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
  }

  /// Menghitung batas koordinat (`LatLngBounds`) agar seluruh marker masuk layar.
  Future<void> _fitAllMarkers(List<VisitReportItemModel> items) async {
    final mapCtrl = _mapController;
    if (mapCtrl == null || items.isEmpty) return;

    if (items.length == 1) {
      final only = items.first.visit;
      await mapCtrl.animateCamera(
        CameraUpdate.newLatLngZoom(
          LatLng(only.checkInLat, only.checkInLng),
          16.0,
        ),
      );
      return;
    }

    var minLat = items.first.visit.checkInLat;
    var maxLat = items.first.visit.checkInLat;
    var minLng = items.first.visit.checkInLng;
    var maxLng = items.first.visit.checkInLng;

    for (final item in items) {
      minLat = math.min(minLat, item.visit.checkInLat);
      maxLat = math.max(maxLat, item.visit.checkInLat);
      minLng = math.min(minLng, item.visit.checkInLng);
      maxLng = math.max(maxLng, item.visit.checkInLng);
    }

    // Beri sedikit margin jika semua titik sangat berdekatan
    if ((maxLat - minLat).abs() < 0.001) {
      minLat -= 0.002;
      maxLat += 0.002;
    }
    if ((maxLng - minLng).abs() < 0.001) {
      minLng -= 0.002;
      maxLng += 0.002;
    }

    final bounds = LatLngBounds(
      southwest: LatLng(minLat, minLng),
      northeast: LatLng(maxLat, maxLng),
    );

    await Future<void>.delayed(const Duration(milliseconds: 250));
    if (!mounted) return;
    await mapCtrl.animateCamera(CameraUpdate.newLatLngBounds(bounds, 64));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Peta Rute Kunjungan'),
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
      body: Obx(() {
        final items = _controller.reportItems;
        final points = items
            .map((e) => LatLng(e.visit.checkInLat, e.visit.checkInLng))
            .toList();

        final initialTarget = points.isNotEmpty
            ? points.first
            : const LatLng(-7.2575, 112.7521);

        final markers = <Marker>{
          for (var i = 0; i < items.length; i++)
            Marker(
              markerId: MarkerId('visit_${items[i].visit.id}'),
              position: LatLng(
                items[i].visit.checkInLat,
                items[i].visit.checkInLng,
              ),
              icon: BitmapDescriptor.defaultMarkerWithHue(
                i == 0
                    ? BitmapDescriptor.hueRose
                    : BitmapDescriptor.hueOrange,
              ),
              infoWindow: InfoWindow(
                title:
                    'Kunjungan ${items[i].sequenceLabel} - ${items[i].visit.customerName}',
                snippet:
                    'Check-In: ${AppDateUtils.formatTime(items[i].visit.checkInAt)}',
              ),
            ),
        };

        final polylines = <Polyline>{
          if (points.length >= 2)
            Polyline(
              polylineId: const PolylineId('sales_visit_route'),
              color: AppColors.primary,
              width: 5,
              points: points,
            ),
        };

        return Column(
          children: [
            // Peta Google Maps layar penuh
            Expanded(
              child: GoogleMap(
                initialCameraPosition: CameraPosition(
                  target: initialTarget,
                  zoom: 13.5,
                ),
                markers: markers,
                polylines: polylines,
                zoomControlsEnabled: true,
                onMapCreated: (ctrl) {
                  _mapController = ctrl;
                  _fitAllMarkers(items);
                },
              ),
            ),

            // Footer putih menampilkan Total Kunjungan & Total Jarak Tempuh
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
              decoration: const BoxDecoration(
                color: AppColors.background,
                border: Border(
                  top: BorderSide(color: AppColors.border, width: 1.5),
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.shadow,
                    blurRadius: 8,
                    offset: Offset(0, -2),
                  ),
                ],
              ),
              child: SafeArea(
                top: false,
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Total Kunjungan',
                            style: AppTheme.bodySecondary.copyWith(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${_controller.totalVisits} Toko',
                            style: AppTheme.metricNumber.copyWith(
                              fontSize: 22,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      width: 1,
                      height: 44,
                      color: AppColors.border,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Total Jarak Tempuh',
                            style: AppTheme.bodySecondary.copyWith(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _controller.formattedTotalDistance,
                            style: AppTheme.metricNumber.copyWith(
                              fontSize: 22,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      }),
    );
  }
}
