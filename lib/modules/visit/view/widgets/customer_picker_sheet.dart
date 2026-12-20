import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../global_widgets/app_card.dart';
import '../../../../global_widgets/app_empty_state.dart';
import '../../../../global_widgets/app_search_bar.dart';
import '../../../customer/model/customer_model.dart';

/// Bottom sheet pencarian dan pemilihan Customer untuk Langkah 1 Check-In.
///
/// Dirancang besar dan lega agar pengguna Senior / Boomers mudah membaca
/// nama toko, kota, serta menyentuh pilihan tanpa salah klik.
class CustomerPickerSheet extends StatefulWidget {
  const CustomerPickerSheet({
    super.key,
    required this.customers,
    this.selectedCustomerId,
  });

  final List<CustomerModel> customers;
  final String? selectedCustomerId;

  /// Helper statis untuk membuka bottom sheet dan mengembalikan [CustomerModel]
  /// yang dipilih pengguna (`null` jika dibatalkan).
  static Future<CustomerModel?> show(
    BuildContext context, {
    required List<CustomerModel> customers,
    String? selectedCustomerId,
  }) {
    return showModalBottomSheet<CustomerModel>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => FractionallySizedBox(
        heightFactor: 0.85,
        child: CustomerPickerSheet(
          customers: customers,
          selectedCustomerId: selectedCustomerId,
        ),
      ),
    );
  }

  @override
  State<CustomerPickerSheet> createState() => _CustomerPickerSheetState();
}

class _CustomerPickerSheetState extends State<CustomerPickerSheet> {
  String _query = '';

  List<CustomerModel> get _filtered {
    final keyword = _query.trim().toLowerCase();
    if (keyword.isEmpty) return widget.customers;
    return widget.customers.where((c) {
      return c.name.toLowerCase().contains(keyword) ||
          c.city.toLowerCase().contains(keyword) ||
          c.address.toLowerCase().contains(keyword);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final items = _filtered;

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
                        'Pilih Customer Tujuan',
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

          // Pencarian
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: AppSearchBar(
              hintText: 'Cari nama toko atau kota...',
              onChanged: (value) => setState(() => _query = value),
              onCleared: () => setState(() => _query = ''),
            ),
          ),

          // Daftar Customer
          Expanded(
            child: items.isEmpty
                ? const AppEmptyState(
                    icon: Icons.search_off_rounded,
                    title: 'Customer Tidak Ditemukan',
                    message: 'Coba ketik kata kunci nama toko atau kota lain.',
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    itemCount: items.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final customer = items[index];
                      final isSelected =
                          customer.id == widget.selectedCustomerId;

                      return AppCard(
                        backgroundColor: isSelected
                            ? AppColors.infoSurface.withValues(alpha: 0.4)
                            : AppColors.surface,
                        borderColor:
                            isSelected ? AppColors.primary : AppColors.border,
                        onTap: () => Navigator.of(context).pop(customer),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: AppColors.infoSurface,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(
                                Icons.storefront_rounded,
                                size: 26,
                                color: AppColors.onInfoSurface,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    customer.name,
                                    style: AppTheme.cardTitle,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${customer.city} • ${customer.address}',
                                    style: AppTheme.bodySecondary,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'PIC: ${customer.contactPerson}',
                                    style: GoogleFonts.openSans(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (isSelected)
                              const Padding(
                                padding: EdgeInsets.only(left: 8),
                                child: Icon(
                                  Icons.check_circle_rounded,
                                  color: AppColors.primary,
                                  size: 26,
                                ),
                              ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
