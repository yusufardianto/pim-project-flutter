/// Model data pelanggan / toko / apotek tujuan kunjungan sales.
class CustomerModel {
  const CustomerModel({
    required this.id,
    required this.name,
    required this.address,
    required this.city,
    required this.contactPerson,
    this.photoUrl,
    required this.createdBy,
    required this.createdAt,
  });

  /// ID unik pelanggan.
  final String id;

  /// Nama toko / apotek / outlet.
  final String name;

  /// Alamat lengkap lokasi toko.
  final String address;

  /// Nama kota / kabupaten (contoh: `'Surabaya'`).
  final String city;

  /// Nama penanggung jawab / pemilik toko yang biasa ditemui sales.
  final String contactPerson;

  /// URL atau path lokal foto tampak depan toko (opsional).
  final String? photoUrl;

  /// ID pengguna yang mendaftarkan data pelanggan ini.
  final String createdBy;

  /// Waktu saat data pelanggan dibuat.
  final DateTime createdAt;

  /// Membuat objek [CustomerModel] dari Map JSON.
  ///
  /// Mendukung kunci `snake_case` (standar Supabase/PostgreSQL) maupun
  /// `camelCase` agar fleksibel saat transisi dari Mock ke backend asli.
  factory CustomerModel.fromJson(Map<String, dynamic> json) {
    final rawCreatedAt = json['created_at'] ?? json['createdAt'];
    return CustomerModel(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      address: (json['address'] ?? '').toString(),
      city: (json['city'] ?? '').toString(),
      contactPerson:
          (json['contact_person'] ?? json['contactPerson'] ?? '').toString(),
      photoUrl: (json['photo_url'] ?? json['photoUrl']) as String?,
      createdBy: (json['created_by'] ?? json['createdBy'] ?? '').toString(),
      createdAt: rawCreatedAt is DateTime
          ? rawCreatedAt
          : DateTime.tryParse(rawCreatedAt?.toString() ?? '') ?? DateTime.now(),
    );
  }

  /// Mengubah objek [CustomerModel] menjadi Map JSON (`snake_case` siap Supabase).
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'address': address,
      'city': city,
      'contact_person': contactPerson,
      'photo_url': photoUrl,
      'created_by': createdBy,
      'created_at': createdAt.toIso8601String(),
    };
  }

  /// Membuat salinan [CustomerModel] dengan sebagian field yang diperbarui.
  CustomerModel copyWith({
    String? id,
    String? name,
    String? address,
    String? city,
    String? contactPerson,
    String? photoUrl,
    String? createdBy,
    DateTime? createdAt,
  }) {
    return CustomerModel(
      id: id ?? this.id,
      name: name ?? this.name,
      address: address ?? this.address,
      city: city ?? this.city,
      contactPerson: contactPerson ?? this.contactPerson,
      photoUrl: photoUrl ?? this.photoUrl,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
