import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_theme.dart';

/// Komponen kotak input teks standar aplikasi **Sales Tracker**.
///
/// Aturan desain Senior / Boomers yang diterapkan:
/// - Label selalu berada **DI ATAS** kotak input (15sp SemiBold), bukan
///   floating label kecil yang sulit dibaca.
/// - Teks isi & hint berukuran `16sp` dengan kontras tinggi.
/// - Mendukung input banyak baris (`maxLines`) dan toggle kata sandi
///   (`isPassword: true`) lengkap dengan keterangan teks yang jelas.
class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    required this.label,
    this.controller,
    this.hintText,
    this.helperText,
    this.validator,
    this.keyboardType = TextInputType.text,
    this.textInputAction = TextInputAction.next,
    this.isPassword = false,
    this.isRequired = false,
    this.readOnly = false,
    this.enabled = true,
    this.maxLines = 1,
    this.minLines,
    this.prefixIcon,
    this.suffixWidget,
    this.inputFormatters,
    this.onChanged,
    this.onTap,
    this.onFieldSubmitted,
  });

  /// Label deskriptif yang ditampilkan tepat di atas kotak input.
  final String label;

  /// Controller teks opsional.
  final TextEditingController? controller;

  /// Contoh / petunjuk isian di dalam kotak input.
  final String? hintText;

  /// Teks bantuan tambahan di bawah kotak input.
  final String? helperText;

  /// Fungsi validasi form (misal dari `AppValidators`).
  final FormFieldValidator<String>? validator;

  /// Jenis keyboard (misal email, angka, multiline).
  final TextInputType keyboardType;

  /// Aksi tombol enter pada keyboard.
  final TextInputAction textInputAction;

  /// Aktifkan untuk menyembunyikan teks dan menampilkan tombol lihat/sembunyikan.
  final bool isPassword;

  /// Jika `true`, menampilkan tanda `*` merah di sebelah label.
  final bool isRequired;

  /// Jika `true`, kotak tidak bisa diketik langsung (cocok untuk date/dropdown picker).
  final bool readOnly;

  /// Status aktif/non-aktif input.
  final bool enabled;

  /// Jumlah baris maksimal (otomatis `1` jika [isPassword] bernilai `true`).
  final int maxLines;

  /// Jumlah baris minimal untuk input multiline.
  final int? minLines;

  /// Ikon opsional di sisi kiri kotak input.
  final IconData? prefixIcon;

  /// Widget opsional di sisi kanan kotak input (diabaikan jika [isPassword] aktif).
  final Widget? suffixWidget;

  /// Formatter input tambahan (misal hanya angka).
  final List<TextInputFormatter>? inputFormatters;

  /// Callback setiap kali isi teks berubah.
  final ValueChanged<String>? onChanged;

  /// Callback ketika kotak input disentuh.
  final VoidCallback? onTap;

  /// Callback ketika pengguna menekan tombol submit di keyboard.
  final ValueChanged<String>? onFieldSubmitted;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  late bool _obscureText;

  @override
  void initState() {
    super.initState();
    _obscureText = widget.isPassword;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Label tegas di atas kotak input (15sp SemiBold)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: RichText(
            text: TextSpan(
              text: widget.label,
              style: AppTheme.inputLabel,
              children: widget.isRequired
                  ? [
                      TextSpan(
                        text: ' *',
                        style: AppTheme.inputLabel.copyWith(
                          color: AppColors.error,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ]
                  : const [],
            ),
          ),
        ),

        // Kotak input dengan teks 16sp dan border jelas
        TextFormField(
          controller: widget.controller,
          validator: widget.validator,
          keyboardType: widget.maxLines > 1 && !widget.isPassword
              ? TextInputType.multiline
              : widget.keyboardType,
          textInputAction: widget.maxLines > 1 && !widget.isPassword
              ? TextInputAction.newline
              : widget.textInputAction,
          obscureText: widget.isPassword ? _obscureText : false,
          readOnly: widget.readOnly,
          enabled: widget.enabled,
          maxLines: widget.isPassword ? 1 : widget.maxLines,
          minLines: widget.isPassword ? 1 : widget.minLines,
          inputFormatters: widget.inputFormatters,
          onChanged: widget.onChanged,
          onTap: widget.onTap,
          onFieldSubmitted: widget.onFieldSubmitted,
          style: GoogleFonts.openSans(
            fontSize: 16,
            fontWeight: FontWeight.w400,
            color: widget.enabled
                ? AppColors.textPrimary
                : AppColors.textSecondary,
          ),
          decoration: InputDecoration(
            hintText: widget.hintText,
            helperText: widget.helperText,
            helperStyle: AppTheme.bodySecondary.copyWith(fontSize: 14),
            fillColor: widget.enabled
                ? AppColors.background
                : AppColors.surfaceSubtle,
            prefixIcon: widget.prefixIcon != null
                ? Icon(
                    widget.prefixIcon,
                    size: 22,
                    color: AppColors.textSecondary,
                  )
                : null,
            suffixIcon: widget.isPassword
                ? _buildPasswordToggle()
                : widget.suffixWidget,
          ),
        ),
      ],
    );
  }

  /// Tombol toggle kata sandi yang selalu menyertakan ikon + label teks jelas.
  Widget _buildPasswordToggle() {
    return InkWell(
      onTap: () => setState(() => _obscureText = !_obscureText),
      borderRadius: BorderRadius.circular(AppTheme.borderRadius),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              _obscureText
                  ? Icons.visibility_outlined
                  : Icons.visibility_off_outlined,
              size: 20,
              color: AppColors.primary,
            ),
            const SizedBox(width: 4),
            Text(
              _obscureText ? 'Lihat' : 'Tutup',
              style: GoogleFonts.openSans(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
