import 'package:flutter/material.dart';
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

class AdminOrderDetailScreen extends ConsumerStatefulWidget {
  const AdminOrderDetailScreen({super.key, required this.orderId});

  final String orderId;

  @override
  ConsumerState<AdminOrderDetailScreen> createState() =>
      _AdminOrderDetailScreenState();
}

class _AdminOrderDetailScreenState
    extends ConsumerState<AdminOrderDetailScreen> {
  String _selectedIdentityType = 'KTP';
  bool _identityReceivedChecked = false;

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(appStateProvider);
    final order = state.findOrder(widget.orderId) ??
        (state.orders.isNotEmpty ? state.orders.first : null);

    if (order == null) {
      return const AdminShellScaffold(
        currentRoute: '/admin/pesanan',
        title: 'Detail Pesanan',
        body: Center(child: Text('Pesanan tidak ditemukan.')),
      );
    }

    return AdminShellScaffold(
      currentRoute: '/admin/pesanan',
      title: order.id,
      subtitle:
          '${AppFormatters.dateRange(order.startDate, order.endDate)} (${order.rentalDays} hari)',
      headerActions: [
        Padding(
          padding: const EdgeInsets.only(right: 12),
          child: Center(child: AppStatusBadge.forOrderStatus(order.status)),
        ),
      ],
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.pageMargin),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Data Penyewa
                SectionCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Data Penyewa', style: AppTextStyles.titleSm()),
                          OutlinedButton.icon(
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Menghubungi ${order.customerName} (${order.customerPhone}) via WhatsApp.',
                                  ),
                                ),
                              );
                            },
                            icon: const Icon(Icons.chat_outlined, size: 16),
                            label: const Text('WhatsApp'),
                          ),
                        ],
                      ),
                      const Divider(height: 20),
                      _row('Nama', order.customerName),
                      const SizedBox(height: 8),
                      _row('No. WhatsApp', order.customerPhone),
                      const SizedBox(height: 8),
                      _row('Email', order.customerEmail),
                      const SizedBox(height: 8),
                      _row('Kode Ambil', order.pickupCode),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Status Identitas
                SectionCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Status Identitas',
                            style: AppTextStyles.titleSm(),
                          ),
                          AppStatusBadge(
                            label: order.identityStatus.label,
                            tone: order.identityStatus ==
                                    IdentityStatus.heldAtStore
                                ? BadgeTone.success
                                : order.identityStatus ==
                                        IdentityStatus.returned
                                    ? BadgeTone.primary
                                    : BadgeTone.warning,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: IdentityStatus.values.map((st) {
                          final active = order.identityStatus == st;
                          return ChoiceChip(
                            label: Text(st.label),
                            selected: active,
                            selectedColor: AppColors.primary,
                            labelStyle: AppTextStyles.labelMd(
                              color: active
                                  ? AppColors.onPrimary
                                  : AppColors.onSurface,
                            ),
                            onSelected: (_) {
                              ref
                                  .read(appStateProvider.notifier)
                                  .updateOrderIdentityStatus(order.id, st);
                            },
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Pembayaran & Alat
                SectionCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Pembayaran', style: AppTextStyles.titleSm()),
                          Text(
                            order.paymentMethod.label,
                            style: AppTextStyles.labelMd(
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 20),
                      for (final item in order.items) ...[
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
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
                      _row(
                        'Deposit jaminan',
                        AppFormatters.rupiah(order.deposit),
                        isPrice: true,
                      ),
                      const SizedBox(height: 6),
                      _row(
                        'Total Dibayar',
                        AppFormatters.rupiah(order.totalAmount),
                        isPrice: true,
                      ),
                      if (order.note.isNotEmpty) ...[
                        const Divider(height: 20),
                        Text(
                          'Catatan Penyewa: ${order.note}',
                          style: AppTextStyles.bodySm(),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Aksi Kontekstual sesuai Status Pesanan
                if (order.status == OrderStatus.waitingVerification)
                  SectionCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Verifikasi Pembayaran',
                          style: AppTextStyles.titleSm(),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: AppSecondaryButton(
                                label: 'Tolak Bukti',
                                destructive: true,
                                onPressed: () => context.go(
                                  '/admin/verifikasi?orderId=${order.id}',
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: AppPrimaryButton(
                                label: 'Konfirmasi Lunas',
                                onPressed: () {
                                  ref
                                      .read(appStateProvider.notifier)
                                      .approvePayment(order.id);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'Pembayaran ${order.id} disetujui.',
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  )
                else if (order.status == OrderStatus.readyForPickup)
                  SectionCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Serah Terima Alat di Toko',
                          style: AppTextStyles.titleSm(),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Jenis Identitas (wajib)',
                          style: AppTextStyles.labelMd(),
                        ),
                        const SizedBox(height: 6),
                        DropdownButtonFormField<String>(
                          initialValue: _selectedIdentityType,
                          items: AppConstants.identityTypes
                              .map(
                                (t) => DropdownMenuItem<String>(
                                  value: t,
                                  child: Text(t),
                                ),
                              )
                              .toList(),
                          onChanged: (v) {
                            if (v != null) {
                              setState(() => _selectedIdentityType = v);
                            }
                          },
                        ),
                        const SizedBox(height: 10),
                        CheckboxListTile(
                          contentPadding: EdgeInsets.zero,
                          activeColor: AppColors.primary,
                          value: _identityReceivedChecked,
                          onChanged: (v) => setState(
                            () => _identityReceivedChecked = v ?? false,
                          ),
                          title: Text(
                            'Identitas asli sudah diterima dan dicek petugas',
                            style: AppTextStyles.bodyMd(),
                          ),
                        ),
                        const SizedBox(height: 12),
                        AppPrimaryButton(
                          label: 'Serahkan Barang',
                          onPressed: _identityReceivedChecked
                              ? () {
                                  ref
                                      .read(appStateProvider.notifier)
                                      .handoverOrder(
                                        order.id,
                                        identityType: _selectedIdentityType,
                                      );
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'Alat diserahkan ke ${order.customerName}. Identitas ($_selectedIdentityType) disimpan toko.',
                                      ),
                                    ),
                                  );
                                }
                              : null,
                        ),
                      ],
                    ),
                  )
                else if (order.status == OrderStatus.rented ||
                    order.status == OrderStatus.overdue)
                  AppPrimaryButton(
                    label: 'Lanjut ke Cek Pengembalian Alat',
                    icon: Icons.assignment_return_outlined,
                    onPressed: () =>
                        context.go('/admin/pengembalian?orderId=${order.id}'),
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
        Text(
          label,
          style: AppTextStyles.bodyMd(color: AppColors.onSurfaceVariant),
        ),
        Text(
          value,
          style: isPrice ? AppTextStyles.priceSm() : AppTextStyles.labelMd(),
        ),
      ],
    );
  }
}
