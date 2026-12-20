import 'visit_item_model.dart';

/// Model data satu sesi kunjungan sales ke toko/pelanggan, mulai dari
/// Check-In GPS, pencatatan produk kompetitor & item order, hingga Check-Out.
class VisitModel {
  const VisitModel({
    required this.id,
    required this.userId,
    required this.customerId,
    required this.customerName,
    this.customerAddress = '',
    required this.customerCity,
    required this.checkInAt,
    required this.checkInLat,
    required this.checkInLng,
    this.checkOutAt,
    this.checkOutLat,
    this.checkOutLng,
    this.competitorProducts = '',
    this.items = const [],
  });

  /// ID unik kunjungan.
  final String id;

  /// ID sales yang melakukan kunjungan.
  final String userId;

  /// ID pelanggan yang dikunjungi.
  final String customerId;

  /// Nama pelanggan (disimpan agar langsung tampil tanpa join tambahan di UI).
  final String customerName;

  /// Alamat lengkap pelanggan (diambil dari relasi tabel `customers.address`).
  final String customerAddress;

  /// Kota pelanggan.
  final String customerCity;

  /// Waktu saat sales melakukan Check-In.
  final DateTime checkInAt;

  /// Koordinat lintang (latitude) saat Check-In.
  final double checkInLat;

  /// Koordinat bujur (longitude) saat Check-In.
  final double checkInLng;

  /// Waktu saat sales melakukan Check-Out (`null` jika kunjungan masih aktif).
  final DateTime? checkOutAt;

  /// Koordinat lintang saat Check-Out (`null` jika belum Check-Out).
  final double? checkOutLat;

  /// Koordinat bujur saat Check-Out (`null` jika belum Check-Out).
  final double? checkOutLng;

  /// Catatan produk kompetitor yang ditemukan di toko selama kunjungan.
  final String competitorProducts;

  /// Daftar produk yang dipesan / dicatat selama kunjungan berlangsung.
  final List<VisitItemModel> items;

  /// Bernilai `true` jika kunjungan masih berlangsung (belum Check-Out).
  bool get isActive => checkOutAt == null;

  /// Total seluruh unit/qty produk yang dicatat pada kunjungan ini.
  int get totalQty => items.fold(0, (sum, item) => sum + item.qty);

  /// Durasi kunjungan (jika belum Check-Out, dihitung sampai waktu sekarang).
  Duration get duration => (checkOutAt ?? DateTime.now()).difference(checkInAt);

  /// Membuat objek [VisitModel] dari Map JSON.
  factory VisitModel.fromJson(Map<String, dynamic> json) {
    final rawCheckInAt = json['check_in_at'] ?? json['checkInAt'];
    final rawCheckOutAt = json['check_out_at'] ?? json['checkOutAt'];
    final rawItems = json['items'] as List<dynamic>? ?? const [];

    return VisitModel(
      id: (json['id'] ?? '').toString(),
      userId: (json['user_id'] ?? json['userId'] ?? '').toString(),
      customerId: (json['customer_id'] ?? json['customerId'] ?? '').toString(),
      customerName:
          (json['customer_name'] ?? json['customerName'] ?? '').toString(),
      customerAddress: (json['customer_address'] ??
              json['customerAddress'] ??
              '')
          .toString(),
      customerCity:
          (json['customer_city'] ?? json['customerCity'] ?? '').toString(),
      checkInAt: rawCheckInAt is DateTime
          ? rawCheckInAt
          : DateTime.tryParse(rawCheckInAt?.toString() ?? '') ?? DateTime.now(),
      checkInLat:
          ((json['check_in_lat'] ?? json['checkInLat']) as num?)?.toDouble() ??
              0.0,
      checkInLng:
          ((json['check_in_lng'] ?? json['checkInLng']) as num?)?.toDouble() ??
              0.0,
      checkOutAt: rawCheckOutAt == null
          ? null
          : (rawCheckOutAt is DateTime
              ? rawCheckOutAt
              : DateTime.tryParse(rawCheckOutAt.toString())),
      checkOutLat:
          ((json['check_out_lat'] ?? json['checkOutLat']) as num?)?.toDouble(),
      checkOutLng:
          ((json['check_out_lng'] ?? json['checkOutLng']) as num?)?.toDouble(),
      competitorProducts: (json['competitor_products'] ??
              json['competitorProducts'] ??
              '')
          .toString(),
      items: rawItems
          .whereType<Map<String, dynamic>>()
          .map(VisitItemModel.fromJson)
          .toList(),
    );
  }

  /// Mengubah objek [VisitModel] menjadi Map JSON (`snake_case` siap Supabase).
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'customer_id': customerId,
      'customer_name': customerName,
      'customer_address': customerAddress,
      'customer_city': customerCity,
      'check_in_at': checkInAt.toIso8601String(),
      'check_in_lat': checkInLat,
      'check_in_lng': checkInLng,
      'check_out_at': checkOutAt?.toIso8601String(),
      'check_out_lat': checkOutLat,
      'check_out_lng': checkOutLng,
      'competitor_products': competitorProducts,
      'items': items.map((item) => item.toJson()).toList(),
    };
  }

  /// Membuat salinan [VisitModel] dengan sebagian field yang diperbarui.
  VisitModel copyWith({
    String? id,
    String? userId,
    String? customerId,
    String? customerName,
    String? customerAddress,
    String? customerCity,
    DateTime? checkInAt,
    double? checkInLat,
    double? checkInLng,
    DateTime? checkOutAt,
    double? checkOutLat,
    double? checkOutLng,
    String? competitorProducts,
    List<VisitItemModel>? items,
  }) {
    return VisitModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      customerId: customerId ?? this.customerId,
      customerName: customerName ?? this.customerName,
      customerAddress: customerAddress ?? this.customerAddress,
      customerCity: customerCity ?? this.customerCity,
      checkInAt: checkInAt ?? this.checkInAt,
      checkInLat: checkInLat ?? this.checkInLat,
      checkInLng: checkInLng ?? this.checkInLng,
      checkOutAt: checkOutAt ?? this.checkOutAt,
      checkOutLat: checkOutLat ?? this.checkOutLat,
      checkOutLng: checkOutLng ?? this.checkOutLng,
      competitorProducts: competitorProducts ?? this.competitorProducts,
      items: items ?? this.items,
    );
  }
}
