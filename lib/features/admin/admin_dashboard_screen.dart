import 'package:fl_chart/fl_chart.dart';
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

/// Dashboard Operasional Admin adaptif (`dashboard_admin` & `dashboard_admin_desktop`) dengan grafik `fl_chart`.
class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(appStateProvider);
    final repo = ref.watch(ciboRepositoryProvider);
    final isDesktop = AppResponsive.isDesktop(context);

    final overdueOrders =
        state.orders.where((o) => o.status == OrderStatus.overdue).toList();
    final pickupOrders = state.orders
        .where((o) => o.status == OrderStatus.readyForPickup)
        .toList();
    final activeRentals =
        state.orders.where((o) => o.status == OrderStatus.rented).toList();
    final waitingVerif = state.orders
        .where((o) => o.status == OrderStatus.waitingVerification)
        .toList();

    final revenueSeries = repo.monthlyRevenueSeries();

    return AdminShellScaffold(
      currentRoute: '/admin/dashboard',
      title: isDesktop ? 'Dashboard Operasional' : 'Admin Cibo Outdoor',
      subtitle: 'Senin, 17 Agustus 2026 • Cibo Outdoor Kuningan',
      headerActions: [
        Padding(
          padding: EdgeInsets.only(right: isDesktop ? 0 : 12),
          child: AppPrimaryButton(
            label: isDesktop ? 'Proses Serah Terima / Kembali' : 'Scan',
            icon: Icons.qr_code_scanner,
            fullWidth: false,
            compact: true,
            onPressed: () => context.go('/admin/pengembalian'),
          ),
        ),
      ],
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          isDesktop ? 28 : AppSpacing.pageMargin,
          8,
          isDesktop ? 28 : AppSpacing.pageMargin,
          AppSpacing.xl,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Banner cepat verifikasi bila ada bukti menunggu
            if (waitingVerif.isNotEmpty) ...[
              SectionCard(
                color: AppColors.warningSurface,
                borderColor: AppColors.warning.withValues(alpha: 0.35),
                onTap: () => context.go('/admin/verifikasi'),
                child: Row(
                  children: [
                    const Icon(
                      Icons.verified_outlined,
                      color: AppColors.warning,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        '${waitingVerif.length} bukti pembayaran menunggu verifikasi admin.',
                        style: AppTextStyles.labelMd(color: AppColors.warning),
                      ),
                    ),
                    Text(
                      'Verifikasi Sekarang →',
                      style: AppTextStyles.labelMd(color: AppColors.primary),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
            ],

            // KPI Cards
            LayoutBuilder(
              builder: (context, constraints) {
                final cols = isDesktop ? 4 : 2;
                return GridView.count(
                  crossAxisCount: cols,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: isDesktop ? 2.05 : 1.55,
                  children: [
                    _KpiCard(
                      label: 'Sewa Terlambat',
                      value: '${overdueOrders.length}',
                      helper: 'Prioritas tindak lanjut',
                      highlightError: overdueOrders.isNotEmpty,
                      onTap: () => context.go('/admin/pengembalian'),
                    ),
                    _KpiCard(
                      label: 'Ambil Hari Ini',
                      value: '${pickupOrders.length + 5}',
                      helper: '${pickupOrders.length} siap diserahkan',
                      onTap: () => context.go('/admin/pesanan'),
                    ),
                    _KpiCard(
                      label: 'Kembali Hari Ini',
                      value: '${activeRentals.length + 3}',
                      helper: '${activeRentals.length} sedang dicek',
                      onTap: () => context.go('/admin/pengembalian'),
                    ),
                    _KpiCard(
                      label: 'Pendapatan Agustus',
                      value: 'Rp14.820.000',
                      helper: '+12% dibanding Juli',
                      onTap: () => context.go('/admin/laporan'),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 18),

            // Body utama: Desktop 2 kolom (Kiri: Terlambat + Jadwal, Kanan: Grafik fl_chart)
            if (isDesktop)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 7,
                    child: Column(
                      children: [
                        _buildOverdueSection(context, overdueOrders),
                        const SizedBox(height: 16),
                        _buildTodayScheduleSection(
                          context,
                          [...pickupOrders, ...activeRentals],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 18),
                  Expanded(
                    flex: 5,
                    child: _buildRevenueChartCard(revenueSeries),
                  ),
                ],
              )
            else ...[
              _buildOverdueSection(context, overdueOrders),
              const SizedBox(height: 16),
              _buildTodayScheduleSection(
                context,
                [...pickupOrders, ...activeRentals],
              ),
              const SizedBox(height: 16),
              _buildRevenueChartCard(revenueSeries),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildOverdueSection(
    BuildContext context,
    List<RentalOrder> overdueOrders,
  ) {
    return SectionCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
            child: Row(
              children: [
                const Icon(
                  Icons.warning_amber_rounded,
                  size: 18,
                  color: AppColors.error,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Sewa Terlambat Kembali',
                    style: AppTextStyles.titleSm(color: AppColors.error),
                  ),
                ),
                AppStatusBadge(
                  label: '${overdueOrders.length} pesanan',
                  tone: BadgeTone.error,
                ),
              ],
            ),
          ),
          const Divider(),
          if (overdueOrders.isEmpty)
            Padding(
              padding: const EdgeInsets.all(20),
              child: Text(
                'Tidak ada penyewaan yang terlambat saat ini.',
                style: AppTextStyles.bodySm(),
              ),
            )
          else
            for (final o in overdueOrders) ...[
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(o.id, style: AppTextStyles.labelMd()),
                              const SizedBox(width: 8),
                              Text(
                                '+${o.overdueDays} hari',
                                style: AppTextStyles.labelSm(
                                  color: AppColors.error,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${o.customerName} • ${o.itemsSummary}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.bodySm(),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    TextButton(
                      onPressed: () =>
                          context.go('/admin/pengembalian?orderId=${o.id}'),
                      child: Text(
                        'Proses Kembali',
                        style: AppTextStyles.labelMd(color: AppColors.primary),
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(),
            ],
        ],
      ),
    );
  }

  Widget _buildTodayScheduleSection(
    BuildContext context,
    List<RentalOrder> queue,
  ) {
    return SectionCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Jadwal Ambil & Kembali Hari Ini',
                  style: AppTextStyles.titleSm(),
                ),
                InkWell(
                  onTap: () => context.go('/admin/pesanan'),
                  child: Text(
                    'Semua pesanan →',
                    style: AppTextStyles.labelMd(color: AppColors.primary),
                  ),
                ),
              ],
            ),
          ),
          const Divider(),
          if (queue.isEmpty)
            Padding(
              padding: const EdgeInsets.all(20),
              child: Text('Belum ada antrean hari ini.', style: AppTextStyles.bodySm()),
            )
          else
            for (final o in queue.take(5)) ...[
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  children: [
                    AppStatusBadge(
                      label: o.status == OrderStatus.readyForPickup
                          ? 'Ambil'
                          : 'Kembali',
                      tone: o.status == OrderStatus.readyForPickup
                          ? BadgeTone.success
                          : BadgeTone.neutral,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${o.id} • ${o.customerName}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.labelMd(),
                          ),
                          Text(
                            '${o.pickupScheduleTime} • ${o.totalUnits} unit • ${AppFormatters.rupiah(o.totalAmount)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.bodySm(),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (o.status == OrderStatus.readyForPickup)
                      AppPrimaryButton(
                        label: 'Serahkan',
                        compact: true,
                        fullWidth: false,
                        onPressed: () =>
                            context.push('/admin/pesanan/${o.id}'),
                      )
                    else
                      TextButton(
                        onPressed: () =>
                            context.go('/admin/pengembalian?orderId=${o.id}'),
                        child: Text(
                          'Cek Alat',
                          style: AppTextStyles.labelMd(color: AppColors.primary),
                        ),
                      ),
                  ],
                ),
              ),
              const Divider(),
            ],
        ],
      ),
    );
  }

  Widget _buildRevenueChartCard(List<Map<String, dynamic>> series) {
    return SectionCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Pendapatan Bulanan',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.titleSm(),
                    ),
                    Text(
                      '6 bulan terakhir (2026)',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.bodySm(),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const AppStatusBadge(
                label: 'Agu: Rp14,8 jt',
                tone: BadgeTone.success,
              ),
            ],
          ),
          const SizedBox(height: 22),
          SizedBox(
            height: 220,
            child: BarChart(
              BarChartData(
                maxY: 18,
                gridData: const FlGridData(show: false),
                borderData: FlBorderData(show: false),
                barTouchData: BarTouchData(
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipColor: (_) => AppColors.primary,
                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                      final m = series[group.x]['month'] as String;
                      return BarTooltipItem(
                        '$m: Rp${rod.toY.toStringAsFixed(1)} jt',
                        AppTextStyles.labelSm(color: AppColors.onPrimary),
                      );
                    },
                  ),
                ),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  leftTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (val, meta) {
                        final idx = val.toInt();
                        if (idx < 0 || idx >= series.length) {
                          return const SizedBox.shrink();
                        }
                        final isLast = idx == series.length - 1;
                        return Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            series[idx]['month'] as String,
                            style: AppTextStyles.labelSm(
                              color: isLast
                                  ? AppColors.primary
                                  : AppColors.onSurfaceVariant,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                barGroups: List.generate(series.length, (i) {
                  final value = (series[i]['value'] as num).toDouble();
                  final isCurrent = i == series.length - 1;
                  return BarChartGroupData(
                    x: i,
                    barRods: [
                      BarChartRodData(
                        toY: value,
                        width: 28,
                        color: isCurrent
                            ? AppColors.primary
                            : AppColors.surfaceContainer,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(6),
                        ),
                      ),
                    ],
                  );
                }),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _KpiCard extends StatelessWidget {
  const _KpiCard({
    required this.label,
    required this.value,
    required this.helper,
    this.highlightError = false,
    this.onTap,
  });

  final String label;
  final String value;
  final String helper;
  final bool highlightError;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      onTap: onTap,
      borderColor: highlightError ? AppColors.error : AppColors.outlineVariant,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.labelMd(
              color: highlightError
                  ? AppColors.error
                  : AppColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: AppTextStyles.headlineMd(
                color: highlightError ? AppColors.error : AppColors.onSurface,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            helper,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.bodySm(
              color: highlightError
                  ? AppColors.error
                  : AppColors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
