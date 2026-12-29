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
import '../../shared/widgets/product_card.dart';
import '../../shared/widgets/section_card.dart';

class OrdersScreen extends ConsumerStatefulWidget {
  const OrdersScreen({super.key});

  @override
  ConsumerState<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends ConsumerState<OrdersScreen> {
  int _tabIndex = 0;

  static const List<String> _tabs = [
    'Semua',
    'Belum Bayar',
    'Verifikasi',
    'Disewa',
    'Selesai',
    'Dibatalkan',
  ];

  List<RentalOrder> _filteredOrders(List<RentalOrder> all) {
    switch (_tabIndex) {
      case 1:
        return all
            .where(
              (o) =>
                  o.status == OrderStatus.unpaid ||
                  o.status == OrderStatus.rejected,
            )
            .toList();
      case 2:
        return all
            .where((o) => o.status == OrderStatus.waitingVerification)
            .toList();
      case 3:
        return all
            .where(
              (o) =>
                  o.status == OrderStatus.readyForPickup ||
                  o.status == OrderStatus.rented ||
                  o.status == OrderStatus.overdue,
            )
            .toList();
      case 4:
        return all.where((o) => o.status == OrderStatus.completed).toList();
      case 5:
        return all.where((o) => o.status == OrderStatus.cancelled).toList();
      default:
        return all;
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(appStateProvider);
    final isDesktop = AppResponsive.isDesktop(context);
    final orders = _filteredOrders(state.orders);

    return CustomerShellScaffold(
      currentIndex: 2,
      mobileAppBar: AppBar(
        title: const Text('Pesanan Saya'),
        actions: [
          IconButton(
            tooltip: 'Notifikasi',
            icon: Badge(
              isLabelVisible: state.unreadNotificationCount > 0,
              backgroundColor: AppColors.action,
              label: Text('${state.unreadNotificationCount}'),
              child: const Icon(Icons.notifications_outlined),
            ),
            onPressed: () => context.push('/notifikasi'),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (isDesktop)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.desktopPageMargin,
                AppSpacing.lg,
                AppSpacing.desktopPageMargin,
                8,
              ),
              child: Text('Pesanan Saya', style: AppTextStyles.headlineMd()),
            ),
          SizedBox(
            height: 52,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(
                horizontal: isDesktop
                    ? AppSpacing.desktopPageMargin
                    : AppSpacing.pageMargin,
                vertical: 8,
              ),
              itemCount: _tabs.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, i) {
                final active = _tabIndex == i;
                return ChoiceChip(
                  label: Text(_tabs[i]),
                  selected: active,
                  selectedColor: AppColors.primary,
                  backgroundColor: AppColors.surfaceContainerLowest,
                  side: BorderSide(
                    color:
                        active ? AppColors.primary : AppColors.outlineVariant,
                  ),
                  labelStyle: AppTextStyles.labelMd(
                    color: active ? AppColors.onPrimary : AppColors.onSurface,
                  ),
                  onSelected: (_) => setState(() => _tabIndex = i),
                );
              },
            ),
          ),
          Expanded(
            child: orders.isEmpty
                ? _buildEmptyState()
                : ListView.separated(
                    padding: EdgeInsets.fromLTRB(
                      isDesktop
                          ? AppSpacing.desktopPageMargin
                          : AppSpacing.pageMargin,
                      8,
                      isDesktop
                          ? AppSpacing.desktopPageMargin
                          : AppSpacing.pageMargin,
                      AppSpacing.lg,
                    ),
                    itemCount: orders.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, i) => _OrderCard(order: orders[i]),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: AppColors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(AppRadius.full),
                border: Border.all(color: AppColors.outlineVariant),
              ),
              child: const Icon(
                Icons.receipt_long_outlined,
                color: AppColors.onSurfaceVariant,
                size: 30,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Belum ada pesanan pada kategori ini',
              style: AppTextStyles.titleMd(),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              'Pesanan yang sesuai filter akan tampil di sini secara otomatis.',
              style: AppTextStyles.bodySm(),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            AppPrimaryButton(
              label: 'Jelajahi Katalog',
              fullWidth: false,
              onPressed: () => context.go('/katalog'),
            ),
          ],
        ),
      ),
    );
  }
}

class _OrderCard extends ConsumerWidget {
  const _OrderCard({required this.order});

  final RentalOrder order;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final firstImg = order.items.isNotEmpty ? order.items.first.imageAsset : '';

    return SectionCard(
      onTap: () => context.push('/pesanan/${order.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(order.id, style: AppTextStyles.titleSm()),
              ),
              AppStatusBadge.forOrderStatus(order.status),
            ],
          ),
          const Divider(height: 20),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 64,
                height: 64,
                child: ProductImageView(
                  imageAsset: firstImg,
                  borderRadius: AppRadius.sm,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      order.itemsSummary,
                      style: AppTextStyles.titleSm(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${AppConstants.storeCity} • ${AppFormatters.dateRange(order.startDate, order.endDate)} (${order.rentalDays} hr)',
                      style: AppTextStyles.bodySm(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      _statusSubtitle(order),
                      style: AppTextStyles.bodySm(
                        color: order.status == OrderStatus.rejected ||
                                order.status == OrderStatus.overdue
                            ? AppColors.error
                            : AppColors.primary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Divider(height: 20),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      order.status == OrderStatus.unpaid
                          ? 'Total tagihan'
                          : 'Total bayar',
                      style: AppTextStyles.bodySm(),
                    ),
                    Text(
                      AppFormatters.rupiah(order.totalAmount),
                      style: AppTextStyles.priceMd(),
                    ),
                  ],
                ),
              ),
              if (order.status == OrderStatus.unpaid)
                AppPrimaryButton(
                  label: 'Upload Bukti',
                  fullWidth: false,
                  compact: true,
                  onPressed: () =>
                      context.push('/pembayaran/upload/${order.id}'),
                )
              else if (order.status == OrderStatus.rejected)
                AppPrimaryButton(
                  label: 'Lihat Alasan',
                  fullWidth: false,
                  compact: true,
                  onPressed: () =>
                      context.push('/pembayaran/ditolak/${order.id}'),
                )
              else if (order.status == OrderStatus.completed)
                AppSecondaryButton(
                  label: 'Sewa Lagi',
                  fullWidth: false,
                  compact: true,
                  onPressed: () {
                    ref
                        .read(appStateProvider.notifier)
                        .reorderFromOrder(order.id);
                    context.push('/keranjang');
                  },
                )
              else
                AppSecondaryButton(
                  label: 'Detail Pesanan',
                  fullWidth: false,
                  compact: true,
                  onPressed: () => context.push('/pesanan/${order.id}'),
                ),
            ],
          ),
        ],
      ),
    );
  }

  String _statusSubtitle(RentalOrder o) {
    switch (o.status) {
      case OrderStatus.unpaid:
        return '${o.paymentMethod.label} • Segera lakukan pembayaran';
      case OrderStatus.waitingVerification:
        return '${o.paymentMethod.label} • Bukti terkirim, sedang dicek admin';
      case OrderStatus.rejected:
        return 'Bukti ditolak admin • Klik untuk unggah ulang';
      case OrderStatus.readyForPickup:
        return 'Kode ambil: ${o.pickupCode} • Siap diambil di toko';
      case OrderStatus.rented:
        return 'Kembali: ${AppFormatters.dateWithDay(o.endDate)} • 20.00 WIB';
      case OrderStatus.overdue:
        return 'Terlambat +${o.overdueDays} hari • Segera kembalikan ke toko';
      case OrderStatus.completed:
        return 'Dikembalikan • Deposit cair ${AppFormatters.rupiah(o.depositRefund)}';
      case OrderStatus.cancelled:
        return 'Pesanan dibatalkan';
    }
  }
}
