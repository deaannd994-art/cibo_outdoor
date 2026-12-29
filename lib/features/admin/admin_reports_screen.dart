import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/responsive.dart';
import '../../shared/models/product.dart';
import '../../shared/providers/app_providers.dart';
import '../../shared/widgets/app_buttons.dart';
import '../../shared/widgets/app_shell.dart';
import '../../shared/widgets/section_card.dart';

/// Laporan Pendapatan Admin adaptif (`laporan` & `laporan_admin_desktop`) dengan `fl_chart` & Ekspor CSV.
class AdminReportsScreen extends ConsumerStatefulWidget {
  const AdminReportsScreen({super.key});

  @override
  ConsumerState<AdminReportsScreen> createState() => _AdminReportsScreenState();
}

class _AdminReportsScreenState extends ConsumerState<AdminReportsScreen> {
  DateTime _startDate = DateTime(2026, 8, 1);
  DateTime _endDate = DateTime(2026, 8, 17);

  Future<void> _pickPeriod() async {
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2025, 1, 1),
      lastDate: DateTime(2028, 12, 31),
      initialDateRange: DateTimeRange(start: _startDate, end: _endDate),
      helpText: 'Pilih Rentang Tanggal Laporan',
    );
    if (range != null) {
      setState(() {
        _startDate = range.start;
        _endDate = range.end;
      });
    }
  }

  void _exportCsv(List<Product> rankedProducts) {
    final buf = StringBuffer()
      ..writeln('Nama Barang,Kategori,Frekuensi Sewa,Total Hari,Pendapatan');
    for (final p in rankedProducts) {
      final totalDays = p.rentCount * 3;
      final revenue = p.pricePerDay * totalDays;
      buf.writeln(
        '"${p.name}","${p.category}",${p.rentCount},$totalDays,$revenue',
      );
    }
    Clipboard.setData(ClipboardData(text: buf.toString()));
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Ekspor CSV Berhasil', style: AppTextStyles.titleLg()),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Data laporan periode ${AppFormatters.dateRange(_startDate, _endDate)} telah disalin dalam format CSV:',
                style: AppTextStyles.bodySm(),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  border: Border.all(color: AppColors.outlineVariant),
                ),
                child: SelectableText(
                  buf.toString(),
                  style: AppTextStyles.bodySm(color: AppColors.onSurface),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(appStateProvider);
    final repo = ref.watch(ciboRepositoryProvider);
    final isDesktop = AppResponsive.isDesktop(context);

    final ranked = List<Product>.from(state.products)
      ..sort((a, b) => b.rentCount.compareTo(a.rentCount));
    final topProducts = ranked.take(6).toList();
    final totalOrderRevenue =
        state.orders.fold<int>(0, (sum, o) => sum + o.subtotal);
    final totalFines =
        state.orders.fold<int>(0, (sum, o) => sum + o.totalFine);
    final displayedRevenue = 8450000 + (totalOrderRevenue > 1800000 ? totalOrderRevenue - 1800000 : 0);
    final displayedFines = 215000 + totalFines;
    final avgOrder = state.orders.isEmpty
        ? 248500
        : (totalOrderRevenue ~/ state.orders.length);

    final series = repo.monthlyRevenueSeries();

    return AdminShellScaffold(
      currentRoute: '/admin/laporan',
      title: 'Laporan Pendapatan',
      subtitle: 'Kuningan • Periode ${AppFormatters.dateRange(_startDate, _endDate)}',
      headerActions: [
        OutlinedButton.icon(
          onPressed: _pickPeriod,
          icon: const Icon(Icons.date_range_outlined, size: 16),
          label: Text(AppFormatters.dateRange(_startDate, _endDate)),
        ),
        const SizedBox(width: 8),
        Padding(
          padding: EdgeInsets.only(right: isDesktop ? 0 : 12),
          child: AppPrimaryButton(
            label: 'Ekspor CSV',
            icon: Icons.download_outlined,
            fullWidth: false,
            compact: true,
            onPressed: () => _exportCsv(topProducts),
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
            // KPI Ringkasan
            LayoutBuilder(
              builder: (context, constraints) {
                final cols = isDesktop ? 3 : 1;
                if (cols == 1) {
                  return Column(
                    children: [
                      _ReportMetricCard(
                        title: 'Total Pendapatan Sewa',
                        value: AppFormatters.rupiah(displayedRevenue),
                        subtitle: '${state.orders.length + 27} transaksi lunas',
                      ),
                      const SizedBox(height: 10),
                      _ReportMetricCard(
                        title: 'Denda & Perbaikan',
                        value: AppFormatters.rupiah(displayedFines),
                        subtitle: '3 kasus tercatat',
                      ),
                      const SizedBox(height: 10),
                      _ReportMetricCard(
                        title: 'Rata-rata Nilai Pesanan',
                        value: AppFormatters.rupiah(avgOrder),
                        subtitle: 'Durasi rata-rata 2,8 hari',
                      ),
                    ],
                  );
                }
                return Row(
                  children: [
                    Expanded(
                      child: _ReportMetricCard(
                        title: 'Total Pendapatan Sewa',
                        value: AppFormatters.rupiah(displayedRevenue),
                        subtitle: '${state.orders.length + 27} transaksi lunas',
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: _ReportMetricCard(
                        title: 'Denda & Perbaikan',
                        value: AppFormatters.rupiah(displayedFines),
                        subtitle: '3 kasus tercatat',
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: _ReportMetricCard(
                        title: 'Rata-rata Nilai Pesanan',
                        value: AppFormatters.rupiah(avgOrder),
                        subtitle: 'Durasi rata-rata 2,8 hari',
                      ),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 18),

            // Grafik Tren Pendapatan (fl_chart LineChart)
            SectionCard(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Tren Pendapatan 6 Bulan Terakhir (Juta Rp)',
                    style: AppTextStyles.titleSm(),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 190,
                    child: LineChart(
                      LineChartData(
                        minY: 0,
                        maxY: 18,
                        gridData: FlGridData(
                          show: true,
                          drawVerticalLine: false,
                          horizontalInterval: 6,
                          getDrawingHorizontalLine: (_) => const FlLine(
                            color: AppColors.outlineVariant,
                            strokeWidth: 1,
                          ),
                        ),
                        borderData: FlBorderData(show: false),
                        titlesData: FlTitlesData(
                          topTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          rightTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          leftTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 34,
                              interval: 6,
                              getTitlesWidget: (v, _) => Text(
                                '${v.toInt()} jt',
                                style: AppTextStyles.bodySm(),
                              ),
                            ),
                          ),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              getTitlesWidget: (v, _) {
                                final idx = v.toInt();
                                if (idx < 0 || idx >= series.length) {
                                  return const SizedBox.shrink();
                                }
                                return Padding(
                                  padding: const EdgeInsets.only(top: 6),
                                  child: Text(
                                    series[idx]['month'] as String,
                                    style: AppTextStyles.labelSm(),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                        lineBarsData: [
                          LineChartBarData(
                            spots: List.generate(
                              series.length,
                              (i) => FlSpot(
                                i.toDouble(),
                                (series[i]['value'] as num).toDouble(),
                              ),
                            ),
                            isCurved: true,
                            color: AppColors.primary,
                            barWidth: 3,
                            dotData: const FlDotData(show: true),
                            belowBarData: BarAreaData(
                              show: true,
                              color: AppColors.primaryContainer
                                  .withValues(alpha: 0.45),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Barang Paling Sering Disewa
            SectionCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Barang Paling Sering Disewa',
                          style: AppTextStyles.titleSm(),
                        ),
                        Text(
                          'Periode ${AppFormatters.dateRange(_startDate, _endDate)}',
                          style: AppTextStyles.bodySm(),
                        ),
                      ],
                    ),
                  ),
                  const Divider(),
                  if (isDesktop)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      color: AppColors.surfaceContainerLow,
                      child: Row(
                        children: [
                          Expanded(
                            flex: 4,
                            child: Text(
                              'Nama Barang',
                              style: AppTextStyles.labelSm(),
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: Text(
                              'Kategori',
                              style: AppTextStyles.labelSm(),
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: Text(
                              'Frekuensi Sewa',
                              style: AppTextStyles.labelSm(),
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: Text(
                              'Total Hari',
                              style: AppTextStyles.labelSm(),
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: Text(
                              'Pendapatan',
                              textAlign: TextAlign.right,
                              style: AppTextStyles.labelSm(),
                            ),
                          ),
                        ],
                      ),
                    ),
                  for (final p in topProducts) ...[
                    Builder(
                      builder: (context) {
                        final totalDays = p.rentCount * 3;
                        final rev = p.pricePerDay * totalDays;
                        return Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          child: isDesktop
                              ? Row(
                                  children: [
                                    Expanded(
                                      flex: 4,
                                      child: Text(
                                        p.name,
                                        style: AppTextStyles.titleSm(),
                                      ),
                                    ),
                                    Expanded(
                                      flex: 2,
                                      child: Text(
                                        p.category,
                                        style: AppTextStyles.bodyMd(),
                                      ),
                                    ),
                                    Expanded(
                                      flex: 2,
                                      child: Text(
                                        '${p.rentCount} kali',
                                        style: AppTextStyles.bodyMd(),
                                      ),
                                    ),
                                    Expanded(
                                      flex: 2,
                                      child: Text(
                                        '$totalDays hari',
                                        style: AppTextStyles.bodyMd(),
                                      ),
                                    ),
                                    Expanded(
                                      flex: 2,
                                      child: Text(
                                        AppFormatters.rupiah(rev),
                                        textAlign: TextAlign.right,
                                        style: AppTextStyles.priceSm(),
                                      ),
                                    ),
                                  ],
                                )
                              : Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            p.name,
                                            style: AppTextStyles.titleSm(),
                                          ),
                                          Text(
                                            '${p.rentCount} kali sewa • $totalDays hari total',
                                            style: AppTextStyles.bodySm(),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Text(
                                      AppFormatters.rupiah(rev),
                                      style: AppTextStyles.priceSm(),
                                    ),
                                  ],
                                ),
                        );
                      },
                    ),
                    const Divider(),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReportMetricCard extends StatelessWidget {
  const _ReportMetricCard({
    required this.title,
    required this.value,
    required this.subtitle,
  });

  final String title;
  final String value;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTextStyles.bodySm()),
          const SizedBox(height: 6),
          Text(value, style: AppTextStyles.headlineMd()),
          const SizedBox(height: 4),
          Text(subtitle, style: AppTextStyles.bodySm()),
        ],
      ),
    );
  }
}
