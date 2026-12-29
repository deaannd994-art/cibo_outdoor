import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/responsive.dart';
import '../../shared/models/customer.dart';
import '../../shared/models/rental_order.dart';
import '../../shared/providers/app_providers.dart';
import '../../shared/widgets/app_buttons.dart';
import '../../shared/widgets/app_shell.dart';
import '../../shared/widgets/app_status_badge.dart';
import '../../shared/widgets/section_card.dart';

/// Data Pelanggan Admin adaptif (`data_pelanggan` & `data_pelanggan_admin_desktop`).
class AdminCustomersScreen extends ConsumerStatefulWidget {
  const AdminCustomersScreen({super.key});

  @override
  ConsumerState<AdminCustomersScreen> createState() =>
      _AdminCustomersScreenState();
}

class _AdminCustomersScreenState extends ConsumerState<AdminCustomersScreen> {
  final _searchCtrl = TextEditingController();
  String _statusFilter = 'Semua';
  String? _selectedCustomerId;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  BadgeTone _toneForStatus(String status) {
    final s = status.toLowerCase();
    if (s.contains('terlambat')) return BadgeTone.error;
    if (s.contains('sedang') || s.contains('siap')) return BadgeTone.success;
    if (s.contains('menunggu')) return BadgeTone.warning;
    return BadgeTone.neutral;
  }

  void _showMobileCustomerDetail(
    Customer customer,
    List<RentalOrder> history,
  ) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: SingleChildScrollView(
            child: _buildProfilePanel(customer, history, embedded: true),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(appStateProvider);
    final isDesktop = AppResponsive.isDesktop(context);
    final query = _searchCtrl.text.trim().toLowerCase();

    final customers = state.customers.where((c) {
      if (query.isNotEmpty) {
        final ok = c.name.toLowerCase().contains(query) ||
            c.phone.toLowerCase().contains(query) ||
            c.email.toLowerCase().contains(query);
        if (!ok) return false;
      }
      if (_statusFilter != 'Semua' &&
          !c.statusLabel.toLowerCase().contains(_statusFilter.toLowerCase())) {
        return false;
      }
      return true;
    }).toList();

    Customer? selected;
    if (_selectedCustomerId != null) {
      for (final c in customers) {
        if (c.id == _selectedCustomerId) {
          selected = c;
          break;
        }
      }
    }
    selected ??= customers.isNotEmpty ? customers.first : null;

    List<RentalOrder> historyFor(Customer c) {
      return state.orders
          .where(
            (o) =>
                o.customerId == c.id ||
                o.customerName.toLowerCase() == c.name.toLowerCase(),
          )
          .toList();
    }

    return AdminShellScaffold(
      currentRoute: '/admin/pelanggan',
      title: 'Data Pelanggan',
      subtitle: '${state.customers.length} pelanggan terdaftar',
      headerActions: [
        if (!isDesktop)
          TextButton(
            onPressed: () => context.go('/admin/laporan'),
            child: const Text('Laporan →'),
          ),
      ],
      body: isDesktop
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 7,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(28, 8, 16, 24),
                    child: Column(
                      children: [
                        _buildFilters(),
                        const SizedBox(height: 12),
                        Expanded(
                          child: _buildCustomersList(
                            customers,
                            selected?.id,
                            onSelect: (c) =>
                                setState(() => _selectedCustomerId = c.id),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Container(
                  width: 360,
                  decoration: const BoxDecoration(
                    color: AppColors.surfaceContainerLowest,
                    border: Border(
                      left: BorderSide(color: AppColors.outlineVariant),
                    ),
                  ),
                  child: selected == null
                      ? const Center(child: Text('Pilih pelanggan'))
                      : _buildProfilePanel(selected, historyFor(selected)),
                ),
              ],
            )
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.pageMargin,
                    8,
                    AppSpacing.pageMargin,
                    10,
                  ),
                  child: _buildFilters(),
                ),
                Expanded(
                  child: _buildCustomersList(
                    customers,
                    null,
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.pageMargin,
                      0,
                      AppSpacing.pageMargin,
                      AppSpacing.xl,
                    ),
                    onSelect: (c) =>
                        _showMobileCustomerDetail(c, historyFor(c)),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildFilters() {
    const statuses = ['Semua', 'Sedang Sewa', 'Terlambat', 'Selesai', 'Baru'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: _searchCtrl,
          onChanged: (_) => setState(() {}),
          decoration: const InputDecoration(
            hintText: 'Cari nama, nomor WhatsApp, atau email...',
            prefixIcon: Icon(Icons.search),
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: statuses.map((s) {
            final active = _statusFilter == s;
            return ChoiceChip(
              label: Text(s),
              selected: active,
              selectedColor: AppColors.primary,
              backgroundColor: AppColors.surfaceContainerLowest,
              side: BorderSide(
                color: active ? AppColors.primary : AppColors.outlineVariant,
              ),
              labelStyle: AppTextStyles.labelMd(
                color: active ? AppColors.onPrimary : AppColors.onSurface,
              ),
              onSelected: (_) => setState(() => _statusFilter = s),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildCustomersList(
    List<Customer> customers,
    String? selectedId, {
    required ValueChanged<Customer> onSelect,
    EdgeInsetsGeometry padding = EdgeInsets.zero,
  }) {
    if (customers.isEmpty) {
      return Center(
        child: Text(
          'Tidak ada pelanggan yang cocok.',
          style: AppTextStyles.bodyMd(color: AppColors.onSurfaceVariant),
        ),
      );
    }

    return ListView.separated(
      padding: padding,
      itemCount: customers.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, i) {
        final c = customers[i];
        final isSelected = selectedId == c.id;
        return SectionCard(
          onTap: () => onSelect(c),
          color: isSelected
              ? AppColors.primaryContainer.withValues(alpha: 0.4)
              : AppColors.surfaceContainerLowest,
          borderColor:
              isSelected ? AppColors.primary : AppColors.outlineVariant,
          child: Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: AppColors.primaryContainer,
                child: Text(
                  c.initials,
                  style: AppTextStyles.labelMd(
                    color: AppColors.onPrimaryContainer,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(c.name, style: AppTextStyles.titleSm()),
                    Text(
                      '${c.phone} • ${c.totalRentals}× sewa',
                      style: AppTextStyles.bodySm(),
                    ),
                  ],
                ),
              ),
              AppStatusBadge(
                label: c.statusLabel,
                tone: _toneForStatus(c.statusLabel),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildProfilePanel(
    Customer customer,
    List<RentalOrder> history, {
    bool embedded = false,
  }) {
    final content = Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Profil Pelanggan', style: AppTextStyles.bodySm()),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: Text(customer.name, style: AppTextStyles.titleLg()),
              ),
              AppStatusBadge(
                label: customer.statusLabel,
                tone: _toneForStatus(customer.statusLabel),
              ),
            ],
          ),
          const Divider(height: 24),
          _kv('WhatsApp', customer.phone),
          const SizedBox(height: 8),
          _kv('Email', customer.email),
          const SizedBox(height: 8),
          _kv('Total transaksi', '${customer.totalRentals}× sewa'),
          const SizedBox(height: 8),
          _kv('Terdaftar sejak', customer.joinedLabel),
          const Divider(height: 24),
          Text('Riwayat Sewa', style: AppTextStyles.titleSm()),
          const SizedBox(height: 10),
          if (history.isEmpty)
            Text('Belum memiliki transaksi.', style: AppTextStyles.bodySm())
          else
            for (final o in history) ...[
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: SectionCard(
                  padding: const EdgeInsets.all(12),
                  color: AppColors.surfaceContainerLow,
                  onTap: () => context.push('/admin/pesanan/${o.id}'),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(o.id, style: AppTextStyles.labelMd()),
                            Text(
                              '${AppFormatters.dateRange(o.startDate, o.endDate)} • ${o.totalUnits} alat',
                              style: AppTextStyles.bodySm(),
                            ),
                          ],
                        ),
                      ),
                      AppStatusBadge.forOrderStatus(o.status),
                    ],
                  ),
                ),
              ),
            ],
          const SizedBox(height: 16),
          AppForestButton(
            label: 'Hubungi via WhatsApp',
            icon: Icons.chat_outlined,
            fullWidth: true,
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Membuka WhatsApp ke ${customer.name} (${customer.phone}).',
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
    return embedded ? content : SingleChildScrollView(child: content);
  }

  Widget _kv(String k, String v) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(k, style: AppTextStyles.bodySm()),
        Flexible(
          child: Text(
            v,
            textAlign: TextAlign.right,
            style: AppTextStyles.labelMd(),
          ),
        ),
      ],
    );
  }
}
