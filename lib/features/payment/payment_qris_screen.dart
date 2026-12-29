import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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

class PaymentQrisScreen extends ConsumerStatefulWidget {
  const PaymentQrisScreen({super.key, required this.orderId});

  final String orderId;

  @override
  ConsumerState<PaymentQrisScreen> createState() => _PaymentQrisScreenState();
}

class _PaymentQrisScreenState extends ConsumerState<PaymentQrisScreen> {
  int _remainingSeconds = 14 * 60 + 52;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_remainingSeconds > 0) {
        setState(() => _remainingSeconds--);
      } else {
        timer.cancel();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _copy(String text, String label) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$label disalin ke papan klip.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(appStateProvider);
    final order = state.findOrder(widget.orderId) ??
        (state.orders.isNotEmpty ? state.orders.first : null);

    if (order == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Pembayaran QRIS')),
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
            Text('Pembayaran QRIS', style: AppTextStyles.titleMd()),
            Text(order.id, style: AppTextStyles.bodySm()),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Center(
              child: AppStatusBadge(
                label: AppFormatters.countdown(_remainingSeconds),
                tone: BadgeTone.warning,
                icon: Icons.timer_outlined,
              ),
            ),
          ),
        ],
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
                  color: AppColors.surfaceContainerLow,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Total pembayaran', style: AppTextStyles.bodySm()),
                          Text(
                            AppFormatters.rupiah(order.totalAmount),
                            style: AppTextStyles.priceLg(),
                          ),
                        ],
                      ),
                      OutlinedButton.icon(
                        onPressed: () =>
                            _copy(order.totalAmount.toString(), 'Nominal'),
                        icon: const Icon(Icons.content_copy, size: 16),
                        label: const Text('Salin'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                SectionCard(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Text(
                        AppConstants.qrisMerchantName,
                        style: AppTextStyles.titleMd(),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        AppConstants.qrisNmid,
                        style: AppTextStyles.bodySm(),
                      ),
                      const SizedBox(height: 16),
                      QrisVisualWidget(
                        seed: '${order.id}-${order.totalAmount}',
                        size: 210,
                      ),
                      const SizedBox(height: 16),
                      AppSecondaryButton(
                        label: 'Simpan QRIS',
                        icon: Icons.download_outlined,
                        fullWidth: false,
                        compact: true,
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Gambar QRIS Cibo Outdoor siap disimpan di perangkat Anda.',
                              ),
                            ),
                          );
                        },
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
                        'Cara bayar lewat QRIS',
                        style: AppTextStyles.titleSm(),
                      ),
                      const SizedBox(height: 10),
                      const _StepLine(
                        '1',
                        'Simpan gambar QRIS di atas atau scan langsung dari aplikasi e-wallet / m-banking.',
                      ),
                      const SizedBox(height: 8),
                      _StepLine(
                        '2',
                        'Masukkan nominal tepat ${AppFormatters.rupiah(order.totalAmount)}.',
                      ),
                      const SizedBox(height: 8),
                      const _StepLine(
                        '3',
                        'Simpan bukti transaksi, lalu tekan tombol Upload Bukti Pembayaran di bawah.',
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
                  label: 'Ganti ke Transfer Bank BRI',
                  onPressed: () {
                    ref
                        .read(appStateProvider.notifier)
                        .updateOrderPaymentMethod(
                          order.id,
                          order.paymentMethod,
                        );
                    context.pushReplacement('/pembayaran/bri/${order.id}');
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
}

class _StepLine extends StatelessWidget {
  const _StepLine(this.number, this.text);

  final String number;
  final String text;

  @override
  Widget build(BuildContext context) {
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
            number,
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
