import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/responsive.dart';
import '../../shared/models/rental_order.dart';
import '../../shared/providers/app_providers.dart';
import '../../shared/widgets/app_buttons.dart';
import '../../shared/widgets/app_shell.dart';
import '../../shared/widgets/section_card.dart';

class PaymentMethodScreen extends ConsumerStatefulWidget {
  const PaymentMethodScreen({
    super.key,
    this.existingOrderId,
    this.checkoutNote = '',
  });

  final String? existingOrderId;
  final String checkoutNote;

  @override
  ConsumerState<PaymentMethodScreen> createState() =>
      _PaymentMethodScreenState();
}

class _PaymentMethodScreenState extends ConsumerState<PaymentMethodScreen> {
  PaymentMethod _selected = PaymentMethod.qris;

  @override
  void initState() {
    super.initState();
    if (widget.existingOrderId != null) {
      final order =
          ref.read(appStateProvider).findOrder(widget.existingOrderId!);
      if (order != null) {
        _selected = order.paymentMethod;
      }
    }
  }

  void _continuePayment() {
    final notifier = ref.read(appStateProvider.notifier);
    late String orderId;
    if (widget.existingOrderId != null) {
      orderId = widget.existingOrderId!;
      notifier.updateOrderPaymentMethod(orderId, _selected);
    } else {
      final created = notifier.createOrderFromCart(
        method: _selected,
        note: widget.checkoutNote,
      );
      orderId = created.id;
    }

    if (AppResponsive.isDesktop(context)) {
      context.go('/pembayaran/upload/$orderId');
      return;
    }

    if (_selected == PaymentMethod.qris) {
      context.push('/pembayaran/qris/$orderId');
    } else {
      context.push('/pembayaran/bri/$orderId');
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(appStateProvider);
    final existingOrder = widget.existingOrderId != null
        ? state.findOrder(widget.existingOrderId!)
        : null;
    final totalAmount = existingOrder?.totalAmount ?? state.cartTotal;

    return CustomerShellScaffold(
      currentIndex: -1,
      showBottomNavOnMobile: false,
      mobileAppBar: AppBar(title: const Text('Pilih Pembayaran')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.pageMargin),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SectionCard(
                  color: AppColors.surfaceContainerLow,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Total pembayaran',
                            style: AppTextStyles.bodySm(),
                          ),
                          if (existingOrder != null)
                            Text(
                              existingOrder.id,
                              style: AppTextStyles.labelSm(
                                color: AppColors.primary,
                              ),
                            ),
                        ],
                      ),
                      Text(
                        AppFormatters.rupiah(totalAmount),
                        style: AppTextStyles.priceLg(),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Pilih metode pembayaran',
                  style: AppTextStyles.titleMd(),
                ),
                const SizedBox(height: 12),
                _PaymentOptionCard(
                  title: 'QRIS',
                  subtitle: 'Scan dari GoPay, OVO, Dana, atau m-Banking',
                  icon: Icons.qr_code_2,
                  selected: _selected == PaymentMethod.qris,
                  onTap: () => setState(() => _selected = PaymentMethod.qris),
                ),
                const SizedBox(height: 12),
                _PaymentOptionCard(
                  title: AppConstants.bankName,
                  subtitle:
                      'Rek. ${AppConstants.bankAccountNumber} • ${AppConstants.bankAccountHolder}',
                  icon: Icons.account_balance_outlined,
                  selected: _selected == PaymentMethod.briTransfer,
                  onTap: () =>
                      setState(() => _selected = PaymentMethod.briTransfer),
                ),
                const SizedBox(height: 16),
                SectionCard(
                  color: AppColors.surfaceContainerLow,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.info_outline,
                        color: AppColors.primary,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Setelah melakukan pembayaran, Anda wajib mengunggah foto atau tangkapan layar bukti pembayaran untuk dicek oleh admin.',
                          style: AppTextStyles.bodySm(
                            color: AppColors.onSurface,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                AppPrimaryButton(
                  label: 'Lanjut Bayar ${AppFormatters.rupiah(totalAmount)}',
                  onPressed: totalAmount > 0 ? _continuePayment : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PaymentOptionCard extends StatelessWidget {
  const _PaymentOptionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      onTap: onTap,
      borderColor: selected ? AppColors.primary : AppColors.outlineVariant,
      color: selected
          ? AppColors.primaryContainer.withValues(alpha: 0.25)
          : AppColors.surfaceContainerLowest,
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: selected
                  ? AppColors.primary
                  : AppColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Icon(
              icon,
              color: selected ? AppColors.onPrimary : AppColors.primary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.titleSm()),
                const SizedBox(height: 2),
                Text(subtitle, style: AppTextStyles.bodySm()),
              ],
            ),
          ),
          Icon(
            selected ? Icons.check_circle : Icons.radio_button_unchecked,
            color: selected ? AppColors.primary : AppColors.outline,
          ),
        ],
      ),
    );
  }
}
