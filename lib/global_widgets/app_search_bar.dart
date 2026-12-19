import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_theme.dart';

/// Komponen kotak pencarian standar aplikasi **Sales Tracker**.
///
/// Dirancang agar mudah digunakan pengguna Senior / Boomers:
/// - Tinggi nyaman minimal `52dp` dengan teks `16sp`.
/// - Dilengkapi tombol "Hapus" berlabel teks Bahasa Indonesia yang muncul
///   otomatis saat pengguna mengetik kata kunci.
class AppSearchBar extends StatefulWidget {
  const AppSearchBar({
    super.key,
    this.controller,
    this.hintText = 'Cari nama toko atau alamat...',
    this.onChanged,
    this.onSubmitted,
    this.onCleared,
  });

  /// Controller teks opsional. Jika tidak diisi, widget membuat controller internal.
  final TextEditingController? controller;

  /// Teks petunjuk di dalam kotak pencarian.
  final String hintText;

  /// Callback setiap kali kata kunci pencarian berubah.
  final ValueChanged<String>? onChanged;

  /// Callback ketika pengguna menekan tombol cari pada keyboard.
  final ValueChanged<String>? onSubmitted;

  /// Callback ketika tombol "Hapus" ditekan.
  final VoidCallback? onCleared;

  @override
  State<AppSearchBar> createState() => _AppSearchBarState();
}

class _AppSearchBarState extends State<AppSearchBar> {
  late TextEditingController _effectiveController;
  bool _ownsController = false;

  @override
  void initState() {
    super.initState();
    if (widget.controller != null) {
      _effectiveController = widget.controller!;
    } else {
      _effectiveController = TextEditingController();
      _ownsController = true;
    }
    _effectiveController.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    _effectiveController.removeListener(_onTextChanged);
    if (_ownsController) {
      _effectiveController.dispose();
    }
    super.dispose();
  }

  void _onTextChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  void _handleClear() {
    _effectiveController.clear();
    widget.onChanged?.call('');
    widget.onCleared?.call();
  }

  @override
  Widget build(BuildContext context) {
    final hasText = _effectiveController.text.isNotEmpty;

    return TextField(
      controller: _effectiveController,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      textInputAction: TextInputAction.search,
      style: GoogleFonts.openSans(
        fontSize: 16,
        color: AppColors.textPrimary,
      ),
      decoration: InputDecoration(
        hintText: widget.hintText,
        filled: true,
        fillColor: AppColors.background,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 15,
        ),
        prefixIcon: const Icon(
          Icons.search_rounded,
          size: 24,
          color: AppColors.primary,
        ),
        suffixIcon: hasText
            ? InkWell(
                onTap: _handleClear,
                borderRadius: BorderRadius.circular(AppTheme.borderRadius),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.close_rounded,
                        size: 20,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Hapus',
                        style: GoogleFonts.openSans(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            : null,
      ),
    );
  }
}
