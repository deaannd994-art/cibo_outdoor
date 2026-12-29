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
import '../../shared/widgets/app_status_badge.dart';
import '../../shared/widgets/qris_widget.dart';
import '../../shared/widgets/section_card.dart';

class OrderDetailScreen extends ConsumerWidget {
  const OrderDetailScreen({super.key, required this.orderId});

  final String orderId;

  void _showExtendDialog(
    BuildContext context,
    WidgetRef ref,
    RentalOrder order,
  ) {
    int extraDays = 1;
    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          final extraCost = order.dailyRate * extraDays;
          return AlertDialog(
            title: Text('Perpanjang Masa Sewa', style: AppTextStyles.titleLg()),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Pilih jumlah tambahan hari untuk pesanan ${order.id}:',
                  style: AppTextStyles.bodyMd(),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: [1, 2, 3].map((d) {
                    final selected = extraDays == d;
                    return ChoiceChip(
                      label: Text('+$d Hari'),
                      selected: selected,
                      selectedColor: AppColors.primary,
                      labelStyle: AppTextStyles.labelMd(
                        color:
                            selected ? AppColors.onPrimary : AppColors.onSurface,
                      ),
                      onSelected: (_) => setDialogState(() => extraDays = d),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 14),
                Text(
                  'Tambahan biaya: ${AppFormatters.rupiah(extraCost)}',
                  style: AppTextStyles.priceMd(color: AppColors.primary),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Batal'),
              ),
              ElevatedButton(
                onPressed: () {
                  ref
                      .read(appStateProvider.notifier)
                      .extendOrder(order.id, extraDays);
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Sewa diperpanjang +$extraDays hari.',
                      ),
                    ),
                  );
                },
                child: const Text('Konfirmasi'),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(appStateProvider);
    final order = state.findOrder(orderId) ??
        (state.orders.isNotEmpty ? state.orders.first : null);
    final isDesktop = AppResponsive.isDesktop(context);

    if (order == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detail Pesanan')),
        body: const Center(child: Text('Pesanan tidak ditemukan.')),
      );
    }

    final completedSteps = _stepProgress(order.status);

    return CustomerShellScaffold(
      currentIndex: 2,
      showBottomNavOnMobile: false,
      mobileAppBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Detail Pesanan', style: AppTextStyles.titleMd()),
            Text(order.id, style: AppTextStyles.bodySm()),
          ],
        ),
        actions: [
          TextButton.icon(
            onPressed: () => context.push('/invoice/${order.id}'),
            icon: const Icon(Icons.receipt_outlined, size: 18),
            label: const Text('Invoice'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal:
              isDesktop ? AppSpacing.desktopPageMargin : AppSpacing.pageMargin,
          vertical: AppSpacing.lg,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 860),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (isDesktop) ...[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Detail Pesanan',
                            style: AppTextStyles.headlineMd(),
                          ),
                          Text(order.id, style: AppTextStyles.bodySm()),
                        ],
                      ),
                      Row(
                        children: [
                          AppStatusBadge.forOrderStatus(order.status),
                          const SizedBox(width: 12),
                          AppSecondaryButton(
                            label: 'Lihat Invoice',
                            icon: Icons.receipt_outlined,
                            fullWidth: false,
                            compact: true,
                            onPressed: () =>
                                context.push('/invoice/${order.id}'),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                ],

                // Kode Ambil & QR
                SectionCard(
                  color: AppColors.surfaceContainerLow,
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Kode ambil di toko',
                              style: AppTextStyles.bodySm(),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              order.pickupCode,
                              style: AppTextStyles.headlineMd(
                                color: AppColors.primary,
                              ),
                            ),
                            const SizedBox(height: 8),
                            const AppStatusBadge(
                              label: 'Bawa identitas asli',
                              tone: BadgeTone.primary,
                              icon: Icons.badge_outlined,
                            ),
                          ],
                        ),
                      ),
                      QrisVisualWidget(seed: order.pickupCode, size: 96),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Alert bila ditolak / belum bayar
                if (order.status == OrderStatus.rejected)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: SectionCard(
                      color: AppColors.errorSurface,
                      borderColor: AppColors.error.withValues(alpha: 0.4),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Bukti pembayaran ditolak admin',
                            style: AppTextStyles.titleSm(
                              color: AppColors.error,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            order.rejectionReason ??
                                'Silakan unggah ulang bukti transfer yang jelas.',
                            style: AppTextStyles.bodySm(
                              color: AppColors.onSurface,
                            ),
                          ),
                          const SizedBox(height: 10),
                          AppPrimaryButton(
                            label: 'Upload Ulang Bukti',
                            compact: true,
                            fullWidth: false,
                            onPressed: () =>
                                context.push('/pembayaran/upload/${order.id}'),
                          ),
                        ],
                      ),
                    ),
                  )
                else if (order.status == OrderStatus.unpaid)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: SectionCard(
                      color: AppColors.warningSurface,
                      child: Row(
                        children: [
                          const Icon(
                            Icons.payments_outlined,
                            color: AppColors.warning,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Pesanan belum dibayar. Segera lakukan pembayaran dan unggah bukti.',
                              style: AppTextStyles.bodySm(
                                color: AppColors.onSurface,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          AppPrimaryButton(
                            label: 'Bayar',
                            compact: true,
                            fullWidth: false,
                            onPressed: () =>
                                context.push('/pembayaran/upload/${order.id}'),
                          ),
                        ],
                      ),
                    ),
                  ),

                // Timeline status penyewaan
                SectionCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Status penyewaan',
                            style: AppTextStyles.titleSm(),
                          ),
                          AppStatusBadge.forOrderStatus(order.status),
                        ],
                      ),
                      const SizedBox(height: 14),
                      _TimelineTile(
                        title: 'Upload Bukti',
                        subtitle: order.proofUploadedAt != null
                            ? AppFormatters.dateTimeShort(
                                order.proofUploadedAt!,
                              )
                            : 'Menunggu bukti pembayaran',
                        done: completedSteps >= 1,
                      ),
                      _TimelineTile(
                        title: 'Diverifikasi Admin',
                        subtitle: completedSteps >= 2
                            ? 'Pembayaran terkonfirmasi'
                            : 'Menunggu pengecekan admin',
                        done: completedSteps >= 2,
                      ),
                      _TimelineTile(
                        title: 'Disiapkan di Basecamp',
                        subtitle: completedSteps >= 2
                            ? 'Alat dicek bersih & lengkap'
                            : 'Menunggu verifikasi',
                        done: completedSteps >= 2,
                      ),
                      _TimelineTile(
                        title: 'Diambil di Toko',
                        subtitle: completedSteps >= 3
                            ? '${AppFormatters.dateShort(order.startDate)} • Identitas ${order.identityType ?? 'asli'} disimpan'
                            : 'Jadwal ambil ${AppFormatters.dateShort(order.startDate)} • ${order.pickupScheduleTime}',
                        done: completedSteps >= 3,
                      ),
                      _TimelineTile(
                        title: 'Dikembalikan',
                        subtitle: completedSteps >= 4
                            ? 'Selesai • Deposit cair ${AppFormatters.rupiah(order.depositRefund)}'
                            : 'Maks ${AppFormatters.dateWithDay(order.endDate)} • 20.00 WIB',
                        done: completedSteps >= 4,
                        isLast: true,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Lokasi & Batas Kembali
                SectionCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(AppConstants.appName, style: AppTextStyles.titleSm()),
                      const SizedBox(height: 4),
                      Text(
                        AppConstants.storeAddress,
                        style: AppTextStyles.bodySm(),
                      ),
                      Text(
                        AppConstants.storeHours,
                        style: AppTextStyles.bodySm(color: AppColors.primary),
                      ),
                      const Divider(height: 20),
                      Text(
                        'Batas kembali: ${AppFormatters.dateWithDay(order.endDate)} • 20.00 WIB',
                        style: AppTextStyles.labelMd(),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Keterlambatan pengembalian dikenakan denda Rp45.000 / hari.',
                        style: AppTextStyles.bodySm(color: AppColors.warning),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Perlengkapan disewa
                SectionCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Perlengkapan disewa (${order.rentalDays} hari)',
                        style: AppTextStyles.titleSm(),
                      ),
                      const SizedBox(height: 12),
                      for (final item in order.items) ...[
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  '${item.quantity}× ${item.productName}',
                                  style: AppTextStyles.bodyMd(),
                                ),
                              ),
                              Text(
                                AppFormatters.rupiah(item.subtotal),
                                style: AppTextStyles.priceSm(),
                              ),
                            ],
                          ),
                        ),
                      ],
                      const Divider(height: 18),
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
                            AppFormatters.rupiah(order.deposit),
                            style: AppTextStyles.priceSm(),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Total dibayar', style: AppTextStyles.titleSm()),
                          Text(
                            AppFormatters.rupiah(order.totalAmount),
                            style: AppTextStyles.priceLg(),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                // Aksi bawah
                Row(
                  children: [
                    Expanded(
                      child: AppSecondaryButton(
                        label: 'Hubungi Admin',
                        icon: Icons.chat_outlined,
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'WhatsApp Admin Cibo Outdoor: +62 812-2200-8899',
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: AppPrimaryButton(
                        label: 'Perpanjang Sewa',
                        onPressed: order.status == OrderStatus.rented ||
                                order.status == OrderStatus.readyForPickup
                            ? () => _showExtendDialog(context, ref, order)
                            : () => context.push('/invoice/${order.id}'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  int _stepProgress(OrderStatus status) {
    switch (status) {
      case OrderStatus.unpaid:
      case OrderStatus.cancelled:
        return 0;
      case OrderStatus.waitingVerification:
      case OrderStatus.rejected:
        return 1;
      case OrderStatus.readyForPickup:
        return 2;
      case OrderStatus.rented:
      case OrderStatus.overdue:
        return 3;
      case OrderStatus.completed:
        return 4;
    }
  }
}

class _TimelineTile extends StatelessWidget {
  const _TimelineTile({
    required this.title,
    required this.subtitle,
    required this.done,
    this.isLast = false,
  });

  final String title;
  final String subtitle;
  final bool done;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Icon(
                done ? Icons.check_circle : Icons.radio_button_unchecked,
                size: 20,
                color: done ? AppColors.primary : AppColors.outline,
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    margin: const EdgeInsets.symmetric(vertical: 2),
                    color: done ? AppColors.primary : AppColors.outlineVariant,
                  ),
                ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTextStyles.titleSm()),
                  Text(subtitle, style: AppTextStyles.bodySm()),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
