import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/formatters.dart';
import '../../shared/models/rental_order.dart';
import '../../shared/providers/app_providers.dart';
import '../../shared/widgets/app_buttons.dart';
import '../../shared/widgets/app_shell.dart';
import '../../shared/widgets/app_status_badge.dart';
import '../../shared/widgets/section_card.dart';

class PaymentBriScreen extends ConsumerWidget {
  const PaymentBriScreen({super.key, required this.orderId});

  final String orderId;

  void _copy(BuildContext context, String value, String label) {
    Clipboard.setData(ClipboardData(text: value));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$label disalin ke papan klip.')),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(appStateProvider);
    final order = state.findOrder(orderId) ??
        (state.orders.isNotEmpty ? state.orders.first : null);

    if (order == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Transfer Bank BRI')),
        body: const Center(child: Text('Pesanan tidak ditemukan.')),
      );
    }

    return CustomerShellScaffold(
      currentIndex: -1,
      showBottomNavOnMobile: false,
      mobileAppBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Transfer Bank BRI', style: AppTextStyles.titleMd()),
            Text(order.id, style: AppTextStyles.bodySm()),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.pageMargin),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SectionCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: AppColors.primaryContainer,
                                  borderRadius:
                                      BorderRadius.circular(AppRadius.md),
                                ),
                                child: const Icon(
                                  Icons.account_balance_outlined,
                                  color: AppColors.primary,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Bank BRI',
                                    style: AppTextStyles.titleSm(),
                                  ),
                                  Text(
                                    AppConstants.bankAccountHolder,
                                    style: AppTextStyles.bodySm(),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const AppStatusBadge(
                            label: 'Transfer Manual',
                            tone: BadgeTone.neutral,
                          ),
                        ],
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 14),
                        child: Divider(),
                      ),
                      Text(
                        'Nomor rekening BRI',
                        style: AppTextStyles.bodySm(),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              AppConstants.bankAccountNumber,
                              style: AppTextStyles.priceLg(),
                            ),
                          ),
                          OutlinedButton.icon(
                            onPressed: () => _copy(
                              context,
                              AppConstants.bankAccountNumber,
                              'Nomor rekening BRI',
                            ),
                            icon: const Icon(Icons.content_copy, size: 16),
                            label: const Text('Salin'),
                          ),
                        ],
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 14),
                        child: Divider(),
                      ),
                      Text('Total transfer', style: AppTextStyles.bodySm()),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              AppFormatters.rupiah(order.totalAmount),
                              style: AppTextStyles.priceLg(
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                          OutlinedButton.icon(
                            onPressed: () => _copy(
                              context,
                              order.totalAmount.toString(),
                              'Nominal transfer',
                            ),
                            icon: const Icon(Icons.content_copy, size: 16),
                            label: const Text('Salin'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                SectionCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Cara transfer via BRImo / ATM',
                        style: AppTextStyles.titleSm(),
                      ),
                      const SizedBox(height: 10),
                      _instruction(
                        '1',
                        'Buka aplikasi BRImo atau kunjungi ATM BRI terdekat, lalu pilih menu Transfer.',
                      ),
                      const SizedBox(height: 8),
                      _instruction(
                        '2',
                        'Masukkan nomor rekening ${AppConstants.bankAccountNumber} (${AppConstants.bankAccountHolder}).',
                      ),
                      const SizedBox(height: 8),
                      _instruction(
                        '3',
                        'Masukkan nominal tepat ${AppFormatters.rupiah(order.totalAmount)}.',
                      ),
                      const SizedBox(height: 8),
                      _instruction(
                        '4',
                        'Simpan struk atau tangkapan layar, lalu tekan Upload Bukti Pembayaran.',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                AppPrimaryButton(
                  label: 'Upload Bukti Pembayaran',
                  icon: Icons.upload_file_outlined,
                  onPressed: () =>
                      context.push('/pembayaran/upload/${order.id}'),
                ),
                const SizedBox(height: 10),
                AppSecondaryButton(
                  label: 'Ganti ke QRIS',
                  onPressed: () {
                    ref
                        .read(appStateProvider.notifier)
                        .updateOrderPaymentMethod(order.id, PaymentMethod.qris);
                    context.pushReplacement('/pembayaran/qris/${order.id}');
                  },
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _instruction(String step, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 22,
          height: 22,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.primaryContainer,
            borderRadius: BorderRadius.circular(AppRadius.full),
          ),
          child: Text(
            step,
            style: AppTextStyles.labelSm(color: AppColors.onPrimaryContainer),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: AppTextStyles.bodyMd(color: AppColors.onSurfaceVariant),
          ),
        ),
      ],
    );
  }
}
