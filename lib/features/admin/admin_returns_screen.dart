import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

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

/// Cek Pengembalian Barang adaptif (`pengembalian_barang` & `pengembalian_admin_desktop`).
class AdminReturnsScreen extends ConsumerStatefulWidget {
  const AdminReturnsScreen({super.key, this.initialOrderId});

  final String? initialOrderId;

  @override
  ConsumerState<AdminReturnsScreen> createState() => _AdminReturnsScreenState();
}

class _AdminReturnsScreenState extends ConsumerState<AdminReturnsScreen> {
  final ImagePicker _picker = ImagePicker();
  final _damageNoteCtrl = TextEditingController();
  String? _selectedOrderId;
  Map<String, ItemReturnCondition> _conditions = <String, ItemReturnCondition>{};
  bool _identityReturnedChecked = false;
  Uint8List? _damagePhotoBytes;

  @override
  void initState() {
    super.initState();
    _selectedOrderId = widget.initialOrderId;
  }

  @override
  void dispose() {
    _damageNoteCtrl.dispose();
    super.dispose();
  }

  void _initForOrder(RentalOrder order) {
    if (_selectedOrderId == order.id && _conditions.isNotEmpty) return;
    _selectedOrderId = order.id;
    _conditions = {
      for (final item in order.items) item.productId: item.returnCondition,
    };
    _damageNoteCtrl.text = order.damageNote;
    _identityReturnedChecked = false;
    _damagePhotoBytes = null;
  }

  int _computedDamageFee(RentalOrder order) {
    int fee = 0;
    for (final item in order.items) {
      final cond = _conditions[item.productId] ?? item.returnCondition;
      if (cond == ItemReturnCondition.damaged) {
        fee += 35000;
      } else if (cond == ItemReturnCondition.dirty) {
        fee += 15000;
      }
    }
    return fee;
  }

  Future<void> _pickDamagePhoto() async {
    try {
      final file = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1400,
        imageQuality: 85,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      setState(() => _damagePhotoBytes = bytes);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Menggunakan foto bukti kerusakan bawaan toko.'),
        ),
      );
    }
  }

  void _completeReturn(RentalOrder order) {
    final damageFee = _computedDamageFee(order);
    final updatedItems = order.items
        .map(
          (i) => i.copyWith(
            returnCondition: _conditions[i.productId] ?? i.returnCondition,
          ),
        )
        .toList();

    ref.read(appStateProvider.notifier).completeReturn(
          orderId: order.id,
          inspectedItems: updatedItems,
          damageFee: damageFee,
          damageNote: _damageNoteCtrl.text.trim(),
          damagePhotoBase64: _damagePhotoBytes != null
              ? base64Encode(_damagePhotoBytes!)
              : null,
        );

    final refund = (order.deposit - (order.lateFee + damageFee))
        .clamp(0, order.deposit);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Pengembalian ${order.id} selesai! Deposit cair ${AppFormatters.rupiah(refund)} & stok inventaris diperbarui.',
        ),
      ),
    );
    setState(() {
      _selectedOrderId = null;
      _conditions = {};
      _identityReturnedChecked = false;
      _damagePhotoBytes = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(appStateProvider);
    final isDesktop = AppResponsive.isDesktop(context);
    final activeReturnOrders = state.orders
        .where(
          (o) =>
              o.status == OrderStatus.overdue || o.status == OrderStatus.rented,
        )
        .toList();

    RentalOrder? currentOrder;
    if (_selectedOrderId != null) {
      for (final o in activeReturnOrders) {
        if (o.id == _selectedOrderId) {
          currentOrder = o;
          break;
        }
      }
    }
    currentOrder ??=
        activeReturnOrders.isNotEmpty ? activeReturnOrders.first : null;

    if (currentOrder != null) {
      _initForOrder(currentOrder);
    }

    return AdminShellScaffold(
      currentRoute: '/admin/pengembalian',
      title: 'Cek Pengembalian Alat',
      subtitle: currentOrder != null
          ? '${currentOrder.id} • ${currentOrder.customerName} • Jatuh tempo ${AppFormatters.dateShort(currentOrder.endDate)}'
          : 'Semua alat sewa telah dikembalikan',
      headerActions: currentOrder != null && currentOrder.overdueDays > 0
          ? [
              Padding(
                padding: EdgeInsets.only(right: isDesktop ? 0 : 12),
                child: Center(
                  child: AppStatusBadge(
                    label: 'Terlambat ${currentOrder.overdueDays} hari',
                    tone: BadgeTone.error,
                  ),
                ),
              ),
            ]
          : null,
      body: currentOrder == null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.check_circle_outline,
                      size: 48,
                      color: AppColors.primary,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Tidak ada alat yang menunggu pengembalian',
                      style: AppTextStyles.titleMd(),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Semua transaksi sewa aktif telah dicek dan diselesaikan.',
                      style: AppTextStyles.bodySm(),
                    ),
                  ],
                ),
              ),
            )
          : SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                isDesktop ? 28 : AppSpacing.pageMargin,
                8,
                isDesktop ? 28 : AppSpacing.pageMargin,
                AppSpacing.xl,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Selector pesanan aktif untuk cek pengembalian
                  if (activeReturnOrders.length > 1) ...[
                    SizedBox(
                      height: 44,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: activeReturnOrders.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 8),
                        itemBuilder: (context, i) {
                          final o = activeReturnOrders[i];
                          final selected = o.id == currentOrder!.id;
                          return ChoiceChip(
                            label: Text('${o.id} (${o.customerName})'),
                            selected: selected,
                            selectedColor: AppColors.primary,
                            labelStyle: AppTextStyles.labelMd(
                              color: selected
                                  ? AppColors.onPrimary
                                  : AppColors.onSurface,
                            ),
                            onSelected: (_) {
                              setState(() {
                                _selectedOrderId = null;
                                _conditions = {};
                              });
                              _initForOrder(o);
                            },
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 14),
                  ],
                  if (isDesktop)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 7,
                          child: _buildChecklistAndPhoto(currentOrder),
                        ),
                        const SizedBox(width: 20),
                        Expanded(
                          flex: 5,
                          child: _buildFineSummaryCard(currentOrder),
                        ),
                      ],
                    )
                  else ...[
                    _buildChecklistAndPhoto(currentOrder),
                    const SizedBox(height: 14),
                    _buildFineSummaryCard(currentOrder),
                  ],
                ],
              ),
            ),
    );
  }

  Widget _buildChecklistAndPhoto(RentalOrder order) {
    return Column(
      children: [
        SectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Checklist Kondisi Alat', style: AppTextStyles.titleMd()),
              const SizedBox(height: 14),
              for (final item in order.items) ...[
                Builder(
                  builder: (context) {
                    final cond =
                        _conditions[item.productId] ?? item.returnCondition;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  '${item.quantity}× ${item.productName}',
                                  style: AppTextStyles.titleSm(),
                                ),
                              ),
                              Text(
                                cond == ItemReturnCondition.damaged
                                    ? 'Ada Kerusakan'
                                    : cond == ItemReturnCondition.dirty
                                        ? 'Perlu Cuci'
                                        : 'Lengkap',
                                style: AppTextStyles.labelSm(
                                  color: cond == ItemReturnCondition.damaged
                                      ? AppColors.error
                                      : cond == ItemReturnCondition.dirty
                                          ? AppColors.warning
                                          : AppColors.primary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: ItemReturnCondition.values.map((c) {
                              final active = cond == c;
                              Color activeBg = AppColors.primaryContainer;
                              Color activeFg = AppColors.onPrimaryContainer;
                              Color activeBorder = AppColors.primary;
                              if (c == ItemReturnCondition.damaged) {
                                activeBg = AppColors.error;
                                activeFg = AppColors.onError;
                                activeBorder = AppColors.error;
                              } else if (c == ItemReturnCondition.dirty) {
                                activeBg = AppColors.warningSurface;
                                activeFg = AppColors.warning;
                                activeBorder = AppColors.warning;
                              }
                              return Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.only(right: 6),
                                  child: InkWell(
                                    onTap: () => setState(
                                      () => _conditions[item.productId] = c,
                                    ),
                                    borderRadius:
                                        BorderRadius.circular(AppRadius.sm),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 9,
                                      ),
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: active
                                            ? activeBg
                                            : AppColors.surfaceContainerLowest,
                                        borderRadius: BorderRadius.circular(
                                          AppRadius.sm,
                                        ),
                                        border: Border.all(
                                          color: active
                                              ? activeBorder
                                              : AppColors.outlineVariant,
                                        ),
                                      ),
                                      child: Text(
                                        c.label,
                                        style: AppTextStyles.labelMd(
                                          color: active
                                              ? activeFg
                                              : AppColors.onSurface,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 14),
        SectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Foto Bukti Kerusakan', style: AppTextStyles.titleSm()),
                  TextButton.icon(
                    onPressed: _pickDamagePhoto,
                    icon: const Icon(Icons.add_a_photo_outlined, size: 17),
                    label: const Text('Tambah Foto'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.md),
                child: SizedBox(
                  height: 185,
                  width: double.infinity,
                  child: _damagePhotoBytes != null
                      ? Image.memory(_damagePhotoBytes!, fit: BoxFit.cover)
                      : Image.asset(
                          order.damagePhotoAsset ??
                              AppAssets.buktiKerusakanSample,
                          fit: BoxFit.cover,
                        ),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _damageNoteCtrl,
                decoration: const InputDecoration(
                  hintText: 'Catatan kondisi atau kerusakan (opsional)',
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFineSummaryCard(RentalOrder order) {
    final damageFee = _computedDamageFee(order);
    final totalFine = order.lateFee + damageFee;
    final refund = (order.deposit - totalFine).clamp(0, order.deposit);

    return SectionCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Denda Otomatis & Deposit', style: AppTextStyles.titleMd()),
          const Divider(height: 22),
          _feeRow(
            'Denda terlambat (${order.overdueDays} hr × Rp45.000)',
            AppFormatters.rupiah(order.lateFee),
            isError: order.lateFee > 0,
          ),
          const SizedBox(height: 8),
          _feeRow(
            'Biaya perbaikan / cuci',
            AppFormatters.rupiah(damageFee),
            isError: damageFee > 0,
          ),
          const Divider(height: 20),
          _feeRow(
            'Total potongan denda',
            AppFormatters.rupiah(totalFine),
            isError: totalFine > 0,
            bold: true,
          ),
          const SizedBox(height: 8),
          _feeRow('Deposit ditahan', AppFormatters.rupiah(order.deposit)),
          const Divider(height: 22),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Sisa Deposit Dikembalikan', style: AppTextStyles.titleSm()),
              Text(
                AppFormatters.rupiah(refund),
                style: AppTextStyles.priceLg(color: AppColors.primary),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Identitas ditahan toko:', style: AppTextStyles.bodySm()),
                AppStatusBadge(
                  label: order.identityType ?? 'KTP',
                  tone: BadgeTone.success,
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            activeColor: AppColors.primary,
            value: _identityReturnedChecked,
            onChanged: (v) =>
                setState(() => _identityReturnedChecked = v ?? false),
            title: Text(
              'Identitas sudah dikembalikan ke pelanggan',
              style: AppTextStyles.bodyMd(),
            ),
          ),
          const SizedBox(height: 14),
          AppPrimaryButton(
            label: 'Selesaikan & Cairkan ${AppFormatters.rupiah(refund)}',
            onPressed:
                _identityReturnedChecked ? () => _completeReturn(order) : null,
          ),
        ],
      ),
    );
  }

  Widget _feeRow(
    String label,
    String value, {
    bool isError = false,
    bool bold = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Text(
            label,
            style: bold
                ? AppTextStyles.titleSm()
                : AppTextStyles.bodyMd(color: AppColors.onSurfaceVariant),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          value,
          style: AppTextStyles.priceSm(
            color: isError ? AppColors.error : AppColors.onSurface,
          ),
        ),
      ],
    );
  }
}
