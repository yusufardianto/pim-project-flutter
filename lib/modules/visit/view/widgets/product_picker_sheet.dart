import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../global_widgets/app_badge.dart';
import '../../../../global_widgets/app_button.dart';
import '../../../../global_widgets/app_card.dart';
import '../../../../global_widgets/app_empty_state.dart';
import '../../../../global_widgets/app_search_bar.dart';
import '../../model/master_item_model.dart';

/// Hasil pilihan produk & jumlah dari [ProductPickerSheet].
class ProductPickerResult {
  const ProductPickerResult({
    required this.item,
    required this.qty,
  });

  final MasterItemModel item;
  final int qty;
}

/// Bottom sheet untuk memilih produk PIM / HELMIGS dari `master_items` dan
/// mengisi jumlah (`Qty`) dengan tombol `-` / `+` besar ramah jari senior.
class ProductPickerSheet extends StatefulWidget {
  const ProductPickerSheet({
    super.key,
    required this.masterItems,
    this.initialItem,
    this.initialQty = 1,
  });

  final List<MasterItemModel> masterItems;
  final MasterItemModel? initialItem;
  final int initialQty;

  /// Membuka bottom sheet picker produk dan mengembalikan [ProductPickerResult].
  static Future<ProductPickerResult?> show(
    BuildContext context, {
    required List<MasterItemModel> masterItems,
    MasterItemModel? initialItem,
    int initialQty = 1,
  }) {
    return showModalBottomSheet<ProductPickerResult>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: FractionallySizedBox(
          heightFactor: 0.9,
          child: ProductPickerSheet(
            masterItems: masterItems,
            initialItem: initialItem,
            initialQty: initialQty,
          ),
        ),
      ),
    );
  }

  @override
  State<ProductPickerSheet> createState() => _ProductPickerSheetState();
}

class _ProductPickerSheetState extends State<ProductPickerSheet> {
  String _query = '';
  MasterItemModel? _selectedItem;
  late int _qty;
  late final TextEditingController _qtyController;

  @override
  void initState() {
    super.initState();
    _selectedItem = widget.initialItem;
    _qty = widget.initialQty > 0 ? widget.initialQty : 1;
    _qtyController = TextEditingController(text: _qty.toString());
  }

  @override
  void dispose() {
    _qtyController.dispose();
    super.dispose();
  }

  List<MasterItemModel> get _filteredItems {
    final keyword = _query.trim().toLowerCase();
    if (keyword.isEmpty) return widget.masterItems;
    return widget.masterItems.where((item) {
      return item.code.toLowerCase().contains(keyword) ||
          item.name.toLowerCase().contains(keyword) ||
          item.brand.toLowerCase().contains(keyword);
    }).toList();
  }

  void _setQty(int newQty) {
    final safeQty = newQty < 1 ? 1 : newQty;
    setState(() {
      _qty = safeQty;
      _qtyController.text = safeQty.toString();
      _qtyController.selection = TextSelection.fromPosition(
        TextPosition(offset: _qtyController.text.length),
      );
    });
  }

  void _onQtyTextChanged(String value) {
    final parsed = int.tryParse(value);
    if (parsed != null && parsed > 0) {
      setState(() => _qty = parsed);
    }
  }

  void _submit() {
    final item = _selectedItem;
    if (item == null) return;
    final parsed = int.tryParse(_qtyController.text) ?? _qty;
    if (parsed <= 0) return;

    Navigator.of(context).pop(ProductPickerResult(item: item, qty: parsed));
  }

  @override
  Widget build(BuildContext context) {
    final items = _filteredItems;
    final isEditMode = widget.initialItem != null;

    return SafeArea(
      child: Column(
        children: [
          // Handle bar & Header
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 12, 8),
            child: Column(
              children: [
                Container(
                  width: 44,
                  height: 5,
                  decoration: BoxDecoration(
                    color: AppColors.borderStrong,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        isEditMode
                            ? 'Ubah Jumlah Produk'
                            : 'Tambah Produk PIM / Helmigs',
                        style: AppTheme.pageTitle.copyWith(fontSize: 20),
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded, size: 22),
                      label: const Text('Tutup'),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Pencarian produk (hanya saat mode tambah)
          if (!isEditMode)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
              child: AppSearchBar(
                hintText: 'Cari kode atau nama produk...',
                onChanged: (value) => setState(() => _query = value),
                onCleared: () => setState(() => _query = ''),
              ),
            ),

          // Daftar Master Item
          Expanded(
            child: items.isEmpty
                ? const AppEmptyState(
                    icon: Icons.inventory_2_outlined,
                    title: 'Produk Tidak Ditemukan',
                    message: 'Coba ketik kode atau nama produk lainnya.',
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                    itemCount: isEditMode ? 1 : items.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final item = isEditMode ? widget.initialItem! : items[index];
                      final isSelected = _selectedItem?.code == item.code;

                      return AppCard(
                        backgroundColor: isSelected
                            ? AppColors.infoSurface.withValues(alpha: 0.45)
                            : AppColors.surface,
                        borderColor:
                            isSelected ? AppColors.primary : AppColors.border,
                        onTap: isEditMode
                            ? null
                            : () => setState(() => _selectedItem = item),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 6,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: [
                                      _buildBrandBadge(item.brand),
                                      Text(
                                        item.code,
                                        style: GoogleFonts.openSans(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.surfaceSubtle,
                                          borderRadius:
                                              BorderRadius.circular(6),
                                          border: Border.all(
                                            color: AppColors.border,
                                          ),
                                        ),
                                        child: Text(
                                          'Satuan: ${item.unit}',
                                          style: GoogleFonts.openSans(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    item.name,
                                    style: AppTheme.cardTitle.copyWith(
                                      fontSize: 16.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (isSelected)
                              const Padding(
                                padding: EdgeInsets.only(left: 10, top: 4),
                                child: Icon(
                                  Icons.check_circle_rounded,
                                  color: AppColors.primary,
                                  size: 28,
                                ),
                              ),
                          ],
                        ),
                      );
                    },
                  ),
          ),

          // Panel Kontrol Qty (- / +) & Tombol Simpan di bagian bawah
          Container(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            decoration: const BoxDecoration(
              color: AppColors.background,
              border: Border(
                top: BorderSide(color: AppColors.border, width: 1.5),
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.shadow,
                  blurRadius: 8,
                  offset: Offset(0, -2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_selectedItem != null) ...[
                  Text(
                    'Jumlah Terjual (${_selectedItem!.unit})',
                    style: AppTheme.inputLabel,
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      // Tombol Kurang (-) besar
                      _QtyStepperButton(
                        icon: Icons.remove_rounded,
                        label: 'Kurang',
                        onPressed: _qty > 1 ? () => _setQty(_qty - 1) : null,
                      ),
                      const SizedBox(width: 12),

                      // Kotak angka Qty yang dapat diketik langsung
                      Expanded(
                        child: TextField(
                          controller: _qtyController,
                          keyboardType: TextInputType.number,
                          textAlign: TextAlign.center,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          onChanged: _onQtyTextChanged,
                          style: GoogleFonts.openSans(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                          decoration: const InputDecoration(
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 12,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),

                      // Tombol Tambah (+) besar
                      _QtyStepperButton(
                        icon: Icons.add_rounded,
                        label: 'Tambah',
                        onPressed: () => _setQty(_qty + 1),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                ],
                AppButton(
                  label: _selectedItem == null
                      ? 'Pilih Produk Terlebih Dahulu'
                      : 'Simpan Produk ($_qty ${_selectedItem!.unit})',
                  icon: Icons.check_rounded,
                  onPressed: _selectedItem == null ? null : _submit,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBrandBadge(String brand) {
    if (brand.toUpperCase() == 'HELMIGS') {
      return const AppBadge.brandHelmigs();
    }
    return const AppBadge.brandPim();
  }
}

/// Tombol `-` / `+` besar ramah jari senior dengan ikon & label teks singkat.
class _QtyStepperButton extends StatelessWidget {
  const _QtyStepperButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;

    return SizedBox(
      height: 54,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          backgroundColor:
              enabled ? AppColors.background : AppColors.surfaceSubtle,
          foregroundColor:
              enabled ? AppColors.primary : AppColors.textSecondary,
          side: BorderSide(
            color: enabled ? AppColors.primary : AppColors.border,
            width: 1.5,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          minimumSize: const Size(84, 54),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTheme.borderRadius),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 22),
            const SizedBox(width: 4),
            Text(
              label,
              style: GoogleFonts.openSans(
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
