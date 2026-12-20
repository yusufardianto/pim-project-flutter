/// Model agregasi produk terlaris (Top 5) untuk grafik & ringkasan Dashboard.
class TopProductModel {
  const TopProductModel({
    required this.itemCode,
    required this.itemName,
    required this.brand,
    required this.unit,
    required this.totalQty,
  });

  /// Kode produk sesuai master item.
  final String itemCode;

  /// Nama produk.
  final String itemName;

  /// Brand produk (`'PIM'` atau `'HELMIGS'`).
  final String brand;

  /// Satuan produk (`'BTL'`, `'DOS'`).
  final String unit;

  /// Akumulasi total jumlah order pada rentang tanggal yang dipilih.
  final int totalQty;

  /// Membuat objek [TopProductModel] dari Map JSON.
  factory TopProductModel.fromJson(Map<String, dynamic> json) {
    return TopProductModel(
      itemCode: (json['item_code'] ?? json['itemCode'] ?? '').toString(),
      itemName: (json['item_name'] ?? json['itemName'] ?? '').toString(),
      brand: (json['brand'] ?? 'PIM').toString(),
      unit: (json['unit'] ?? '').toString(),
      totalQty:
          ((json['total_qty'] ?? json['totalQty']) as num?)?.toInt() ?? 0,
    );
  }

  /// Mengubah objek [TopProductModel] menjadi Map JSON.
  Map<String, dynamic> toJson() {
    return {
      'item_code': itemCode,
      'item_name': itemName,
      'brand': brand,
      'unit': unit,
      'total_qty': totalQty,
    };
  }

  /// Membuat salinan [TopProductModel] dengan sebagian field yang diperbarui.
  TopProductModel copyWith({
    String? itemCode,
    String? itemName,
    String? brand,
    String? unit,
    int? totalQty,
  }) {
    return TopProductModel(
      itemCode: itemCode ?? this.itemCode,
      itemName: itemName ?? this.itemName,
      brand: brand ?? this.brand,
      unit: unit ?? this.unit,
      totalQty: totalQty ?? this.totalQty,
    );
  }
}
