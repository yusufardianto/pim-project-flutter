import 'package:image_picker/image_picker.dart';

/// Layanan pengambilan foto dari Kamera atau Galeri menggunakan `image_picker`.
///
/// Secara otomatis mengompresi foto (`maxWidth: 1024`, `imageQuality: 75`)
/// agar ukuran file tetap hemat kuota saat diunggah dari lapangan.
class MediaService {
  MediaService({ImagePicker? picker}) : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  /// Lebar maksimum gambar hasil kompresi (piksel).
  static const double defaultMaxWidth = 1024;

  /// Kualitas kompresi JPEG (0–100).
  static const int defaultImageQuality = 75;

  /// Mengambil foto baru langsung dari kamera belakang perangkat.
  ///
  /// Mengembalikan `null` jika pengguna membatalkan pengambilan foto.
  Future<XFile?> pickFromCamera() async {
    return _picker.pickImage(
      source: ImageSource.camera,
      maxWidth: defaultMaxWidth,
      imageQuality: defaultImageQuality,
      preferredCameraDevice: CameraDevice.rear,
    );
  }

  /// Memilih foto yang sudah tersimpan dari galeri perangkat.
  ///
  /// Mengembalikan `null` jika pengguna membatalkan pemilihan foto.
  Future<XFile?> pickFromGallery() async {
    return _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: defaultMaxWidth,
      imageQuality: defaultImageQuality,
    );
  }
}
