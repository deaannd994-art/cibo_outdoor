import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_assets.dart';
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

/// Halaman Verifikasi Pembayaran (`verifikasi_pembayaran_admin_desktop`):
/// Approve / Reject bukti transfer yang LANGSUNG mengubah status pesanan di sisi user + mengirim notifikasi.
class AdminVerificationScreen extends ConsumerStatefulWidget {
  const AdminVerificationScreen({super.key, this.initialOrderId});

  final String? initialOrderId;

  @override
  ConsumerState<AdminVerificationScreen> createState() =>
      _AdminVerificationScreenState();
}

class _AdminVerificationScreenState
    extends ConsumerState<AdminVerificationScreen> {
  final _searchCtrl = TextEditingController();
  final _reasonCtrl = TextEditingController();
  int _filterIdx = 0; // 0: Menunggu Cek, 1: Terverifikasi, 2: Ditolak, 3: Semua
  String? _selectedOrderId;

  static const List<String> _filters = [
    'Menunggu Cek',
    'Terverifikasi',
    'Ditolak',
    'Semua',
  ];

  @override
  void initState() {
    super.initState();
    _selectedOrderId = widget.initialOrderId;
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _reasonCtrl.dispose();
    super.dispose();
  }

  List<RentalOrder> _filtered(List<RentalOrder> orders) {
    final q = _searchCtrl.text.trim().toLowerCase();
    return orders.where((o) {
      if (q.isNotEmpty) {
        final ok = o.id.toLowerCase().contains(q) ||
            o.customerName.toLowerCase().contains(q);
        if (!ok) return false;
      }
      switch (_filterIdx) {
        case 0:
          return o.status == OrderStatus.waitingVerification;
        case 1:
          return o.status == OrderStatus.readyForPickup ||
              o.status == OrderStatus.rented ||
              o.status == OrderStatus.completed;
        case 2:
          return o.status == OrderStatus.rejected;
        default:
          return true;
      }
    }).toList();
  }

  void _approve(RentalOrder order) {
    ref.read(appStateProvider.notifier).approvePayment(order.id);
    _reasonCtrl.clear();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Pembayaran ${order.id} disetujui! Status pesanan pelanggan langsung berubah menjadi Siap Ambil.',
        ),
      ),
    );
  }

  void _reject(RentalOrder order) {
    final reason = _reasonCtrl.text.trim();
    if (reason.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Isi alasan penolakan terlebih dahulu sebelum menolak.'),
        ),
      );
      return;
    }
    ref.read(appStateProvider.notifier).rejectPayment(order.id, reason);
    _reasonCtrl.clear();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Bukti ${order.id} ditolak. Pelanggan akan menerima alasan & tombol upload ulang.',
        ),
      ),
    );
  }

  void _showZoomPhoto(RentalOrder order) {
    Uint8List? bytes;
    if (order.proofBase64 != null && order.proofBase64!.isNotEmpty) {
      try {
        bytes = base64Decode(order.proofBase64!);
      } catch (_) {
        bytes = null;
      }
    }
    showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Bukti Pembayaran ${order.id}',
                      style: AppTextStyles.titleSm()),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
            ),
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 500, maxWidth: 600),
              child: InteractiveViewer(
                child: bytes != null
                    ? Image.memory(bytes, fit: BoxFit.contain)
                    : Image.asset(
                        order.proofAsset ?? AppAssets.buktiTransferSample,
                        fit: BoxFit.contain,
                      ),
              ),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(appStateProvider);
    final isDesktop = AppResponsive.isDesktop(context);
    final waitingCount = state.orders
        .where((o) => o.status == OrderStatus.waitingVerification)
        .length;
    final list = _filtered(state.orders);

    RentalOrder? selectedOrder;
    if (_selectedOrderId != null) {
      selectedOrder = state.findOrder(_selectedOrderId!);
    }
    selectedOrder ??=
        list.isNotEmpty ? list.first : (state.orders.isNotEmpty ? state.orders.first : null);

    return AdminShellScaffold(
      currentRoute: '/admin/verifikasi',
      title: 'Verifikasi Pembayaran',
      subtitle: '$waitingCount bukti menunggu pengecekan',
      body: isDesktop
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Kiri: Tabel & Filter
                Expanded(
                  flex: 7,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(28, 8, 16, 24),
                    child: Column(
                      children: [
                        _buildFilterBar(),
                        const SizedBox(height: 14),
                        Expanded(
                          child: _buildOrdersList(
                            list,
                            selectedOrder?.id,
                            onSelect: (o) =>
                                setState(() => _selectedOrderId = o.id),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Kanan: Panel Cek Bukti Pembayaran (Drawer tetap)
                Container(
                  width: 390,
                  decoration: const BoxDecoration(
                    color: AppColors.surfaceContainerLowest,
                    border: Border(
                      left: BorderSide(color: AppColors.outlineVariant),
                    ),
                  ),
                  child: selectedOrder == null
                      ? const Center(child: Text('Pilih pesanan untuk dicek.'))
                      : _buildInspectionPanel(selectedOrder),
                ),
              ],
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.pageMargin),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildFilterBar(),
                  const SizedBox(height: 12),
                  if (list.isEmpty)
                    SectionCard(
                      child: Center(
                        child: Text(
                          'Tidak ada bukti pembayaran di kategori ini.',
                          style: AppTextStyles.bodySm(),
                        ),
                      ),
                    )
                  else
                    for (final o in list) ...[
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _VerificationRowTile(
                          order: o,
                          selected: selectedOrder?.id == o.id,
                          onTap: () => setState(() => _selectedOrderId = o.id),
                        ),
                      ),
                    ],
                  if (selectedOrder != null) ...[
                    const SizedBox(height: 8),
                    SectionCard(
                      padding: EdgeInsets.zero,
                      child: _buildInspectionPanel(selectedOrder, embedded: true),
                    ),
                  ],
                ],
              ),
            ),
    );
  }

  Widget _buildFilterBar() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: _searchCtrl,
          onChanged: (_) => setState(() {}),
          decoration: const InputDecoration(
            hintText: 'Cari kode pesanan atau penyewa...',
            prefixIcon: Icon(Icons.search),
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: List.generate(_filters.length, (i) {
            final active = _filterIdx == i;
            return ChoiceChip(
              label: Text(_filters[i]),
              selected: active,
              selectedColor: AppColors.primary,
              backgroundColor: AppColors.surfaceContainerLowest,
              side: BorderSide(
                color: active ? AppColors.primary : AppColors.outlineVariant,
              ),
              labelStyle: AppTextStyles.labelMd(
                color: active ? AppColors.onPrimary : AppColors.onSurface,
              ),
              onSelected: (_) => setState(() => _filterIdx = i),
            );
          }),
        ),
      ],
    );
  }

  Widget _buildOrdersList(
    List<RentalOrder> list,
    String? selectedId, {
    required ValueChanged<RentalOrder> onSelect,
  }) {
    if (list.isEmpty) {
      return Center(
        child: Text(
          'Tidak ada bukti pembayaran di filter ini.',
          style: AppTextStyles.bodyMd(color: AppColors.onSurfaceVariant),
        ),
      );
    }

    return ListView.separated(
      itemCount: list.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, i) {
        final o = list[i];
        return _VerificationRowTile(
          order: o,
          selected: selectedId == o.id,
          onTap: () => onSelect(o),
        );
      },
    );
  }

  Widget _buildInspectionPanel(RentalOrder order, {bool embedded = false}) {
    Uint8List? bytes;
    if (order.proofBase64 != null && order.proofBase64!.isNotEmpty) {
      try {
        bytes = base64Decode(order.proofBase64!);
      } catch (_) {
        bytes = null;
      }
    }

    final content = Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Cek Bukti Pembayaran', style: AppTextStyles.bodySm()),
                    Text(order.id, style: AppTextStyles.titleLg()),
                  ],
                ),
              ),
              AppStatusBadge.forOrderStatus(order.status),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(color: AppColors.outlineVariant),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${order.customerName} • ${order.paymentMethod.label}',
                        style: AppTextStyles.titleSm(),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        order.proofUploadedAt != null
                            ? 'Diunggah ${AppFormatters.dateTimeShort(order.proofUploadedAt!)}'
                            : 'Belum ada unggahan bukti',
                        style: AppTextStyles.bodySm(),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  AppFormatters.rupiah(order.totalAmount),
                  style: AppTextStyles.priceMd(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Text('Status Identitas', style: AppTextStyles.labelMd()),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: IdentityStatus.values.map((st) {
              final active = order.identityStatus == st;
              return InkWell(
                onTap: () => ref
                    .read(appStateProvider.notifier)
                    .updateOrderIdentityStatus(order.id, st),
                borderRadius: BorderRadius.circular(AppRadius.sm),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: active
                        ? AppColors.warningSurface
                        : AppColors.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                    border: Border.all(
                      color: active
                          ? AppColors.warning
                          : AppColors.outlineVariant,
                    ),
                  ),
                  child: Text(
                    st.label,
                    style: AppTextStyles.labelSm(
                      color:
                          active ? AppColors.warning : AppColors.onSurface,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Foto Bukti Pembayaran', style: AppTextStyles.labelMd()),
              TextButton.icon(
                onPressed: () => _showZoomPhoto(order),
                icon: const Icon(Icons.zoom_in, size: 16),
                label: const Text('Perbesar Foto'),
              ),
            ],
          ),
          const SizedBox(height: 6),
          InkWell(
            onTap: () => _showZoomPhoto(order),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.md),
              child: Container(
                height: 210,
                width: double.infinity,
                color: AppColors.surfaceContainerLow,
                child: bytes != null
                    ? Image.memory(bytes, fit: BoxFit.cover)
                    : Image.asset(
                        order.proofAsset ?? AppAssets.buktiTransferSample,
                        fit: BoxFit.cover,
                      ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Alasan penolakan (wajib diisi jika menolak)',
            style: AppTextStyles.labelMd(),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: _reasonCtrl,
            maxLines: 2,
            decoration: const InputDecoration(
              hintText: 'Contoh: Nominal tidak sesuai atau foto buram',
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: AppSecondaryButton(
                  label: 'Tolak Bukti',
                  destructive: true,
                  onPressed: () => _reject(order),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: AppPrimaryButton(
                  label: 'Setujui Pembayaran',
                  onPressed: () => _approve(order),
                ),
              ),
            ],
          ),
        ],
      ),
    );

    return embedded ? content : SingleChildScrollView(child: content);
  }
}

class _VerificationRowTile extends StatelessWidget {
  const _VerificationRowTile({
    required this.order,
    required this.selected,
    required this.onTap,
  });

  final RentalOrder order;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      onTap: onTap,
      color: selected
          ? AppColors.primaryContainer.withValues(alpha: 0.45)
          : AppColors.surfaceContainerLowest,
      borderColor: selected ? AppColors.primary : AppColors.outlineVariant,
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(order.id, style: AppTextStyles.titleSm()),
                Text(order.customerName, style: AppTextStyles.bodySm()),
              ],
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              order.paymentMethod.label,
              style: AppTextStyles.bodySm(color: AppColors.onSurface),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 8),
          AppStatusBadge.forOrderStatus(order.status),
          const SizedBox(width: 12),
          Text(
            AppFormatters.rupiah(order.totalAmount),
            style: AppTextStyles.priceSm(),
          ),
        ],
      ),
    );
  }
}
