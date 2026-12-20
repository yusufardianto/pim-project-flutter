import 'dart:io';
import 'dart:typed_data';

import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';

import '../../modules/report/model/visit_report_item_model.dart';
import '../utils/date_utils.dart';

/// Layanan pembuat, penyimpan, dan pengirim dokumen **PDF Laporan Kunjungan Sales**
/// dalam format tabel (A4 Landscape) agar kolom terbaca jelas dan lega.
///
/// Mendukung dua aksi utama:
/// 1. [savePdfToDevice]: menyimpan file `.pdf` langsung ke folder penyimpanan
///    perangkat (Download / Documents).
/// 2. [sharePdf]: membuka Share Sheet bawaan Android/iOS (`share_plus`) untuk
///    mengirim file `.pdf` langsung ke **WhatsApp, Telegram, Email, Drive**, dll.
class PdfReportService {
  /// Palet warna PDF selaras dengan tema resmi aplikasi Sales Tracker.
  static const PdfColor _primaryMaroon = PdfColor.fromInt(0xFF930031);
  static const PdfColor _infoSurface = PdfColor.fromInt(0xFFBEDEFF);
  static const PdfColor _onInfoSurface = PdfColor.fromInt(0xFF0B3559);
  static const PdfColor _zebraRow = PdfColor.fromInt(0xFFF8FAFC);
  static const PdfColor _borderColor = PdfColor.fromInt(0xFFCBD5E1);
  static const PdfColor _textPrimary = PdfColor.fromInt(0xFF1A1A1A);
  static const PdfColor _textSecondary = PdfColor.fromInt(0xFF4A5568);

  /// Membuat nama file PDF standar yang rapi (contoh: `Laporan_Kunjungan_20261220_2030.pdf`).
  String buildFileName({DateTime? now}) {
    final timestamp = DateFormat('yyyyMMdd_HHmm').format(now ?? DateTime.now());
    return 'Laporan_Kunjungan_$timestamp.pdf';
  }

  /// Menghasilkan byte dokumen PDF (A4 Landscape) berisi ringkasan dan tabel
  /// kronologis kunjungan beserta jarak antar kunjungan.
  Future<Uint8List> generateVisitsReportPdf({
    required List<VisitReportItemModel> items,
    required String periodLabel,
    required String totalDistanceLabel,
    required String salesName,
  }) async {
    final doc = pw.Document(
      title: 'Laporan Kunjungan Sales',
      author: salesName,
    );

    final totalUnits = items.fold<int>(0, (sum, e) => sum + e.visit.totalQty);
    final printedAt = _sanitizeAscii(AppDateUtils.formatDateTime(DateTime.now()));
    final safePeriod = _sanitizeAscii(periodLabel);
    final safeSalesName = _sanitizeAscii(salesName);

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4.landscape,
        margin: const pw.EdgeInsets.all(24),
        header: (context) => _buildHeader(
          salesName: safeSalesName,
          periodLabel: safePeriod,
          printedAt: printedAt,
        ),
        footer: (context) => _buildFooter(context),
        build: (context) => [
          _buildSummaryRow(
            totalVisits: items.length,
            totalDistanceLabel: totalDistanceLabel,
            totalUnits: totalUnits,
          ),
          pw.SizedBox(height: 14),
          _buildVisitsTable(items),
        ],
      ),
    );

    return doc.save();
  }

  /// Menyimpan file `.pdf` langsung ke folder Download Android (jika dapat
  /// ditulis) atau fallback ke folder penyimpanan aplikasi.
  Future<File> savePdfToDevice({
    required Uint8List pdfBytes,
    required String fileName,
  }) async {
    Directory targetDir;

    if (Platform.isAndroid) {
      final publicDownloads = Directory('/storage/emulated/0/Download');
      if (await publicDownloads.exists()) {
        try {
          final testFile = File('${publicDownloads.path}/$fileName');
          await testFile.writeAsBytes(pdfBytes, flush: true);
          return testFile;
        } catch (_) {
          // Fallback ke external app directory jika Scoped Storage membatasi
        }
      }
      targetDir = await getExternalStorageDirectory() ??
          await getApplicationDocumentsDirectory();
    } else {
      targetDir = await getApplicationDocumentsDirectory();
    }

    final file = File('${targetDir.path}/$fileName');
    await file.writeAsBytes(pdfBytes, flush: true);
    return file;
  }

  /// Membuka Share Sheet bawaan perangkat untuk membagikan file PDF ke
  /// WhatsApp, Telegram, Email, atau media sosial lainnya.
  Future<void> sharePdf({
    required Uint8List pdfBytes,
    required String fileName,
    String? shareText,
  }) async {
    final tempDir = await getTemporaryDirectory();
    final tempFile = File('${tempDir.path}/$fileName');
    await tempFile.writeAsBytes(pdfBytes, flush: true);

    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(tempFile.path, mimeType: 'application/pdf')],
        subject: fileName,
        text: shareText ?? 'Laporan Kunjungan Sales ($fileName)',
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Komponen Internal PDF
  // ---------------------------------------------------------------------------

  pw.Widget _buildHeader({
    required String salesName,
    required String periodLabel,
    required String printedAt,
  }) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 12),
      padding: const pw.EdgeInsets.only(bottom: 10),
      decoration: const pw.BoxDecoration(
        border: pw.Border(
          bottom: pw.BorderSide(color: _primaryMaroon, width: 2),
        ),
      ),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.end,
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                'LAPORAN KUNJUNGAN SALES',
                style: pw.TextStyle(
                  fontSize: 16,
                  fontWeight: pw.FontWeight.bold,
                  color: _primaryMaroon,
                ),
              ),
              pw.SizedBox(height: 3),
              pw.Text(
                'Sales: $salesName   |   Periode: $periodLabel',
                style: const pw.TextStyle(
                  fontSize: 10,
                  color: _textPrimary,
                ),
              ),
            ],
          ),
          pw.Text(
            'Dicetak: $printedAt',
            style: const pw.TextStyle(
              fontSize: 9,
              color: _textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  pw.Widget _buildSummaryRow({
    required int totalVisits,
    required String totalDistanceLabel,
    required int totalUnits,
  }) {
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: pw.BoxDecoration(
        color: _infoSurface,
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(6)),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
        children: [
          _buildSummaryItem('Total Kunjungan', '$totalVisits Toko'),
          _buildSummaryItem('Total Jarak Tempuh', totalDistanceLabel),
          _buildSummaryItem('Total Produk Terjual', '$totalUnits Unit'),
        ],
      ),
    );
  }

  pw.Widget _buildSummaryItem(String label, String value) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          label,
          style: const pw.TextStyle(fontSize: 9, color: _onInfoSurface),
        ),
        pw.SizedBox(height: 2),
        pw.Text(
          value,
          style: pw.TextStyle(
            fontSize: 13,
            fontWeight: pw.FontWeight.bold,
            color: _onInfoSurface,
          ),
        ),
      ],
    );
  }

  pw.Widget _buildVisitsTable(List<VisitReportItemModel> items) {
    const headers = [
      'Urut',
      'Customer & Alamat',
      'Check-In',
      'Check-Out',
      'Koordinat Check-In',
      'Jarak Antar Titik',
      'Produk Terjual',
      'Produk Saingan',
    ];

    final rows = items.map((item) {
      final visit = item.visit;
      final checkInStr = DateFormat('dd/MM/yy HH:mm').format(visit.checkInAt);
      final checkOutStr = visit.checkOutAt != null
          ? DateFormat('dd/MM/yy HH:mm').format(visit.checkOutAt!)
          : 'Aktif';
      final coordStr =
          '${visit.checkInLat.toStringAsFixed(5)},\n${visit.checkInLng.toStringAsFixed(5)}';
      final distanceStr = (item.previousSequenceLabel != null &&
              item.formattedDistanceFromPrevious != null)
          ? '${item.previousSequenceLabel} -> ${item.sequenceLabel}:\n${item.formattedDistanceFromPrevious}'
          : 'Titik Awal';
      final productsStr = visit.items.isEmpty
          ? '-'
          : visit.items
              .map((vi) => '- ${vi.itemName} (${vi.qty} ${vi.unit})')
              .join('\n');
      final competitorStr = visit.competitorProducts.trim().isEmpty
          ? '-'
          : visit.competitorProducts.trim();

      final addressPart = visit.customerAddress.trim();
      final customerCell = addressPart.isNotEmpty
          ? '${visit.customerName}\n$addressPart, ${visit.customerCity}'
          : '${visit.customerName}\n(${visit.customerCity})';

      return [
        item.sequenceLabel,
        _sanitizeAscii(customerCell),
        checkInStr,
        checkOutStr,
        coordStr,
        distanceStr,
        productsStr,
        competitorStr,
      ];
    }).toList();

    return pw.TableHelper.fromTextArray(
      headers: headers,
      data: rows,
      border: pw.TableBorder.all(color: _borderColor, width: 0.6),
      headerDecoration: const pw.BoxDecoration(color: _primaryMaroon),
      headerStyle: pw.TextStyle(
        fontSize: 9,
        fontWeight: pw.FontWeight.bold,
        color: PdfColors.white,
      ),
      cellStyle: const pw.TextStyle(
        fontSize: 8.5,
        color: _textPrimary,
      ),
      oddRowDecoration: const pw.BoxDecoration(color: _zebraRow),
      cellPadding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 6),
      cellAlignments: {
        0: pw.Alignment.center,
        1: pw.Alignment.topLeft,
        2: pw.Alignment.topCenter,
        3: pw.Alignment.topCenter,
        4: pw.Alignment.topCenter,
        5: pw.Alignment.topCenter,
        6: pw.Alignment.topLeft,
        7: pw.Alignment.topLeft,
      },
      columnWidths: const {
        0: pw.FixedColumnWidth(30),
        1: pw.FlexColumnWidth(2.1),
        2: pw.FixedColumnWidth(68),
        3: pw.FixedColumnWidth(68),
        4: pw.FixedColumnWidth(80),
        5: pw.FixedColumnWidth(74),
        6: pw.FlexColumnWidth(2.2),
        7: pw.FlexColumnWidth(1.5),
      },
    );
  }

  pw.Widget _buildFooter(pw.Context context) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(top: 10),
      padding: const pw.EdgeInsets.only(top: 6),
      decoration: const pw.BoxDecoration(
        border: pw.Border(
          top: pw.BorderSide(color: _borderColor, width: 0.6),
        ),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            'Sales Tracker - Dokumen Laporan Otomatis',
            style: const pw.TextStyle(fontSize: 8.5, color: _textSecondary),
          ),
          pw.Text(
            'Halaman ${context.pageNumber} dari ${context.pagesCount}',
            style: const pw.TextStyle(fontSize: 8.5, color: _textSecondary),
          ),
        ],
      ),
    );
  }

  /// Mengubah karakter Unicode tertentu (em-dash, en-dash, bullet) ke ASCII
  /// agar font Helvetica standar PDF merender teks dengan sempurna.
  String _sanitizeAscii(String input) {
    return input
        .replaceAll('\u2013', '-')
        .replaceAll('\u2014', '-')
        .replaceAll('\u2022', '|');
  }
}
