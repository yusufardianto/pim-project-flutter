/// Model detail item produk yang dipesan / dicatat dalam sebuah kunjungan sales.
class VisitItemModel {
  const VisitItemModel({
    required this.id,
    required this.visitId,
    required this.itemCode,
    required this.itemName,
    required this.unit,
    required this.brand,
    required this.qty,
  });

  /// ID unik baris item kunjungan.
  final String id;

  /// ID kunjungan induk ([VisitModel.id]).
  final String visitId;

  /// Kode produk sesuai [MasterItemModel.code].
  final String itemCode;

  /// Nama produk untuk ditampilkan langsung di daftar kunjungan.
  final String itemName;

  /// Satuan produk (contoh: `'BTL'`, `'DOS'`).
  final String unit;

  /// Brand produk (`'PIM'` atau `'HELMIGS'`).
  final String brand;

  /// Jumlah pesanan (harus > 0).
  final int qty;

  /// Membuat objek [VisitItemModel] dari Map JSON.
  factory VisitItemModel.fromJson(Map<String, dynamic> json) {
    return VisitItemModel(
      id: (json['id'] ?? '').toString(),
      visitId: (json['visit_id'] ?? json['visitId'] ?? '').toString(),
      itemCode: (json['item_code'] ?? json['itemCode'] ?? '').toString(),
      itemName: (json['item_name'] ?? json['itemName'] ?? '').toString(),
      unit: (json['unit'] ?? '').toString(),
      brand: (json['brand'] ?? 'PIM').toString(),
      qty: (json['qty'] as num?)?.toInt() ?? 0,
    );
  }

  /// Mengubah objek [VisitItemModel] menjadi Map JSON (`snake_case` siap Supabase).
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'visit_id': visitId,
      'item_code': itemCode,
      'item_name': itemName,
      'unit': unit,
      'brand': brand,
      'qty': qty,
    };
  }

  /// Membuat salinan [VisitItemModel] dengan sebagian field yang diperbarui.
  VisitItemModel copyWith({
    String? id,
    String? visitId,
    String? itemCode,
    String? itemName,
    String? unit,
    String? brand,
    int? qty,
  }) {
    return VisitItemModel(
      id: id ?? this.id,
      visitId: visitId ?? this.visitId,
      itemCode: itemCode ?? this.itemCode,
      itemName: itemName ?? this.itemName,
      unit: unit ?? this.unit,
      brand: brand ?? this.brand,
      qty: qty ?? this.qty,
    );
  }
}
