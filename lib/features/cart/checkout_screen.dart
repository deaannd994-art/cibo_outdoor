import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/responsive.dart';
import '../../shared/providers/app_providers.dart';
import '../../shared/widgets/app_buttons.dart';
import '../../shared/widgets/app_shell.dart';
import '../../shared/widgets/app_status_badge.dart';
import '../../shared/widgets/section_card.dart';

/// Halaman Checkout adaptif (`checkout` & `checkout_desktop`).
class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key});

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  final _noteCtrl = TextEditingController(
    text: 'Mohon siapkan gas kaleng tambahan 2 buah jika tersedia.',
  );

  @override
  void dispose() {
    _noteCtrl.dispose();
    super.dispose();
  }

  void _proceedToPayment() {
    final encodedNote = Uri.encodeComponent(_noteCtrl.text.trim());
    context.push('/pembayaran/metode?catatan=$encodedNote');
  }

  void _showMapsDialog() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Peta Lokasi Toko', style: AppTextStyles.titleLg()),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 140,
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppColors.primaryContainer.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(color: AppColors.outlineVariant),
              ),
              child: const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.location_on,
                      size: 36,
                      color: AppColors.primary,
                    ),
                    SizedBox(height: 6),
                    Text('Basecamp Cibo Outdoor • Kuningan'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(AppConstants.storeAddress, style: AppTextStyles.bodyMd()),
            const SizedBox(height: 4),
            Text(AppConstants.storeHours, style: AppTextStyles.bodySm()),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(appStateProvider);
    final isDesktop = AppResponsive.isDesktop(context);

    if (state.cart.isEmpty) {
      return CustomerShellScaffold(
        currentIndex: -1,
        showBottomNavOnMobile: false,
        mobileAppBar: AppBar(title: const Text('Ringkasan Sewa')),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Tidak ada item untuk checkout',
                  style: AppTextStyles.titleLg()),
              const SizedBox(height: 12),
              AppPrimaryButton(
                label: 'Kembali ke Katalog',
                fullWidth: false,
                onPressed: () => context.go('/katalog'),
              ),
            ],
          ),
        ),
      );
    }

    return CustomerShellScaffold(
      currentIndex: -1,
      showBottomNavOnMobile: false,
      mobileAppBar: AppBar(title: const Text('Ringkasan Sewa')),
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
                          Text('Total bayar', style: AppTextStyles.bodySm()),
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
                        label: 'Pilih Pembayaran',
                        onPressed: _proceedToPayment,
                      ),
                    ),
                  ],
                ),
              ),
            ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal:
              isDesktop ? AppSpacing.desktopPageMargin : AppSpacing.pageMargin,
          vertical: AppSpacing.lg,
        ),
        child: isDesktop
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Checkout Sewa', style: AppTextStyles.headlineMd()),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 7,
                        child: _buildLeftDetails(state),
                      ),
                      const SizedBox(width: AppSpacing.lg),
                      Expanded(
                        flex: 5,
                        child: _buildOrderSummaryCard(state, showCta: true),
                      ),
                    ],
                  ),
                ],
              )
            : Column(
                children: [
                  _buildLeftDetails(state),
                  const SizedBox(height: AppSpacing.md),
                  _buildOrderSummaryCard(state, showCta: false),
                  const SizedBox(height: 24),
                ],
              ),
      ),
    );
  }

  Widget _buildLeftDetails(AppState state) {
    return Column(
      children: [
        // Jadwal Pengambilan & Pengembalian
        SectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Jadwal Pengambilan & Pengembalian',
                    style: AppTextStyles.titleSm(),
                  ),
                  AppStatusBadge(
                    label: '${state.rentalDays} Hari',
                    tone: BadgeTone.success,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        border: Border.all(color: AppColors.outlineVariant),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Ambil Alat', style: AppTextStyles.bodySm()),
                          const SizedBox(height: 4),
                          Text(
                            '${AppFormatters.dateWithDay(state.rentalStartDate)} • 07.00 WIB',
                            style: AppTextStyles.labelMd(),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        border: Border.all(color: AppColors.outlineVariant),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Kembali Alat', style: AppTextStyles.bodySm()),
                          const SizedBox(height: 4),
                          Text(
                            '${AppFormatters.dateWithDay(state.rentalEndDate)} • 20.00 WIB',
                            style: AppTextStyles.labelMd(),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Pengambilan di Toko
        SectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Pengambilan di Toko', style: AppTextStyles.titleSm()),
                  const AppStatusBadge(
                    label: 'Ambil Langsung',
                    tone: BadgeTone.success,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(color: AppColors.outlineVariant),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.storefront_outlined,
                      color: AppColors.primary,
                      size: 22,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AppConstants.appName,
                            style: AppTextStyles.titleSm(),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            AppConstants.storeAddress,
                            style: AppTextStyles.bodySm(),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            AppConstants.storeHours,
                            style: AppTextStyles.bodySm(
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton.icon(
                      onPressed: _showMapsDialog,
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 36),
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                      ),
                      icon: const Icon(Icons.location_on_outlined, size: 16),
                      label: const Text('Lihat di Maps'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Aturan Identitas
        SectionCard(
          color: AppColors.surfaceContainerLow,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.badge_outlined,
                color: AppColors.primary,
                size: 22,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  AppConstants.storePickupRule,
                  style: AppTextStyles.bodySm(color: AppColors.onSurface),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Catatan untuk Petugas
        SectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Catatan untuk Petugas (opsional)',
                style: AppTextStyles.titleSm(),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _noteCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  hintText:
                      'Contoh: Mohon siapkan gas kaleng tambahan 2 buah jika tersedia.',
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildOrderSummaryCard(AppState state, {required bool showCta}) {
    return SectionCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Ringkasan Pesanan', style: AppTextStyles.titleMd()),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(),
          ),
          for (final item in state.cart) ...[
            Builder(
              builder: (context) {
                final p = state.findProduct(item.productId);
                if (p == null) return const SizedBox.shrink();
                final lineTotal =
                    p.pricePerDay * item.quantity * state.rentalDays;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${item.quantity}× ${p.name}',
                              style: AppTextStyles.titleSm(),
                            ),
                            Text(
                              '${AppFormatters.rupiah(p.pricePerDay)} × ${item.quantity} × ${state.rentalDays} hari',
                              style: AppTextStyles.bodySm(),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        AppFormatters.rupiah(lineTotal),
                        style: AppTextStyles.priceSm(),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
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
                      'Subtotal sewa (${state.rentalDays} hari)',
                      style: AppTextStyles.bodyMd(
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      AppFormatters.rupiah(state.cartSubtotal),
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
                      style: AppTextStyles.bodyMd(
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      AppFormatters.rupiah(state.cartDeposit),
                      style: AppTextStyles.priceSm(),
                    ),
                  ],
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 10),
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
              ],
            ),
          ),
          if (showCta) ...[
            const SizedBox(height: 18),
            AppPrimaryButton(
              label: 'Pilih Metode Pembayaran',
              onPressed: _proceedToPayment,
            ),
          ],
        ],
      ),
    );
  }
}
