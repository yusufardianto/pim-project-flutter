/// Model data pengguna (sales / supervisor) pada aplikasi **Sales Tracker**.
class UserModel {
  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
  });

  /// ID unik pengguna.
  final String id;

  /// Nama lengkap pengguna yang tampil di sapaan beranda.
  final String name;

  /// Alamat email yang digunakan untuk masuk (login).
  final String email;

  /// Peran pengguna (contoh: `'sales'`, `'supervisor'`).
  final String role;

  /// Membuat objek [UserModel] dari Map JSON (misal respons API / Supabase).
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      role: (json['role'] ?? 'sales').toString(),
    );
  }

  /// Mengubah objek [UserModel] menjadi Map JSON.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'role': role,
    };
  }

  /// Membuat salinan [UserModel] dengan sebagian field yang diperbarui.
  UserModel copyWith({
    String? id,
    String? name,
    String? email,
    String? role,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
    );
  }
}
