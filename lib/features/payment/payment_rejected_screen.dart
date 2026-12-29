import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/formatters.dart';
import '../../shared/providers/app_providers.dart';
import '../../shared/widgets/app_buttons.dart';
import '../../shared/widgets/app_shell.dart';
import '../../shared/widgets/section_card.dart';

class PaymentRejectedScreen extends ConsumerWidget {
  const PaymentRejectedScreen({super.key, required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(appStateProvider);
    final order = state.findOrder(orderId) ??
        (state.orders.isNotEmpty ? state.orders.first : null);

    if (order == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Bukti Pembayaran Ditolak')),
        body: const Center(child: Text('Pesanan tidak ditemukan.')),
      );
    }

    final reason = order.rejectionReason ??
        'Nominal transfer pada foto tidak terbaca dan tanggal transaksi terpotong. Pastikan nominal ${AppFormatters.rupiah(order.totalAmount)} terlihat jelas.';

    return CustomerShellScaffold(
      currentIndex: -1,
      showBottomNavOnMobile: false,
      mobileAppBar: AppBar(title: const Text('Bukti Pembayaran Ditolak')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.pageMargin),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Column(
              children: [
                const SizedBox(height: 12),
                Container(
                  width: 68,
                  height: 68,
                  decoration: BoxDecoration(
                    color: AppColors.errorSurface,
                    borderRadius: BorderRadius.circular(AppRadius.full),
                  ),
                  child: const Icon(
                    Icons.cancel_outlined,
                    size: 36,
                    color: AppColors.error,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Bukti pembayaran ditolak',
                  style: AppTextStyles.headlineSm(),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 6),
                Text(
                  'Admin belum dapat memverifikasi pembayaran Anda. Silakan unggah ulang foto bukti yang jelas.',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodyMd(color: AppColors.onSurfaceVariant),
                ),
                const SizedBox(height: 18),
                SectionCard(
                  color: AppColors.errorSurface,
                  borderColor: AppColors.error.withValues(alpha: 0.4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.warning_amber_rounded,
                            size: 18,
                            color: AppColors.error,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Catatan admin',
                            style: AppTextStyles.titleSm(
                              color: AppColors.error,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        reason,
                        style: AppTextStyles.bodyMd(color: AppColors.onSurface),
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
                      _row('Metode', order.paymentMethod.label),
                      const Divider(height: 18),
                      _row(
                        'Total tagihan',
                        AppFormatters.rupiah(order.totalAmount),
                        isPrice: true,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                AppPrimaryButton(
                  label: 'Upload Ulang',
                  icon: Icons.upload_file_outlined,
                  onPressed: () =>
                      context.push('/pembayaran/upload/${order.id}'),
                ),
                const SizedBox(height: 10),
                AppSecondaryButton(
                  label: 'Ubah Metode Pembayaran',
                  onPressed: () => context.push(
                    '/pembayaran/metode?orderId=${order.id}',
                  ),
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
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppTextStyles.bodyMd(color: AppColors.onSurfaceVariant)),
        Text(
          value,
          style: isPrice ? AppTextStyles.priceMd() : AppTextStyles.titleSm(),
        ),
      ],
    );
  }
}
