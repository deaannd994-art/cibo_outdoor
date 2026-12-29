import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/responsive.dart';
import '../../shared/models/product.dart';
import '../../shared/providers/app_providers.dart';
import '../../shared/widgets/app_buttons.dart';
import '../../shared/widgets/app_shell.dart';
import '../../shared/widgets/app_status_badge.dart';
import '../../shared/widgets/product_card.dart';
import '../../shared/widgets/section_card.dart';

/// Inventaris Barang Admin adaptif (`daftar_barang` & `daftar_barang_admin_desktop`).
class AdminInventoryScreen extends ConsumerStatefulWidget {
  const AdminInventoryScreen({super.key});

  @override
  ConsumerState<AdminInventoryScreen> createState() =>
      _AdminInventoryScreenState();
}

class _AdminInventoryScreenState extends ConsumerState<AdminInventoryScreen> {
  final _searchCtrl = TextEditingController();
  ProductUnitStatus? _statusFilter;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _confirmDelete(Product product) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Hapus ${product.name}?', style: AppTextStyles.titleLg()),
        content: Text(
          'Barang akan dihapus dari katalog toko. Riwayat transaksi lama tetap tersimpan.',
          style: AppTextStyles.bodyMd(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () {
              ref.read(appStateProvider.notifier).deleteProduct(product.id);
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('${product.name} telah dihapus.')),
              );
            },
            child: const Text('Ya, Hapus'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(appStateProvider);
    final isDesktop = AppResponsive.isDesktop(context);
    final totalUnits =
        state.products.fold<int>(0, (sum, p) => sum + p.totalStock);

    final query = _searchCtrl.text.trim().toLowerCase();
    final filtered = state.products.where((p) {
      if (query.isNotEmpty) {
        final match = p.name.toLowerCase().contains(query) ||
            p.sku.toLowerCase().contains(query) ||
            p.category.toLowerCase().contains(query);
        if (!match) return false;
      }
      if (_statusFilter != null && p.status != _statusFilter) return false;
      return true;
    }).toList();

    return AdminShellScaffold(
      currentRoute: '/admin/barang',
      title: 'Inventaris Barang',
      subtitle: '$totalUnits total unit • ${state.products.length} jenis barang',
      headerActions: [
        Padding(
          padding: EdgeInsets.only(right: isDesktop ? 0 : 12),
          child: AppPrimaryButton(
            label: isDesktop ? 'Tambah Barang' : 'Tambah',
            icon: Icons.add,
            fullWidth: false,
            compact: true,
            onPressed: () => context.push('/admin/barang/tambah'),
          ),
        ),
      ],
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              isDesktop ? 28 : AppSpacing.pageMargin,
              8,
              isDesktop ? 28 : AppSpacing.pageMargin,
              8,
            ),
            child: TextField(
              controller: _searchCtrl,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                hintText: 'Cari nama alat, SKU, atau kategori...',
                prefixIcon: Icon(Icons.search),
              ),
            ),
          ),
          SizedBox(
            height: 46,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(
                horizontal: isDesktop ? 28 : AppSpacing.pageMargin,
              ),
              children: [
                _statusChip('Semua', null),
                const SizedBox(width: 8),
                _statusChip('Tersedia', ProductUnitStatus.available),
                const SizedBox(width: 8),
                _statusChip('Disewa', ProductUnitStatus.rented),
                const SizedBox(width: 8),
                _statusChip('Perawatan', ProductUnitStatus.maintenance),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Text(
                      'Tidak ada barang yang cocok.',
                      style: AppTextStyles.bodyMd(
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  )
                : isDesktop
                    ? _buildDesktopTable(filtered)
                    : _buildMobileList(filtered),
          ),
        ],
      ),
    );
  }

  Widget _statusChip(String label, ProductUnitStatus? value) {
    final active = _statusFilter == value;
    return ChoiceChip(
      label: Text(label),
      selected: active,
      selectedColor: AppColors.primary,
      backgroundColor: AppColors.surfaceContainerLowest,
      side: BorderSide(
        color: active ? AppColors.primary : AppColors.outlineVariant,
      ),
      labelStyle: AppTextStyles.labelMd(
        color: active ? AppColors.onPrimary : AppColors.onSurface,
      ),
      onSelected: (_) => setState(() => _statusFilter = value),
    );
  }

  Widget _buildDesktopTable(List<Product> items) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(28, 0, 28, 28),
      child: SectionCard(
        padding: EdgeInsets.zero,
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: const BoxDecoration(
                color: AppColors.surfaceContainerLow,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(AppRadius.md),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    flex: 4,
                    child: Text('Barang', style: AppTextStyles.labelSm()),
                  ),
                  Expanded(
                    flex: 2,
                    child: Text('SKU', style: AppTextStyles.labelSm()),
                  ),
                  Expanded(
                    flex: 2,
                    child: Text('Kategori', style: AppTextStyles.labelSm()),
                  ),
                  Expanded(
                    flex: 1,
                    child: Text('Stok', style: AppTextStyles.labelSm()),
                  ),
                  Expanded(
                    flex: 2,
                    child: Text('Harga/Hari', style: AppTextStyles.labelSm()),
                  ),
                  Expanded(
                    flex: 2,
                    child: Text('Status', style: AppTextStyles.labelSm()),
                  ),
                  SizedBox(
                    width: 88,
                    child: Text(
                      'Aksi',
                      textAlign: TextAlign.right,
                      style: AppTextStyles.labelSm(),
                    ),
                  ),
                ],
              ),
            ),
            const Divider(),
            for (final p in items) ...[
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: Row(
                  children: [
                    Expanded(
                      flex: 4,
                      child: Row(
                        children: [
                          SizedBox(
                            width: 44,
                            height: 44,
                            child: ProductImageView(
                              imageAsset: p.imageAsset,
                              customBase64: p.customImageBase64,
                              borderRadius: AppRadius.sm,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              p.name,
                              style: AppTextStyles.titleSm(),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text(p.sku, style: AppTextStyles.bodySm()),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text(p.category, style: AppTextStyles.bodyMd()),
                    ),
                    Expanded(
                      flex: 1,
                      child: Text(
                        '${p.availableStock} / ${p.totalStock}',
                        style: AppTextStyles.priceSm(),
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text(
                        AppFormatters.rupiah(p.pricePerDay),
                        style: AppTextStyles.priceSm(),
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: AppStatusBadge.forProductStatus(p.status),
                      ),
                    ),
                    SizedBox(
                      width: 88,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          IconButton(
                            tooltip: 'Edit',
                            icon: const Icon(Icons.edit_outlined, size: 19),
                            onPressed: () =>
                                context.push('/admin/barang/edit/${p.id}'),
                          ),
                          IconButton(
                            tooltip: 'Hapus',
                            icon: const Icon(
                              Icons.delete_outline,
                              size: 19,
                              color: AppColors.error,
                            ),
                            onPressed: () => _confirmDelete(p),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildMobileList(List<Product> items) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.pageMargin,
        0,
        AppSpacing.pageMargin,
        AppSpacing.xl,
      ),
      itemCount: items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, i) {
        final p = items[i];
        return SectionCard(
          onTap: () => context.push('/admin/barang/edit/${p.id}'),
          child: Row(
            children: [
              SizedBox(
                width: 60,
                height: 60,
                child: ProductImageView(
                  imageAsset: p.imageAsset,
                  customBase64: p.customImageBase64,
                  borderRadius: AppRadius.sm,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            p.name,
                            style: AppTextStyles.titleSm(),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        AppStatusBadge.forProductStatus(p.status),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Stok: ${p.availableStock}/${p.totalStock} • ${AppFormatters.rupiah(p.pricePerDay)}/hr',
                      style: AppTextStyles.bodySm(),
                    ),
                    Text(
                      '${p.sku} • ${p.category}',
                      style: AppTextStyles.bodySm(),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline, color: AppColors.error),
                onPressed: () => _confirmDelete(p),
              ),
            ],
          ),
        );
      },
    );
  }
}
