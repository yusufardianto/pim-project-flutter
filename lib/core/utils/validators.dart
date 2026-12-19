/// Kumpulan fungsi validasi form dengan pesan error Bahasa Indonesia yang ramah
/// dan jelas untuk pengguna Senior / Boomers.
///
/// Semua fungsi mengembalikan `null` jika input valid, atau `String` pesan
/// kesalahan jika input tidak valid (sesuai standar `FormFieldValidator<String>`).
abstract final class AppValidators {
  /// Pola regex standar untuk memvalidasi format alamat email.
  static final RegExp _emailRegex = RegExp(
    r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
  );

  /// Validasi bahwa kolom WAJIB diisi (tidak boleh kosong atau hanya spasi).
  ///
  /// Contoh penggunaan:
  /// ```dart
  /// validator: (value) => AppValidators.required(value, fieldName: 'Nama Toko'),
  /// ```
  static String? required(String? value, {String fieldName = 'Kolom ini'}) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName wajib diisi.';
    }
    return null;
  }

  /// Validasi alamat email: wajib diisi dan harus sesuai format email yang benar.
  static String? email(String? value, {String fieldName = 'Email'}) {
    final requiredError = required(value, fieldName: fieldName);
    if (requiredError != null) return requiredError;

    final cleaned = value!.trim();
    if (!_emailRegex.hasMatch(cleaned)) {
      return 'Format $fieldName tidak valid. Contoh: nama@perusahaan.com';
    }
    return null;
  }

  /// Validasi angka yang harus bernilai lebih dari 0 (`> 0`).
  ///
  /// Mendukung input dengan pemisah desimal titik (`.`) atau koma (`,`), serta
  /// otomatis mengabaikan spasi di awal/akhir.
  ///
  /// Cocok untuk kolom seperti: jumlah order, nominal tagihan, atau target.
  static String? positiveNumber(
    String? value, {
    String fieldName = 'Nilai',
  }) {
    final requiredError = required(value, fieldName: fieldName);
    if (requiredError != null) return requiredError;

    // Normalisasi koma ke titik agar mudah diparsing oleh double.tryParse
    final normalized = value!.trim().replaceAll(',', '.');
    final parsed = double.tryParse(normalized);

    if (parsed == null) {
      return '$fieldName harus berupa angka yang benar.';
    }
    if (parsed <= 0) {
      return '$fieldName harus lebih dari 0.';
    }
    return null;
  }

  /// Validasi panjang minimum karakter (misal untuk kata sandi atau catatan).
  static String? minLength(
    String? value, {
    required int min,
    String fieldName = 'Kolom ini',
  }) {
    final requiredError = required(value, fieldName: fieldName);
    if (requiredError != null) return requiredError;

    if (value!.trim().length < min) {
      return '$fieldName minimal harus $min karakter.';
    }
    return null;
  }
}
