import '../../../core/utils/distance_utils.dart';
import '../../visit/model/visit_model.dart';

/// Model bantu untuk satu baris laporan kronologis kunjungan beserta huruf
/// urutan (`A`, `B`, `C`, ...) dan jarak Haversine dari kunjungan sebelumnya.
class VisitReportItemModel {
  const VisitReportItemModel({
    required this.visit,
    required this.sequenceLabel,
    this.previousSequenceLabel,
    this.distanceFromPreviousMeters,
  });

  /// Data kunjungan lengkap.
  final VisitModel visit;

  /// Huruf urutan kunjungan secara kronologis (`"A"`, `"B"`, `"C"`, dst.).
  final String sequenceLabel;

  /// Huruf urutan kunjungan sebelumnya (`null` untuk kunjungan pertama `"A"`).
  final String? previousSequenceLabel;

  /// Jarak garis lurus (meter) dari koordinat Check-In kunjungan sebelumnya
  /// ke kunjungan ini (`null` untuk kunjungan pertama `"A"`).
  final double? distanceFromPreviousMeters;

  /// Teks jarak terformat Bahasa Indonesia (misal `"2,77 km"` atau `"450 m"`).
  String? get formattedDistanceFromPrevious {
    final meters = distanceFromPreviousMeters;
    if (meters == null) return null;
    return DistanceUtils.formatDistance(meters);
  }

  /// Mengubah indeks `0, 1, 2, ...` menjadi label huruf `"A", "B", "C", ..., "AA"`.
  static String indexToSequenceLabel(int index) {
    var n = index;
    final buffer = StringBuffer();
    while (true) {
      buffer.write(String.fromCharCode(65 + (n % 26)));
      n = (n ~/ 26) - 1;
      if (n < 0) break;
    }
    return buffer.toString().split('').reversed.join();
  }
}
