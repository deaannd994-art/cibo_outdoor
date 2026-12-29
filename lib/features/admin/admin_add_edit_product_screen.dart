import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/constants/app_assets.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/validators.dart';
import '../../shared/models/product.dart';
import '../../shared/providers/app_providers.dart';
import '../../shared/widgets/app_buttons.dart';
import '../../shared/widgets/app_shell.dart';
import '../../shared/widgets/app_text_field.dart';
import '../../shared/widgets/product_card.dart';
import '../../shared/widgets/section_card.dart';

/// Halaman Tambah & Edit Barang (`tambah_edit_barang`) dengan CRUD lengkap.
class AdminAddEditProductScreen extends ConsumerStatefulWidget {
  const AdminAddEditProductScreen({super.key, this.productId});

  final String? productId;

  @override
  ConsumerState<AdminAddEditProductScreen> createState() =>
      _AdminAddEditProductScreenState();
}

class _AdminAddEditProductScreenState
    extends ConsumerState<AdminAddEditProductScreen> {
  final _formKey = GlobalKey<FormState>();
  final _picker = ImagePicker();

  final _nameCtrl = TextEditingController();
  final _skuCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _totalStockCtrl = TextEditingController();
  final _availStockCtrl = TextEditingController();
  final _capacityCtrl = TextEditingController();
  final _weightCtrl = TextEditingController();
  final _conditionCtrl = TextEditingController();

  String _category = 'Tenda';
  ProductUnitStatus _status = ProductUnitStatus.available;
  String _selectedAsset = AppAssets.tendaDome4p;
  String? _customImageBase64;
  bool _initialized = false;

  bool get _isEdit => widget.productId != null;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _skuCtrl.dispose();
    _priceCtrl.dispose();
    _totalStockCtrl.dispose();
    _availStockCtrl.dispose();
    _capacityCtrl.dispose();
    _weightCtrl.dispose();
    _conditionCtrl.dispose();
    super.dispose();
  }

  void _initIfNeeded(Product? existing) {
    if (_initialized) return;
    _initialized = true;
    if (existing != null) {
      _nameCtrl.text = existing.name;
      _skuCtrl.text = existing.sku;
      _priceCtrl.text = existing.pricePerDay.toString();
      _totalStockCtrl.text = existing.totalStock.toString();
      _availStockCtrl.text = existing.availableStock.toString();
      _capacityCtrl.text = existing.capacityLabel;
      _weightCtrl.text = existing.weight;
      _conditionCtrl.text = existing.conditionNote;
      _category = existing.category;
      _status = existing.status;
      _selectedAsset = existing.imageAsset;
      _customImageBase64 = existing.customImageBase64;
    } else {
      _skuCtrl.text =
          'CBO-${DateTime.now().millisecondsSinceEpoch.toString().substring(9)}';
      _priceCtrl.text = '25000';
      _totalStockCtrl.text = '5';
      _availStockCtrl.text = '5';
      _capacityCtrl.text = '2 Orang';
      _weightCtrl.text = '1,5 kg';
      _conditionCtrl.text =
          'Kondisi bersih, sudah dicek kelengkapan dan siap pakai di gunung.';
    }
  }

  Future<void> _pickPhoto() async {
    try {
      final file = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1200,
        imageQuality: 85,
      );
      if (file == null) return;
      final Uint8List bytes = await file.readAsBytes();
      setState(() => _customImageBase64 = base64Encode(bytes));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih foto dari preset aset di bawah.')),
      );
    }
  }

  void _save(Product? existing) {
    if (!_formKey.currentState!.validate()) return;
    final price =
        int.parse(_priceCtrl.text.replaceAll('.', '').trim());
    final total = int.parse(_totalStockCtrl.text.trim());
    final avail =
        int.parse(_availStockCtrl.text.trim()).clamp(0, total);

    final product = Product(
      id: existing?.id ?? 'p-${DateTime.now().millisecondsSinceEpoch}',
      sku: _skuCtrl.text.trim().toUpperCase(),
      name: _nameCtrl.text.trim(),
      category: _category,
      pricePerDay: price,
      availableStock: avail,
      totalStock: total,
      imageAsset: _selectedAsset,
      capacityLabel: _capacityCtrl.text.trim().isEmpty
          ? 'Standar'
          : _capacityCtrl.text.trim(),
      weight:
          _weightCtrl.text.trim().isEmpty ? '1,2 kg' : _weightCtrl.text.trim(),
      materialSpec: existing?.materialSpec ?? 'Material Outdoor Tahan Air',
      frameSpec: existing?.frameSpec ?? 'Kelengkapan Standar Basecamp',
      packSize: existing?.packSize ?? '40 × 18 cm',
      conditionNote: _conditionCtrl.text.trim(),
      status: _status,
      isPopular: existing?.isPopular ?? false,
      rentCount: existing?.rentCount ?? 0,
      customImageBase64: _customImageBase64,
    );

    final notifier = ref.read(appStateProvider.notifier);
    if (_isEdit) {
      notifier.updateProduct(product);
    } else {
      notifier.addProduct(product);
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _isEdit
              ? 'Perubahan ${product.name} berhasil disimpan.'
              : '${product.name} ditambahkan ke inventaris & katalog.',
        ),
      ),
    );
    context.pop();
  }

  void _confirmDelete(Product existing) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Hapus ${existing.name}?', style: AppTextStyles.titleLg()),
        content: Text(
          'Barang akan dihapus dari katalog toko. Riwayat transaksi lama tetap tersimpan.',
          style: AppTextStyles.bodyMd(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () {
              ref.read(appStateProvider.notifier).deleteProduct(existing.id);
              Navigator.pop(ctx);
              context.pop();
            },
            child: const Text('Ya, Hapus'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(appStateProvider);
    final existing =
        widget.productId != null ? state.findProduct(widget.productId!) : null;
    _initIfNeeded(existing);

    const presetAssets = <Map<String, String>>[
      {'label': 'Tenda', 'asset': AppAssets.tendaDome4p},
      {'label': 'Carrier', 'asset': AppAssets.carrier60l},
      {'label': 'Sleeping Bag', 'asset': AppAssets.sleepingBagPolar},
      {'label': 'Kompor', 'asset': AppAssets.komporPortable},
      {'label': 'Trekking Pole', 'asset': AppAssets.trekkingPole},
      {'label': 'Jaket', 'asset': AppAssets.jaketGunung},
    ];

    return AdminShellScaffold(
      currentRoute: '/admin/barang',
      title: _isEdit ? 'Edit Barang' : 'Tambah Barang Baru',
      subtitle: _isEdit ? existing?.sku : 'Tambahkan perlengkapan ke katalog',
      headerActions: [
        if (_isEdit && existing != null)
          TextButton.icon(
            onPressed: () => _confirmDelete(existing),
            icon: const Icon(Icons.delete_outline, color: AppColors.error),
            label: Text(
              'Hapus',
              style: AppTextStyles.labelMd(color: AppColors.error),
            ),
          ),
      ],
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.pageMargin),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Foto Alat
                  SectionCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Foto Alat', style: AppTextStyles.titleSm()),
                            TextButton.icon(
                              onPressed: _pickPhoto,
                              icon: const Icon(
                                Icons.photo_library_outlined,
                                size: 17,
                              ),
                              label: const Text('Ganti Foto'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              width: 112,
                              height: 112,
                              child: ProductImageView(
                                imageAsset: _selectedAsset,
                                customBase64: _customImageBase64,
                                borderRadius: AppRadius.md,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Atau pilih foto katalog bawaan:',
                                    style: AppTextStyles.bodySm(),
                                  ),
                                  const SizedBox(height: 8),
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 6,
                                    children: presetAssets.map((p) {
                                      final active =
                                          _customImageBase64 == null &&
                                              _selectedAsset == p['asset'];
                                      return ChoiceChip(
                                        label: Text(p['label']!),
                                        selected: active,
                                        selectedColor:
                                            AppColors.primaryContainer,
                                        onSelected: (_) {
                                          setState(() {
                                            _customImageBase64 = null;
                                            _selectedAsset = p['asset']!;
                                          });
                                        },
                                      );
                                    }).toList(),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Informasi Dasar
                  SectionCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppTextField(
                          label: 'Nama Alat',
                          controller: _nameCtrl,
                          hintText: 'Contoh: Tenda Dome 4 Orang',
                          validator: (v) =>
                              AppValidators.requiredField(v, 'Nama alat'),
                        ),
                        const SizedBox(height: 14),
                        Text('Kategori', style: AppTextStyles.labelMd()),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: AppConstants.productCategories.map((cat) {
                            final active = _category == cat;
                            return ChoiceChip(
                              label: Text(cat),
                              selected: active,
                              selectedColor: AppColors.primary,
                              labelStyle: AppTextStyles.labelMd(
                                color: active
                                    ? AppColors.onPrimary
                                    : AppColors.onSurface,
                              ),
                              onSelected: (_) =>
                                  setState(() => _category = cat),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: AppTextField(
                                label: 'Kode SKU',
                                controller: _skuCtrl,
                                validator: (v) =>
                                    AppValidators.requiredField(v, 'SKU'),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: AppTextField(
                                label: 'Harga/Hari (Rp)',
                                controller: _priceCtrl,
                                keyboardType: TextInputType.number,
                                validator: (v) =>
                                    AppValidators.positiveInt(v, 'Harga'),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: AppTextField(
                                label: 'Total Stok',
                                controller: _totalStockCtrl,
                                keyboardType: TextInputType.number,
                                validator: (v) =>
                                    AppValidators.positiveInt(v, 'Total stok'),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: AppTextField(
                                label: 'Stok Tersedia',
                                controller: _availStockCtrl,
                                keyboardType: TextInputType.number,
                                validator: (v) {
                                  final n = int.tryParse((v ?? '').trim());
                                  if (n == null || n < 0) {
                                    return 'Masukkan angka >= 0';
                                  }
                                  return null;
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: AppTextField(
                                label: 'Kapasitas',
                                controller: _capacityCtrl,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: AppTextField(
                                label: 'Berat Kemas',
                                controller: _weightCtrl,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Text('Status Unit', style: AppTextStyles.labelMd()),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          children: ProductUnitStatus.values.map((st) {
                            final active = _status == st;
                            return ChoiceChip(
                              label: Text(st.label),
                              selected: active,
                              selectedColor: AppColors.primary,
                              labelStyle: AppTextStyles.labelMd(
                                color: active
                                    ? AppColors.onPrimary
                                    : AppColors.onSurface,
                              ),
                              onSelected: (_) => setState(() => _status = st),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 14),
                        AppTextField(
                          label: 'Catatan Kondisi & Kelengkapan',
                          controller: _conditionCtrl,
                          maxLines: 3,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  AppPrimaryButton(
                    label: _isEdit
                        ? 'Simpan Perubahan Barang'
                        : 'Simpan Barang Baru',
                    onPressed: () => _save(existing),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
