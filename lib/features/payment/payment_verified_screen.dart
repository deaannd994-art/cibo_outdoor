import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/formatters.dart';
import '../../shared/providers/app_providers.dart';
import '../../shared/widgets/app_buttons.dart';
import '../../shared/widgets/app_shell.dart';
import '../../shared/widgets/app_status_badge.dart';
import '../../shared/widgets/qris_widget.dart';
import '../../shared/widgets/section_card.dart';

class PaymentVerifiedScreen extends ConsumerWidget {
  const PaymentVerifiedScreen({super.key, required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(appStateProvider);
    final order = state.findOrder(orderId) ??
        (state.orders.isNotEmpty ? state.orders.first : null);

    if (order == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Pembayaran Diverifikasi')),
        body: const Center(child: Text('Pesanan tidak ditemukan.')),
      );
    }

    return CustomerShellScaffold(
      currentIndex: -1,
      showBottomNavOnMobile: false,
      mobileAppBar: AppBar(title: const Text('Pembayaran Diverifikasi')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.pageMargin),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Column(
              children: [
                const SizedBox(height: 8),
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: AppColors.primaryContainer,
                    borderRadius: BorderRadius.circular(AppRadius.full),
                  ),
                  child: const Icon(
                    Icons.check_circle,
                    size: 36,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Pembayaran diverifikasi',
                  style: AppTextStyles.headlineSm(),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 6),
                Text(
                  'Bukti transfer sudah dikonfirmasi admin. Tunjukkan kode ambil saat datang ke toko.',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodyMd(color: AppColors.onSurfaceVariant),
                ),
                const SizedBox(height: 18),
                SectionCard(
                  color: AppColors.surfaceContainerLow,
                  child: Column(
                    children: [
                      Text('Kode ambil di toko', style: AppTextStyles.bodySm()),
                      const SizedBox(height: 4),
                      Text(
                        order.pickupCode,
                        style: AppTextStyles.headlineMd(
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: 14),
                      QrisVisualWidget(seed: order.pickupCode, size: 150),
                      const SizedBox(height: 12),
                      const AppStatusBadge(
                        label: 'Bawa identitas asli',
                        tone: BadgeTone.primary,
                        icon: Icons.badge_outlined,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                SectionCard(
                  child: Column(
                    children: [
                      _row('Kode pesanan', order.id),
                      const Divider(height: 18),
                      _row(
                        'Tanggal ambil',
                        '${AppFormatters.dateShort(order.startDate)} • ${order.pickupScheduleTime}',
                      ),
                      const Divider(height: 18),
                      _row('Alamat toko', AppConstants.storeAddress),
                      const Divider(height: 18),
                      _row(
                        'Durasi sewa',
                        '${AppFormatters.dateRange(order.startDate, order.endDate)} (${order.rentalDays} hari)',
                      ),
                      const Divider(height: 18),
                      _row(
                        'Total dibayar',
                        AppFormatters.rupiah(order.totalAmount),
                        isPrice: true,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                AppPrimaryButton(
                  label: 'Lihat Pesanan',
                  onPressed: () => context.go('/pesanan/${order.id}'),
                ),
                const SizedBox(height: 10),
                AppSecondaryButton(
                  label: 'Kembali ke Beranda',
                  onPressed: () => context.go('/beranda'),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _row(String label, String value, {bool isPrice = false}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 118,
          child: Text(
            label,
            style: AppTextStyles.bodySm(),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: isPrice ? AppTextStyles.priceMd() : AppTextStyles.labelMd(),
          ),
        ),
      ],
    );
  }
}
