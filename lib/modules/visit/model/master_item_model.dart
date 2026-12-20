/// Model master produk yang ditawarkan oleh tim sales (brand `PIM` atau `HELMIGS`).
class MasterItemModel {
  const MasterItemModel({
    required this.code,
    required this.name,
    required this.unit,
    required this.brand,
  });

  /// Kode unik barang (contoh: `'J1.2.ALK.03'`).
  final String code;

  /// Nama lengkap produk beserta kemasan (contoh: `'ALKOHOL 70% @1000 ML'`).
  final String name;

  /// Satuan barang (contoh: `'BTL'`, `'DOS'`).
  final String unit;

  /// Merek resmi produk: `'PIM'` atau `'HELMIGS'`.
  final String brand;

  /// Membuat objek [MasterItemModel] dari Map JSON.
  factory MasterItemModel.fromJson(Map<String, dynamic> json) {
    return MasterItemModel(
      code: (json['code'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      unit: (json['unit'] ?? '').toString(),
      brand: (json['brand'] ?? 'PIM').toString(),
    );
  }

  /// Mengubah objek [MasterItemModel] menjadi Map JSON.
  Map<String, dynamic> toJson() {
    return {
      'code': code,
      'name': name,
      'unit': unit,
      'brand': brand,
    };
  }

  /// Membuat salinan [MasterItemModel] dengan sebagian field yang diperbarui.
  MasterItemModel copyWith({
    String? code,
    String? name,
    String? unit,
    String? brand,
  }) {
    return MasterItemModel(
      code: code ?? this.code,
      name: name ?? this.name,
      unit: unit ?? this.unit,
      brand: brand ?? this.brand,
    );
  }
}
