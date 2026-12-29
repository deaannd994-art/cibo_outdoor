import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/formatters.dart';
import '../../shared/models/rental_order.dart';
import '../../shared/providers/app_providers.dart';
import '../../shared/widgets/app_buttons.dart';
import '../../shared/widgets/app_logo.dart';
import '../../shared/widgets/app_shell.dart';
import '../../shared/widgets/app_status_badge.dart';
import '../../shared/widgets/section_card.dart';

class InvoiceScreen extends ConsumerWidget {
  const InvoiceScreen({super.key, required this.orderId});

  final String orderId;

  String _buildPlainTextInvoice(RentalOrder order) {
    final buf = StringBuffer()
      ..writeln('INVOICE DIGITAL — ${AppConstants.appName}')
      ..writeln('No. Invoice: ${order.invoiceNumber}')
      ..writeln('Kode Pesanan: ${order.id}')
      ..writeln('Penyewa: ${order.customerName} (${order.customerPhone})')
      ..writeln(
        'Durasi: ${AppFormatters.dateRange(order.startDate, order.endDate)} (${order.rentalDays} hari)',
      )
      ..writeln('Metode: ${order.paymentMethod.label}')
      ..writeln('----------------------------------------');
    for (final item in order.items) {
      buf.writeln(
        '${item.productName} (${item.quantity}x ${item.days} hr) = ${AppFormatters.rupiah(item.subtotal)}',
      );
    }
    buf
      ..writeln('----------------------------------------')
      ..writeln('Subtotal Sewa: ${AppFormatters.rupiah(order.subtotal)}')
      ..writeln('Deposit Jaminan: ${AppFormatters.rupiah(order.deposit)}')
      ..writeln('Total Dibayar: ${AppFormatters.rupiah(order.totalAmount)}');
    return buf.toString();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(appStateProvider);
    final order = state.findOrder(orderId) ??
        (state.orders.isNotEmpty ? state.orders.first : null);

    if (order == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Invoice Digital')),
        body: const Center(child: Text('Invoice tidak ditemukan.')),
      );
    }

    final isPaid = order.status == OrderStatus.readyForPickup ||
        order.status == OrderStatus.rented ||
        order.status == OrderStatus.overdue ||
        order.status == OrderStatus.completed;

    return CustomerShellScaffold(
      currentIndex: 2,
      showBottomNavOnMobile: false,
      mobileAppBar: AppBar(
        title: const Text('Invoice Digital'),
        actions: [
          IconButton(
            tooltip: 'Salin / Bagikan',
            icon: const Icon(Icons.share_outlined),
            onPressed: () {
              Clipboard.setData(
                ClipboardData(text: _buildPlainTextInvoice(order)),
              );
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Ringkasan invoice disalin & siap dibagikan.'),
                ),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.pageMargin),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Column(
              children: [
                SectionCard(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const AppLogo(compact: true),
                                const SizedBox(height: 8),
                                Text(
                                  AppConstants.storeAddress,
                                  style: AppTextStyles.bodySm(),
                                ),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              AppStatusBadge(
                                label: isPaid ? 'LUNAS' : order.status.label,
                                tone: isPaid
                                    ? BadgeTone.success
                                    : BadgeTone.warning,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                order.invoiceNumber,
                                style: AppTextStyles.labelMd(),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const Divider(height: 28),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Penyewa', style: AppTextStyles.bodySm()),
                                const SizedBox(height: 4),
                                Text(
                                  order.customerName,
                                  style: AppTextStyles.titleSm(),
                                ),
                                Text(
                                  order.customerPhone,
                                  style: AppTextStyles.bodySm(),
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  'Tanggal bayar',
                                  style: AppTextStyles.bodySm(),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  AppFormatters.dateShort(
                                    order.proofUploadedAt ?? order.createdAt,
                                  ),
                                  style: AppTextStyles.titleSm(),
                                ),
                                Text(
                                  'Metode: ${order.paymentMethod.label}',
                                  style: AppTextStyles.bodySm(),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 28),
                      Text(
                        'Rincian sewa (${AppFormatters.dateRange(order.startDate, order.endDate)} • ${order.rentalDays} hari)',
                        style: AppTextStyles.titleSm(),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Alat', style: AppTextStyles.labelSm()),
                            Text('Subtotal', style: AppTextStyles.labelSm()),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      for (final item in order.items) ...[
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 8,
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.productName,
                                      style: AppTextStyles.titleSm(),
                                    ),
                                    Text(
                                      '${item.quantity} unit × ${item.days} hari × ${AppFormatters.rupiah(item.pricePerDay)}',
                                      style: AppTextStyles.bodySm(),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                AppFormatters.rupiah(item.subtotal),
                                style: AppTextStyles.priceSm(),
                              ),
                            ],
                          ),
                        ),
                        const Divider(),
                      ],
                      const SizedBox(height: 10),
                      _sumRow(
                        'Subtotal sewa alat',
                        AppFormatters.rupiah(order.subtotal),
                      ),
                      const SizedBox(height: 6),
                      _sumRow('Ongkos kirim (Ambil di Toko)', 'Rp0'),
                      const SizedBox(height: 6),
                      _sumRow(
                        'Deposit jaminan (dikembalikan)',
                        AppFormatters.rupiah(order.deposit),
                      ),
                      const Divider(height: 22),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Total dibayar', style: AppTextStyles.titleMd()),
                          Text(
                            AppFormatters.rupiah(order.totalAmount),
                            style: AppTextStyles.priceLg(
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(AppRadius.md),
                        ),
                        child: Text(
                          'Invoice ini merupakan bukti pembayaran sah untuk pengambilan dan pengembalian alat di Cibo Outdoor.',
                          textAlign: TextAlign.center,
                          style: AppTextStyles.bodySm(),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: AppSecondaryButton(
                        label: 'Salin / Bagikan',
                        icon: Icons.share_outlined,
                        onPressed: () {
                          Clipboard.setData(
                            ClipboardData(text: _buildPlainTextInvoice(order)),
                          );
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Teks invoice berhasil disalin ke papan klip.',
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: AppPrimaryButton(
                        label: 'Cetak / Simpan PDF',
                        icon: Icons.print_outlined,
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Invoice ${order.invoiceNumber} siap dicetak.',
                              ),
                            ),
                          );
                        },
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

  Widget _sumRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppTextStyles.bodyMd(color: AppColors.onSurfaceVariant)),
        Text(value, style: AppTextStyles.priceSm()),
      ],
    );
  }
}
