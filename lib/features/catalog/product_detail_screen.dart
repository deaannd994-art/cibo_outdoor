import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_constants.dart';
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

/// Halaman Detail Produk adaptif (`detail_produk` & `detail_produk_desktop`).
class ProductDetailScreen extends ConsumerStatefulWidget {
  const ProductDetailScreen({super.key, required this.productId});

  final String productId;

  @override
  ConsumerState<ProductDetailScreen> createState() =>
      _ProductDetailScreenState();
}

class _ProductDetailScreenState extends ConsumerState<ProductDetailScreen> {
  int _quantity = 1;

  Future<void> _pickDate({required bool isStart}) async {
    final state = ref.read(appStateProvider);
    final picked = await showDatePicker(
      context: context,
      initialDate: isStart ? state.rentalStartDate : state.rentalEndDate,
      firstDate: DateTime(2025, 1, 1),
      lastDate: DateTime(2028, 12, 31),
    );
    if (picked == null) return;
    if (isStart) {
      final end = state.rentalEndDate.isBefore(picked)
          ? picked.add(const Duration(days: 2))
          : state.rentalEndDate;
      ref.read(appStateProvider.notifier).updateRentalDates(picked, end);
    } else {
      final start = picked.isBefore(state.rentalStartDate)
          ? picked
          : state.rentalStartDate;
      ref.read(appStateProvider.notifier).updateRentalDates(start, picked);
    }
  }

  void _addToCart(Product product) {
    ref
        .read(appStateProvider.notifier)
        .addToCart(product.id, quantity: _quantity);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$_quantity× ${product.name} ditambahkan ke keranjang.'),
        action: SnackBarAction(
          label: 'Lihat Keranjang',
          textColor: AppColors.primaryContainer,
          onPressed: () => context.push('/keranjang'),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(appStateProvider);
    final product = state.findProduct(widget.productId) ??
        (state.products.isNotEmpty ? state.products.first : null);
    final isDesktop = AppResponsive.isDesktop(context);

    if (product == null) {
      return CustomerShellScaffold(
        currentIndex: 1,
        showBottomNavOnMobile: false,
        mobileAppBar: AppBar(title: const Text('Detail Alat')),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Produk tidak ditemukan', style: AppTextStyles.titleLg()),
              const SizedBox(height: 12),
              AppSecondaryButton(
                label: 'Kembali ke Katalog',
                fullWidth: false,
                onPressed: () => context.go('/katalog'),
              ),
            ],
          ),
        ),
      );
    }

    final maxStock = product.availableStock > 0 ? product.availableStock : 1;
    if (_quantity > maxStock) _quantity = maxStock;
    final estimate = product.pricePerDay * _quantity * state.rentalDays;

    return CustomerShellScaffold(
      currentIndex: 1,
      showBottomNavOnMobile: false,
      mobileAppBar: AppBar(
        title: const Text('Detail Alat'),
        actions: [
          IconButton(
            icon: Badge(
              isLabelVisible: state.cartUnitCount > 0,
              backgroundColor: AppColors.action,
              label: Text('${state.cartUnitCount}'),
              child: const Icon(Icons.shopping_bag_outlined),
            ),
            onPressed: () => context.push('/keranjang'),
          ),
          const SizedBox(width: 4),
        ],
      ),
      bottomSheet: isDesktop
          ? null
          : Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              decoration: const BoxDecoration(
                color: AppColors.surfaceContainerLowest,
                border: Border(top: BorderSide(color: AppColors.outlineVariant)),
              ),
              child: SafeArea(
                top: false,
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Estimasi ${state.rentalDays} hari ($_quantity unit)',
                            style: AppTextStyles.bodySm(),
                          ),
                          Text(
                            AppFormatters.rupiah(estimate),
                            style: AppTextStyles.priceLg(),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: AppPrimaryButton(
                        label: 'Tambah ke Keranjang',
                        onPressed: product.availableStock > 0
                            ? () => _addToCart(product)
                            : null,
                      ),
                    ),
                  ],
                ),
              ),
            ),
      body: isDesktop
          ? _buildDesktopLayout(product, state, estimate)
          : _buildMobileLayout(product, state, estimate),
    );
  }

  Widget _buildDesktopLayout(
    Product product,
    AppState state,
    int estimate,
  ) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.desktopPageMargin,
        vertical: AppSpacing.lg,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Breadcrumb
          Row(
            children: [
              InkWell(
                onTap: () => context.go('/katalog'),
                child: Text(
                  'Katalog',
                  style: AppTextStyles.bodySm(color: AppColors.primary),
                ),
              ),
              Text('  /  ', style: AppTextStyles.bodySm()),
              InkWell(
                onTap: () => context.go(
                  '/katalog?kategori=${Uri.encodeComponent(product.category)}',
                ),
                child: Text(
                  product.category,
                  style: AppTextStyles.bodySm(color: AppColors.primary),
                ),
              ),
              Text('  /  ', style: AppTextStyles.bodySm()),
              Text(
                product.name,
                style: AppTextStyles.bodySm(color: AppColors.onSurface),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Kiri: Foto & Spesifikasi
              Expanded(
                flex: 7,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AspectRatio(
                      aspectRatio: 16 / 10,
                      child: ProductImageView(
                        imageAsset: product.imageAsset,
                        customBase64: product.customImageBase64,
                        borderRadius: AppRadius.md,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    _buildSpecsCard(product),
                    const SizedBox(height: AppSpacing.md),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: _buildConditionCard(product)),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(child: _buildRulesCard(product)),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.lg),

              // Kanan: Booking Card
              Expanded(
                flex: 5,
                child: SectionCard(
                  padding: const EdgeInsets.all(22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          AppStatusBadge(
                            label: product.availableStock > 0
                                ? 'Tersedia ${product.availableStock} unit'
                                : 'Stok habis',
                            tone: product.availableStock > 0
                                ? BadgeTone.success
                                : BadgeTone.error,
                          ),
                          Text(
                            AppConstants.appName,
                            style: AppTextStyles.bodySm(),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(product.name, style: AppTextStyles.headlineMd()),
                      const SizedBox(height: 4),
                      Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: AppFormatters.rupiah(product.pricePerDay),
                              style: AppTextStyles.priceLg(),
                            ),
                            TextSpan(
                              text: ' / hari',
                              style: AppTextStyles.bodyMd(
                                color: AppColors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        child: Divider(),
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: _DatePickTile(
                              label: 'Tanggal Ambil',
                              value: AppFormatters.dateShort(
                                state.rentalStartDate,
                              ),
                              onTap: () => _pickDate(isStart: true),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _DatePickTile(
                              label: 'Tanggal Kembali',
                              value: AppFormatters.dateShort(
                                state.rentalEndDate,
                              ),
                              onTap: () => _pickDate(isStart: false),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Jumlah Unit', style: AppTextStyles.titleSm()),
                          _buildStepper(product),
                        ],
                      ),
                      const SizedBox(height: 18),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          border: Border.all(color: AppColors.outlineVariant),
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  '$_quantity unit × ${state.rentalDays} hari',
                                  style: AppTextStyles.bodyMd(),
                                ),
                                Text(
                                  AppFormatters.rupiah(estimate),
                                  style: AppTextStyles.priceSm(),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Deposit jaminan (dikembalikan)',
                                  style: AppTextStyles.bodySm(),
                                ),
                                Text(
                                  AppFormatters.rupiah(
                                    AppConstants.defaultDeposit,
                                  ),
                                  style: AppTextStyles.bodySm(
                                    color: AppColors.onSurface,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      AppPrimaryButton(
                        label: 'Tambah ke Keranjang',
                        onPressed: product.availableStock > 0
                            ? () => _addToCart(product)
                            : null,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMobileLayout(
    Product product,
    AppState state,
    int estimate,
  ) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.pageMargin),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 4 / 3,
            child: ProductImageView(
              imageAsset: product.imageAsset,
              customBase64: product.customImageBase64,
              borderRadius: AppRadius.md,
            ),
          ),
          const SizedBox(height: 16),
          Text(product.name, style: AppTextStyles.headlineSm()),
          const SizedBox(height: 4),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: AppFormatters.rupiah(product.pricePerDay),
                  style: AppTextStyles.priceLg(),
                ),
                TextSpan(
                  text: ' / hari',
                  style: AppTextStyles.bodyMd(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.primaryContainer,
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.check_circle,
                  size: 16,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    'Tersedia ${product.availableStock} unit untuk ${AppFormatters.dateRange(state.rentalStartDate, state.rentalEndDate)}',
                    style: AppTextStyles.labelSm(
                      color: AppColors.onPrimaryContainer,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SectionCard(
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _DatePickTile(
                        label: 'Tanggal Ambil',
                        value: AppFormatters.dateShort(state.rentalStartDate),
                        onTap: () => _pickDate(isStart: true),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _DatePickTile(
                        label: 'Tanggal Kembali',
                        value: AppFormatters.dateShort(state.rentalEndDate),
                        onTap: () => _pickDate(isStart: false),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Jumlah Unit', style: AppTextStyles.titleSm()),
                    _buildStepper(product),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          _buildSpecsCard(product),
          const SizedBox(height: 14),
          _buildConditionCard(product),
          const SizedBox(height: 14),
          _buildRulesCard(product),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildStepper(Product product) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
            padding: EdgeInsets.zero,
            icon: const Icon(Icons.remove, size: 18),
            onPressed:
                _quantity > 1 ? () => setState(() => _quantity--) : null,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Text('$_quantity', style: AppTextStyles.priceSm()),
          ),
          IconButton(
            constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
            padding: EdgeInsets.zero,
            icon: const Icon(Icons.add, size: 18),
            onPressed: _quantity < product.availableStock
                ? () => setState(() => _quantity++)
                : null,
          ),
        ],
      ),
    );
  }

  Widget _buildSpecsCard(Product product) {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Spesifikasi Teknis', style: AppTextStyles.titleMd()),
          const SizedBox(height: 12),
          _SpecRow('Kapasitas', product.capacityLabel),
          const Divider(height: 20),
          _SpecRow('Material / Lapisan', product.materialSpec),
          const Divider(height: 20),
          _SpecRow('Rangka & Kelengkapan', product.frameSpec),
          const Divider(height: 20),
          _SpecRow('Berat Kemas', '${product.weight} (${product.packSize})'),
        ],
      ),
    );
  }

  Widget _buildConditionCard(Product product) {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Catatan Kondisi Toko', style: AppTextStyles.titleSm()),
          const SizedBox(height: 8),
          Text(
            product.conditionNote,
            style: AppTextStyles.bodyMd(color: AppColors.onSurfaceVariant),
          ),
        ],
      ),
    );
  }

  Widget _buildRulesCard(Product product) {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Aturan Sewa & Denda', style: AppTextStyles.titleSm()),
          const SizedBox(height: 8),
          Text(
            '${AppConstants.storePickupRule} Denda telat ${AppFormatters.rupiah(product.pricePerDay)}/hari.',
            style: AppTextStyles.bodyMd(color: AppColors.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _SpecRow extends StatelessWidget {
  const _SpecRow(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 140,
          child: Text(label, style: AppTextStyles.bodySm()),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            value,
            style: AppTextStyles.labelMd(),
          ),
        ),
      ],
    );
  }
}

class _DatePickTile extends StatelessWidget {
  const _DatePickTile({
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.labelSm()),
        const SizedBox(height: 6),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(color: AppColors.outlineVariant),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.titleSm(),
                  ),
                ),
                const Icon(
                  Icons.calendar_today_outlined,
                  size: 15,
                  color: AppColors.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
