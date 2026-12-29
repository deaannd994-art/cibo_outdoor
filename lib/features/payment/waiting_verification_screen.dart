import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_assets.dart';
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

class WaitingVerificationScreen extends ConsumerWidget {
  const WaitingVerificationScreen({super.key, required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(appStateProvider);
    final order = state.findOrder(orderId) ??
        (state.orders.isNotEmpty ? state.orders.first : null);

    if (order == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Menunggu Verifikasi')),
        body: const Center(child: Text('Pesanan tidak ditemukan.')),
      );
    }

    Uint8List? proofBytes;
    if (order.proofBase64 != null && order.proofBase64!.isNotEmpty) {
      try {
        proofBytes = base64Decode(order.proofBase64!);
      } catch (_) {
        proofBytes = null;
      }
    }

    return CustomerShellScaffold(
      currentIndex: -1,
      showBottomNavOnMobile: false,
      mobileAppBar: AppBar(title: const Text('Menunggu Verifikasi')),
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
                    color: AppColors.warningSurface,
                    borderRadius: BorderRadius.circular(AppRadius.full),
                  ),
                  child: const Icon(
                    Icons.hourglass_top_rounded,
                    size: 34,
                    color: AppColors.warning,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Menunggu verifikasi',
                  style: AppTextStyles.headlineSm(),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'Bukti pembayaran sudah kami terima. Admin sedang memeriksa transaksi Anda, biasanya maksimal 15 menit pada jam operasional.',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodyMd(color: AppColors.onSurfaceVariant),
                ),
                const SizedBox(height: 16),

                // Sinkronisasi langsung bila admin sudah menyetujui/menolak
                if (order.status == OrderStatus.readyForPickup ||
                    order.status == OrderStatus.rented)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: SectionCard(
                      color: AppColors.primaryContainer,
                      borderColor: AppColors.primary,
                      child: Row(
                        children: [
                          const Icon(Icons.verified, color: AppColors.primary),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Admin telah memverifikasi pembayaran Anda!',
                              style: AppTextStyles.labelMd(
                                color: AppColors.onPrimaryContainer,
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: () => context
                                .go('/pembayaran/terverifikasi/${order.id}'),
                            child: const Text('Buka Kode'),
                          ),
                        ],
                      ),
                    ),
                  )
                else if (order.status == OrderStatus.rejected)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: SectionCard(
                      color: AppColors.errorSurface,
                      borderColor: AppColors.error,
                      child: Row(
                        children: [
                          const Icon(Icons.cancel, color: AppColors.error),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Bukti pembayaran ditolak admin. Silakan lihat catatan & unggah ulang.',
                              style: AppTextStyles.labelMd(
                                color: AppColors.error,
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: () =>
                                context.go('/pembayaran/ditolak/${order.id}'),
                            child: const Text('Lihat'),
                          ),
                        ],
                      ),
                    ),
                  ),

                SectionCard(
                  child: Column(
                    children: [
                      _infoRow('Kode pesanan', order.id),
                      const Divider(height: 20),
                      _infoRow('Metode pembayaran', order.paymentMethod.label),
                      const Divider(height: 20),
                      _infoRow(
                        'Total transfer',
                        AppFormatters.rupiah(order.totalAmount),
                        isPrice: true,
                      ),
                      const Divider(height: 20),
                      Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(AppRadius.sm),
                            child: SizedBox(
                              width: 56,
                              height: 56,
                              child: proofBytes != null
                                  ? Image.memory(proofBytes, fit: BoxFit.cover)
                                  : Image.asset(
                                      order.proofAsset ??
                                          AppAssets.buktiTransferSample,
                                      fit: BoxFit.cover,
                                    ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Bukti pembayaran terkirim',
                                  style: AppTextStyles.titleSm(),
                                ),
                                Text(
                                  order.proofUploadedAt != null
                                      ? AppFormatters.dateTimeShort(
                                          order.proofUploadedAt!,
                                        )
                                      : 'Baru saja',
                                  style: AppTextStyles.bodySm(),
                                ),
                              ],
                            ),
                          ),
                          const AppStatusBadge(
                            label: 'Sedang dicek admin',
                            tone: BadgeTone.warning,
                          ),
                        ],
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

  Widget _infoRow(String label, String value, {bool isPrice = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: AppTextStyles.bodyMd(color: AppColors.onSurfaceVariant),
        ),
        Text(
          value,
          style: isPrice ? AppTextStyles.priceMd() : AppTextStyles.titleSm(),
        ),
      ],
    );
  }
}
