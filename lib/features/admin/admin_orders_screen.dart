import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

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
import '../../shared/widgets/section_card.dart';

class AdminOrdersScreen extends ConsumerStatefulWidget {
  const AdminOrdersScreen({super.key});

  @override
  ConsumerState<AdminOrdersScreen> createState() => _AdminOrdersScreenState();
}

class _AdminOrdersScreenState extends ConsumerState<AdminOrdersScreen> {
  final _searchCtrl = TextEditingController();
  int _filterIdx = 0;

  static const List<String> _filters = [
    'Semua',
    'Menunggu',
    'Siap Ambil',
    'Disewa',
    'Terlambat',
    'Selesai',
  ];

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<RentalOrder> _applyFilter(List<RentalOrder> orders) {
    final q = _searchCtrl.text.trim().toLowerCase();
    return orders.where((o) {
      if (q.isNotEmpty) {
        final match = o.id.toLowerCase().contains(q) ||
            o.customerName.toLowerCase().contains(q) ||
            o.pickupCode.toLowerCase().contains(q);
        if (!match) return false;
      }
      switch (_filterIdx) {
        case 1:
          return o.status == OrderStatus.waitingVerification ||
              o.status == OrderStatus.unpaid ||
              o.status == OrderStatus.rejected;
        case 2:
          return o.status == OrderStatus.readyForPickup;
        case 3:
          return o.status == OrderStatus.rented;
        case 4:
          return o.status == OrderStatus.overdue;
        case 5:
          return o.status == OrderStatus.completed;
        default:
          return true;
      }
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(appStateProvider);
    final isDesktop = AppResponsive.isDesktop(context);
    final orders = _applyFilter(state.orders);

    return AdminShellScaffold(
      currentRoute: '/admin/pesanan',
      title: 'Daftar Pesanan',
      subtitle: '${state.orders.length} transaksi tercatat di Cibo Outdoor',
      headerActions: [
        Padding(
          padding: EdgeInsets.only(right: isDesktop ? 0 : 12),
          child: AppForestButton(
            label: 'Verifikasi Bukti',
            icon: Icons.verified_outlined,
            compact: true,
            onPressed: () => context.go('/admin/verifikasi'),
          ),
        ),
      ],
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              isDesktop ? 28 : AppSpacing.pageMargin,
              8,
              isDesktop ? 28 : AppSpacing.pageMargin,
              8,
            ),
            child: TextField(
              controller: _searchCtrl,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                hintText: 'Cari kode pesanan, kode ambil, atau nama penyewa...',
                prefixIcon: Icon(Icons.search),
              ),
            ),
          ),
          SizedBox(
            height: 46,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(
                horizontal: isDesktop ? 28 : AppSpacing.pageMargin,
              ),
              itemCount: _filters.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, i) {
                final active = _filterIdx == i;
                return ChoiceChip(
                  label: Text(_filters[i]),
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
                  onSelected: (_) => setState(() => _filterIdx = i),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: orders.isEmpty
                ? Center(
                    child: Text(
                      'Tidak ada pesanan yang sesuai filter.',
                      style: AppTextStyles.bodyMd(
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: EdgeInsets.fromLTRB(
                      isDesktop ? 28 : AppSpacing.pageMargin,
                      4,
                      isDesktop ? 28 : AppSpacing.pageMargin,
                      AppSpacing.xl,
                    ),
                    itemCount: orders.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, i) {
                      final o = orders[i];
                      return SectionCard(
                        onTap: () => context.push('/admin/pesanan/${o.id}'),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    o.id,
                                    style: AppTextStyles.titleSm(),
                                  ),
                                ),
                                AppStatusBadge.forOrderStatus(o.status),
                                const SizedBox(width: 10),
                                Text(
                                  AppFormatters.rupiah(o.totalAmount),
                                  style: AppTextStyles.priceSm(),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '${o.customerName} • ${o.itemsSummary}',
                              style: AppTextStyles.bodyMd(),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${AppFormatters.dateRange(o.startDate, o.endDate)} (${o.rentalDays} hr) • Identitas: ${o.identityStatus.label}',
                              style: AppTextStyles.bodySm(),
                            ),
                            const Divider(height: 20),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Kode Ambil: ${o.pickupCode} • ${o.paymentMethod.label}',
                                  style: AppTextStyles.labelSm(),
                                ),
                                _buildRowAction(context, o),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildRowAction(BuildContext context, RentalOrder o) {
    if (o.status == OrderStatus.waitingVerification) {
      return AppPrimaryButton(
        label: 'Tinjau Bukti →',
        compact: true,
        fullWidth: false,
        onPressed: () => context.go('/admin/verifikasi?orderId=${o.id}'),
      );
    }
    if (o.status == OrderStatus.overdue || o.status == OrderStatus.rented) {
      return TextButton(
        onPressed: () => context.go('/admin/pengembalian?orderId=${o.id}'),
        child: Text(
          'Proses Kembali →',
          style: AppTextStyles.labelMd(color: AppColors.primary),
        ),
      );
    }
    if (o.status == OrderStatus.readyForPickup) {
      return AppForestButton(
        label: 'Serahkan Barang →',
        compact: true,
        onPressed: () => context.push('/admin/pesanan/${o.id}'),
      );
    }
    return TextButton(
      onPressed: () => context.push('/admin/pesanan/${o.id}'),
      child: Text(
        'Detail →',
        style: AppTextStyles.labelMd(color: AppColors.primary),
      ),
    );
  }
}
