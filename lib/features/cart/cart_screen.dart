import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/responsive.dart';
import '../../shared/providers/app_providers.dart';
import '../../shared/widgets/app_buttons.dart';
import '../../shared/widgets/app_shell.dart';
import '../../shared/widgets/product_card.dart';
import '../../shared/widgets/section_card.dart';

class CartScreen extends ConsumerWidget {
  const CartScreen({super.key});

  Future<void> _changeDateRange(BuildContext context, WidgetRef ref) async {
    final state = ref.read(appStateProvider);
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2025, 1, 1),
      lastDate: DateTime(2028, 12, 31),
      initialDateRange: DateTimeRange(
        start: state.rentalStartDate,
        end: state.rentalEndDate,
      ),
      helpText: 'Pilih Tanggal Sewa',
    );
    if (range != null) {
      ref
          .read(appStateProvider.notifier)
          .updateRentalDates(range.start, range.end);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(appStateProvider);
    final isDesktop = AppResponsive.isDesktop(context);

    return CustomerShellScaffold(
      currentIndex: -1,
      showBottomNavOnMobile: false,
      mobileAppBar: AppBar(
        title: const Text('Keranjang Sewa'),
        actions: [
          if (state.cart.isNotEmpty)
            TextButton(
              onPressed: () => ref.read(appStateProvider.notifier).clearCart(),
              child: Text(
                'Kosongkan',
                style: AppTextStyles.labelMd(color: AppColors.error),
              ),
            ),
        ],
      ),
      bottomSheet: (state.cart.isEmpty || isDesktop)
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
                            'Total (${state.rentalDays} hari + deposit)',
                            style: AppTextStyles.bodySm(),
                          ),
                          Text(
                            AppFormatters.rupiah(state.cartTotal),
                            style: AppTextStyles.priceLg(),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: AppPrimaryButton(
                        label: 'Lanjut ke Checkout',
                        onPressed: () => context.push('/checkout'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
      body: state.cart.isEmpty
          ? _buildEmptyCart(context)
          : SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: isDesktop
                    ? AppSpacing.desktopPageMargin
                    : AppSpacing.pageMargin,
                vertical: AppSpacing.lg,
              ),
              child: isDesktop
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Keranjang Sewa',
                              style: AppTextStyles.headlineMd(),
                            ),
                            TextButton.icon(
                              onPressed: () => ref
                                  .read(appStateProvider.notifier)
                                  .clearCart(),
                              icon: const Icon(
                                Icons.delete_outline,
                                size: 18,
                                color: AppColors.error,
                              ),
                              label: Text(
                                'Kosongkan Keranjang',
                                style: AppTextStyles.labelMd(
                                  color: AppColors.error,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 7,
                              child: _buildItemsColumn(context, ref, state),
                            ),
                            const SizedBox(width: AppSpacing.lg),
                            Expanded(
                              flex: 4,
                              child: _buildSummaryCard(context, state, true),
                            ),
                          ],
                        ),
                      ],
                    )
                  : Column(
                      children: [
                        _buildItemsColumn(context, ref, state),
                        const SizedBox(height: AppSpacing.md),
                        _buildSummaryCard(context, state, false),
                        const SizedBox(height: 24),
                      ],
                    ),
            ),
    );
  }

  Widget _buildEmptyCart(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(AppRadius.full),
                  border: Border.all(color: AppColors.outlineVariant),
                ),
                child: const Icon(
                  Icons.shopping_bag_outlined,
                  size: 32,
                  color: AppColors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              Text('Keranjang masih kosong', style: AppTextStyles.titleLg()),
              const SizedBox(height: 8),
              Text(
                'Pilih tenda, carrier, atau perlengkapan masak dari katalog Cibo Outdoor.',
                textAlign: TextAlign.center,
                style: AppTextStyles.bodyMd(color: AppColors.onSurfaceVariant),
              ),
              const SizedBox(height: 20),
              AppPrimaryButton(
                label: 'Jelajahi Katalog',
                onPressed: () => context.go('/katalog'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildItemsColumn(
    BuildContext context,
    WidgetRef ref,
    AppState state,
  ) {
    return Column(
      children: [
        SectionCard(
          color: AppColors.surfaceContainerLow,
          child: Row(
            children: [
              const Icon(
                Icons.date_range_outlined,
                color: AppColors.primary,
                size: 20,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Durasi sewa', style: AppTextStyles.bodySm()),
                    Text(
                      '${AppFormatters.dateRange(state.rentalStartDate, state.rentalEndDate)} (${state.rentalDays} hari)',
                      style: AppTextStyles.titleSm(),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: () => _changeDateRange(context, ref),
                child: Text(
                  'Ubah',
                  style: AppTextStyles.labelMd(color: AppColors.primary),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        for (final item in state.cart) ...[
          Builder(
            builder: (context) {
              final product = state.findProduct(item.productId);
              if (product == null) return const SizedBox.shrink();
              final lineSubtotal =
                  product.pricePerDay * item.quantity * state.rentalDays;
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: SectionCard(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 76,
                        height: 76,
                        child: ProductImageView(
                          imageAsset: product.imageAsset,
                          customBase64: product.customImageBase64,
                          borderRadius: AppRadius.sm,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Text(
                                    product.name,
                                    style: AppTextStyles.titleSm(),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                IconButton(
                                  constraints: const BoxConstraints(),
                                  padding: const EdgeInsets.all(4),
                                  icon: const Icon(
                                    Icons.delete_outline,
                                    size: 18,
                                    color: AppColors.onSurfaceVariant,
                                  ),
                                  onPressed: () => ref
                                      .read(appStateProvider.notifier)
                                      .removeFromCart(product.id),
                                ),
                              ],
                            ),
                            Text(
                              '${AppFormatters.rupiah(product.pricePerDay)} / hari',
                              style: AppTextStyles.bodySm(),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Container(
                                  decoration: BoxDecoration(
                                    borderRadius:
                                        BorderRadius.circular(AppRadius.sm),
                                    border: Border.all(
                                      color: AppColors.outlineVariant,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      InkWell(
                                        onTap: () => ref
                                            .read(appStateProvider.notifier)
                                            .updateCartQuantity(product.id, -1),
                                        child: const Padding(
                                          padding: EdgeInsets.all(6),
                                          child: Icon(Icons.remove, size: 16),
                                        ),
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                        ),
                                        child: Text(
                                          '${item.quantity}',
                                          style: AppTextStyles.priceSm(),
                                        ),
                                      ),
                                      InkWell(
                                        onTap: () => ref
                                            .read(appStateProvider.notifier)
                                            .updateCartQuantity(product.id, 1),
                                        child: const Padding(
                                          padding: EdgeInsets.all(6),
                                          child: Icon(Icons.add, size: 16),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Text(
                                  AppFormatters.rupiah(lineSubtotal),
                                  style: AppTextStyles.priceMd(),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ],
    );
  }

  Widget _buildSummaryCard(
    BuildContext context,
    AppState state,
    bool showButton,
  ) {
    return SectionCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Rincian Biaya', style: AppTextStyles.titleMd()),
          const SizedBox(height: 14),
          _SummaryRow(
            'Tarif harian (${state.cartUnitCount} unit)',
            '${AppFormatters.rupiah(state.cartDailyRate)} / hari',
          ),
          const SizedBox(height: 8),
          _SummaryRow('Durasi sewa', '${state.rentalDays} hari'),
          const SizedBox(height: 8),
          _SummaryRow('Subtotal sewa', AppFormatters.rupiah(state.cartSubtotal)),
          const SizedBox(height: 8),
          _SummaryRow(
            'Deposit jaminan (dikembalikan)',
            AppFormatters.rupiah(state.cartDeposit),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Total Pembayaran', style: AppTextStyles.titleSm()),
              Text(
                AppFormatters.rupiah(state.cartTotal),
                style: AppTextStyles.priceLg(),
              ),
            ],
          ),
          if (showButton) ...[
            const SizedBox(height: 18),
            AppPrimaryButton(
              label: 'Lanjut ke Checkout',
              onPressed: () => context.push('/checkout'),
            ),
          ],
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Text(
            label,
            style: AppTextStyles.bodyMd(color: AppColors.onSurfaceVariant),
          ),
        ),
        const SizedBox(width: 8),
        Text(value, style: AppTextStyles.priceSm()),
      ],
    );
  }
}
