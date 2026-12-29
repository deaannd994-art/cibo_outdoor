import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/responsive.dart';
import '../../shared/models/product.dart';
import '../../shared/providers/app_providers.dart';
import '../../shared/widgets/app_buttons.dart';
import '../../shared/widgets/app_shell.dart';
import '../../shared/widgets/product_card.dart';
import '../../shared/widgets/section_card.dart';

enum CatalogSort {
  popular('Paling Populer'),
  lowestPrice('Harga Terendah'),
  highestPrice('Harga Tertinggi');

  const CatalogSort(this.label);
  final String label;
}

/// Halaman Katalog adaptif (`katalog`, `katalog_desktop`, `filter_katalog`, `pencarian_kosong`).
class CatalogScreen extends ConsumerStatefulWidget {
  const CatalogScreen({
    super.key,
    this.initialQuery = '',
    this.initialCategory,
  });

  final String initialQuery;
  final String? initialCategory;

  @override
  ConsumerState<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends ConsumerState<CatalogScreen> {
  late final TextEditingController _searchCtrl;
  final Set<String> _selectedCategories = <String>{};
  int _minPrice = 0;
  int _maxPrice = 100000;
  String? _capacityFilter;
  bool _onlyAvailable = true;
  CatalogSort _sort = CatalogSort.popular;

  @override
  void initState() {
    super.initState();
    _searchCtrl = TextEditingController(text: widget.initialQuery);
    if (widget.initialCategory != null &&
        widget.initialCategory!.isNotEmpty &&
        widget.initialCategory != 'Semua') {
      _selectedCategories.add(widget.initialCategory!);
    }
  }

  @override
  void didUpdateWidget(covariant CatalogScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialQuery != oldWidget.initialQuery) {
      _searchCtrl.text = widget.initialQuery;
    }
    if (widget.initialCategory != oldWidget.initialCategory) {
      _selectedCategories.clear();
      if (widget.initialCategory != null &&
          widget.initialCategory!.isNotEmpty &&
          widget.initialCategory != 'Semua') {
        _selectedCategories.add(widget.initialCategory!);
      }
    }
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _resetFilters() {
    setState(() {
      _searchCtrl.clear();
      _selectedCategories.clear();
      _minPrice = 0;
      _maxPrice = 100000;
      _capacityFilter = null;
      _onlyAvailable = false;
      _sort = CatalogSort.popular;
    });
  }

  List<Product> _filterProducts(List<Product> source) {
    final query = _searchCtrl.text.trim().toLowerCase();
    final filtered = source.where((p) {
      if (query.isNotEmpty) {
        final match = p.name.toLowerCase().contains(query) ||
            p.category.toLowerCase().contains(query) ||
            p.sku.toLowerCase().contains(query);
        if (!match) return false;
      }
      if (_selectedCategories.isNotEmpty &&
          !_selectedCategories.contains(p.category)) {
        return false;
      }
      if (p.pricePerDay < _minPrice || p.pricePerDay > _maxPrice) {
        return false;
      }
      if (_onlyAvailable && p.availableStock <= 0) {
        return false;
      }
      if (_capacityFilter != null) {
        final cap = p.capacityLabel.toLowerCase();
        switch (_capacityFilter) {
          case '1–2 Orang':
            if (!cap.contains('1') && !cap.contains('2')) return false;
          case '3–4 Orang':
            if (!cap.contains('4') && !cap.contains('3')) return false;
          case '40L – 60L':
            if (!cap.contains('60l') && !cap.contains('40l')) return false;
          case '30L':
            if (!cap.contains('30l')) return false;
        }
      }
      return true;
    }).toList();

    switch (_sort) {
      case CatalogSort.popular:
        filtered.sort((a, b) => b.rentCount.compareTo(a.rentCount));
      case CatalogSort.lowestPrice:
        filtered.sort((a, b) => a.pricePerDay.compareTo(b.pricePerDay));
      case CatalogSort.highestPrice:
        filtered.sort((a, b) => b.pricePerDay.compareTo(a.pricePerDay));
    }
    return filtered;
  }

  void _openFilterModal(List<Product> allProducts) {
    final tempCategories = Set<String>.from(_selectedCategories);
    double tempMin = _minPrice.toDouble();
    double tempMax = _maxPrice.toDouble();
    String? tempCapacity = _capacityFilter;
    bool tempAvail = _onlyAvailable;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            final previewCount = allProducts.where((p) {
              if (tempCategories.isNotEmpty &&
                  !tempCategories.contains(p.category)) {
                return false;
              }
              if (p.pricePerDay < tempMin || p.pricePerDay > tempMax) {
                return false;
              }
              if (tempAvail && p.availableStock <= 0) return false;
              return true;
            }).length;

            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Filter Perlengkapan',
                            style: AppTextStyles.titleLg(),
                          ),
                          TextButton(
                            onPressed: () {
                              setModalState(() {
                                tempCategories.clear();
                                tempMin = 0;
                                tempMax = 100000;
                                tempCapacity = null;
                                tempAvail = false;
                              });
                            },
                            child: Text(
                              'Reset',
                              style: AppTextStyles.labelMd(
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const Divider(),
                      const SizedBox(height: 12),
                      Text('Kategori', style: AppTextStyles.titleSm()),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: AppConstants.productCategories.map((cat) {
                          final selected = tempCategories.contains(cat);
                          return FilterChip(
                            label: Text(cat),
                            selected: selected,
                            selectedColor: AppColors.primaryContainer,
                            checkmarkColor: AppColors.primary,
                            onSelected: (v) {
                              setModalState(() {
                                if (v) {
                                  tempCategories.add(cat);
                                } else {
                                  tempCategories.remove(cat);
                                }
                              });
                            },
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Rentang harga per hari',
                        style: AppTextStyles.titleSm(),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            AppFormatters.rupiah(tempMin.round()),
                            style: AppTextStyles.priceSm(),
                          ),
                          Text(
                            AppFormatters.rupiah(tempMax.round()),
                            style: AppTextStyles.priceSm(),
                          ),
                        ],
                      ),
                      RangeSlider(
                        values: RangeValues(tempMin, tempMax),
                        min: 0,
                        max: 100000,
                        divisions: 20,
                        activeColor: AppColors.primary,
                        onChanged: (values) {
                          setModalState(() {
                            tempMin = values.start;
                            tempMax = values.end;
                          });
                        },
                      ),
                      const SizedBox(height: 12),
                      Text('Kapasitas', style: AppTextStyles.titleSm()),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: const ['1–2 Orang', '3–4 Orang', '40L – 60L', '30L']
                            .map((cap) {
                          final selected = tempCapacity == cap;
                          return ChoiceChip(
                            label: Text(cap),
                            selected: selected,
                            selectedColor: AppColors.primary,
                            labelStyle: AppTextStyles.labelMd(
                              color: selected
                                  ? AppColors.onPrimary
                                  : AppColors.onSurface,
                            ),
                            onSelected: (v) {
                              setModalState(() {
                                tempCapacity = v ? cap : null;
                              });
                            },
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 12),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        activeTrackColor: AppColors.primary,
                        title: Text(
                          'Stok tersedia saja',
                          style: AppTextStyles.titleSm(),
                        ),
                        subtitle: Text(
                          'Hanya tampilkan alat yang siap diambil di tanggal pilihan',
                          style: AppTextStyles.bodySm(),
                        ),
                        value: tempAvail,
                        onChanged: (v) => setModalState(() => tempAvail = v),
                      ),
                      const SizedBox(height: 16),
                      AppPrimaryButton(
                        label: 'Tampilkan $previewCount Alat',
                        onPressed: () {
                          setState(() {
                            _selectedCategories
                              ..clear()
                              ..addAll(tempCategories);
                            _minPrice = tempMin.round();
                            _maxPrice = tempMax.round();
                            _capacityFilter = tempCapacity;
                            _onlyAvailable = tempAvail;
                          });
                          Navigator.pop(ctx);
                        },
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(appStateProvider);
    final isDesktop = AppResponsive.isDesktop(context);
    final filtered = _filterProducts(state.products);

    return CustomerShellScaffold(
      currentIndex: 1,
      mobileAppBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Katalog Alat', style: AppTextStyles.titleMd()),
            Text(
              AppFormatters.dateRange(
                state.rentalStartDate,
                state.rentalEndDate,
              ),
              style: AppTextStyles.bodySm(color: AppColors.primary),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Filter Perlengkapan',
            icon: const Icon(Icons.tune),
            onPressed: () => _openFilterModal(state.products),
          ),
          IconButton(
            tooltip: 'Keranjang',
            icon: Badge(
              isLabelVisible: state.cartUnitCount > 0,
              backgroundColor: AppColors.action,
              label: Text('${state.cartUnitCount}'),
              child: const Icon(Icons.shopping_bag_outlined),
            ),
            onPressed: () => context.push('/keranjang'),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: isDesktop
          ? _buildDesktopBody(state, filtered)
          : _buildMobileBody(state, filtered),
    );
  }

  Widget _buildDesktopBody(AppState state, List<Product> filtered) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.desktopPageMargin,
        vertical: AppSpacing.lg,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Sidebar Filter Alat sesuai katalog_desktop
          SizedBox(
            width: 264,
            child: SingleChildScrollView(
              child: SectionCard(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            'Filter Alat',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.titleMd(),
                          ),
                        ),
                        const SizedBox(width: 8),
                        InkWell(
                          onTap: _resetFilters,
                          child: Text(
                            'Reset',
                            style: AppTextStyles.labelMd(
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text('Kategori', style: AppTextStyles.labelMd()),
                    const SizedBox(height: 8),
                    for (final cat in AppConstants.productCategories) ...[
                      InkWell(
                        onTap: () {
                          setState(() {
                            if (_selectedCategories.contains(cat)) {
                              _selectedCategories.remove(cat);
                            } else {
                              _selectedCategories.add(cat);
                            }
                          });
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 5),
                          child: Row(
                            children: [
                              Icon(
                                _selectedCategories.contains(cat)
                                    ? Icons.check_circle
                                    : Icons.radio_button_unchecked,
                                size: 18,
                                color: _selectedCategories.contains(cat)
                                    ? AppColors.primary
                                    : AppColors.outline,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(cat, style: AppTextStyles.bodyMd()),
                              ),
                              Text(
                                '${state.products.where((p) => p.category == cat).length}',
                                style: AppTextStyles.bodySm(),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Divider(),
                    ),
                    Text('Harga per Hari', style: AppTextStyles.labelMd()),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          AppFormatters.rupiah(_minPrice),
                          style: AppTextStyles.bodySm(),
                        ),
                        Text(
                          AppFormatters.rupiah(_maxPrice),
                          style: AppTextStyles.bodySm(),
                        ),
                      ],
                    ),
                    RangeSlider(
                      values: RangeValues(
                        _minPrice.toDouble(),
                        _maxPrice.toDouble(),
                      ),
                      min: 0,
                      max: 100000,
                      divisions: 20,
                      activeColor: AppColors.primary,
                      onChanged: (v) {
                        setState(() {
                          _minPrice = v.start.round();
                          _maxPrice = v.end.round();
                        });
                      },
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8),
                      child: Divider(),
                    ),
                    Text('Kapasitas', style: AppTextStyles.labelMd()),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: const ['1–2 Orang', '3–4 Orang', '40L – 60L']
                          .map((cap) {
                        final active = _capacityFilter == cap;
                        return InkWell(
                          onTap: () => setState(() {
                            _capacityFilter = active ? null : cap;
                          }),
                          borderRadius: BorderRadius.circular(AppRadius.full),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: active
                                  ? AppColors.primary
                                  : AppColors.surfaceContainerLow,
                              borderRadius:
                                  BorderRadius.circular(AppRadius.full),
                              border: Border.all(
                                color: active
                                    ? AppColors.primary
                                    : AppColors.outlineVariant,
                              ),
                            ),
                            child: Text(
                              cap,
                              style: AppTextStyles.labelSm(
                                color: active
                                    ? AppColors.onPrimary
                                    : AppColors.onSurface,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Divider(),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            'Tersedia di tanggal ini',
                            style: AppTextStyles.labelMd(),
                          ),
                        ),
                        Checkbox(
                          value: _onlyAvailable,
                          activeColor: AppColors.primary,
                          onChanged: (v) =>
                              setState(() => _onlyAvailable = v ?? false),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.lg),

          // Kanan: Search + Sort + Grid Produk
          Expanded(
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _searchCtrl,
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration(
                          hintText:
                              'Cari tenda, carrier, sleeping bag, kompor...',
                          prefixIcon: const Icon(Icons.search),
                          suffixIcon: _searchCtrl.text.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.close, size: 18),
                                  onPressed: () {
                                    _searchCtrl.clear();
                                    setState(() {});
                                  },
                                )
                              : null,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Text(
                      'Menampilkan ${filtered.length} alat',
                      style: AppTextStyles.bodySm(),
                    ),
                    const SizedBox(width: 12),
                    _buildSortDropdown(),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Expanded(
                  child: filtered.isEmpty
                      ? _buildEmptySearchState()
                      : LayoutBuilder(
                          builder: (context, constraints) {
                            final cols = constraints.maxWidth > 900
                                ? 4
                                : (constraints.maxWidth > 620 ? 3 : 2);
                            return GridView.builder(
                              itemCount: filtered.length,
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: cols,
                                crossAxisSpacing: 14,
                                mainAxisSpacing: 14,
                                childAspectRatio: 0.78,
                              ),
                              itemBuilder: (context, i) {
                                final p = filtered[i];
                                return ProductCard(
                                  product: p,
                                  showQuickRentButton: true,
                                  onTap: () => context.push('/produk/${p.id}'),
                                  onQuickRent: () {
                                    ref
                                        .read(appStateProvider.notifier)
                                        .addToCart(p.id);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          '${p.name} masuk keranjang.',
                                        ),
                                      ),
                                    );
                                  },
                                );
                              },
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileBody(AppState state, List<Product> filtered) {
    final quickCats = const [
      'Semua',
      'Tenda',
      'Carrier',
      'Sleeping Bag',
      'Kompor',
      'Jaket',
      'Sepatu',
      'Aksesori',
    ];

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.pageMargin,
            12,
            AppSpacing.pageMargin,
            8,
          ),
          child: TextField(
            controller: _searchCtrl,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'Cari perlengkapan',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchCtrl.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.close, size: 18),
                      onPressed: () {
                        _searchCtrl.clear();
                        setState(() {});
                      },
                    )
                  : null,
            ),
          ),
        ),
        SizedBox(
          height: 44,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.pageMargin,
            ),
            itemCount: quickCats.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, i) {
              final cat = quickCats[i];
              final selected = cat == 'Semua'
                  ? _selectedCategories.isEmpty
                  : _selectedCategories.contains(cat);
              return ChoiceChip(
                label: Text(cat),
                selected: selected,
                selectedColor: AppColors.primary,
                backgroundColor: AppColors.surfaceContainerLowest,
                side: BorderSide(
                  color:
                      selected ? AppColors.primary : AppColors.outlineVariant,
                ),
                labelStyle: AppTextStyles.labelMd(
                  color: selected ? AppColors.onPrimary : AppColors.onSurface,
                ),
                onSelected: (_) {
                  setState(() {
                    _selectedCategories.clear();
                    if (cat != 'Semua') {
                      _selectedCategories.add(cat);
                    }
                  });
                },
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.pageMargin,
            10,
            AppSpacing.pageMargin,
            8,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  '${filtered.length} alat tersedia di Cibo Outdoor',
                  style: AppTextStyles.bodySm(),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              _buildSortDropdown(),
            ],
          ),
        ),
        Expanded(
          child: filtered.isEmpty
              ? _buildEmptySearchState()
              : GridView.builder(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.pageMargin,
                    4,
                    AppSpacing.pageMargin,
                    AppSpacing.lg,
                  ),
                  itemCount: filtered.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.72,
                  ),
                  itemBuilder: (context, i) {
                    final p = filtered[i];
                    return ProductCard(
                      product: p,
                      onTap: () => context.push('/produk/${p.id}'),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildSortDropdown() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<CatalogSort>(
          value: _sort,
          isDense: true,
          style: AppTextStyles.labelMd(),
          icon: const Icon(Icons.swap_vert, size: 16),
          items: CatalogSort.values
              .map(
                (s) => DropdownMenuItem<CatalogSort>(
                  value: s,
                  child: Text(s.label),
                ),
              )
              .toList(),
          onChanged: (v) {
            if (v != null) setState(() => _sort = v);
          },
        ),
      ),
    );
  }

  /// Tampilan `pencarian_kosong` sesuai referensi Stitch.
  Widget _buildEmptySearchState() {
    final query = _searchCtrl.text.trim();
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(AppRadius.full),
                  border: Border.all(color: AppColors.outlineVariant),
                ),
                child: const Icon(
                  Icons.search_off_outlined,
                  size: 32,
                  color: AppColors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Alat tidak ditemukan',
                style: AppTextStyles.titleLg(),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                query.isNotEmpty
                    ? 'Tidak ada perlengkapan yang cocok dengan kata kunci “$query” untuk filter yang dipilih.'
                    : 'Tidak ada perlengkapan yang sesuai dengan filter yang aktif saat ini.',
                style: AppTextStyles.bodyMd(color: AppColors.onSurfaceVariant),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              AppPrimaryButton(
                label: 'Reset Pencarian',
                onPressed: _resetFilters,
              ),
              const SizedBox(height: 10),
              AppSecondaryButton(
                label: 'Lihat Semua Katalog',
                onPressed: _resetFilters,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
