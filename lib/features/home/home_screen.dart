import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_assets.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/responsive.dart';
import '../../shared/providers/app_providers.dart';
import '../../shared/widgets/app_buttons.dart';
import '../../shared/widgets/app_shell.dart';
import '../../shared/widgets/app_status_badge.dart';
import '../../shared/widgets/product_card.dart';
import '../../shared/widgets/section_card.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate({required bool isStart}) async {
    final state = ref.read(appStateProvider);
    final initial = isStart ? state.rentalStartDate : state.rentalEndDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2025, 1, 1),
      lastDate: DateTime(2028, 12, 31),
      helpText: isStart ? 'Pilih Tanggal Ambil' : 'Pilih Tanggal Kembali',
    );
    if (picked == null) return;
    if (isStart) {
      final end = state.rentalEndDate.isBefore(picked)
          ? picked.add(const Duration(days: 2))
          : state.rentalEndDate;
      ref.read(appStateProvider.notifier).updateRentalDates(picked, end);
    } else {
      final start = picked.isBefore(state.rentalStartDate)
          ? picked
          : state.rentalStartDate;
      ref.read(appStateProvider.notifier).updateRentalDates(start, picked);
    }
  }

  void _showStoreLocationDialog() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Lokasi Basecamp Toko', style: AppTextStyles.titleLg()),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(AppConstants.appName, style: AppTextStyles.titleMd()),
            const SizedBox(height: 6),
            Text(AppConstants.storeAddress, style: AppTextStyles.bodyMd()),
            const SizedBox(height: 6),
            Text(
              AppConstants.storeHours,
              style: AppTextStyles.bodySm(color: AppColors.primary),
            ),
            const SizedBox(height: 12),
            Text(
              AppConstants.storePickupRule,
              style: AppTextStyles.bodySm(),
            ),
          ],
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
    final isDesktop = AppResponsive.isDesktop(context);
    final popularProducts = state.products
        .where((p) => p.isPopular)
        .toList();
    final featured = popularProducts.length >= 4
        ? popularProducts.take(4).toList()
        : state.products.take(4).toList();

    final categories = const <_CategoryChipData>[
      _CategoryChipData('Tenda', Icons.holiday_village_outlined),
      _CategoryChipData('Carrier', Icons.backpack_outlined),
      _CategoryChipData('Sleeping Bag', Icons.bed_outlined),
      _CategoryChipData('Kompor', Icons.local_fire_department_outlined),
      _CategoryChipData('Sepatu', Icons.hiking_outlined),
      _CategoryChipData('Jaket', Icons.checkroom_outlined),
    ];

    return CustomerShellScaffold(
      currentIndex: 0,
      mobileAppBar: PreferredSize(
        preferredSize: const Size.fromHeight(64),
        child: Container(
          color: AppColors.surface,
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.pageMargin,
                vertical: 8,
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.landscape_outlined,
                    color: AppColors.primary,
                    size: 26,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: InkWell(
                      onTap: _showStoreLocationDialog,
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Lokasi pengambilan',
                            style: AppTextStyles.bodySm(),
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Flexible(
                                child: Text(
                                  AppConstants.appName,
                                  style: AppTextStyles.titleSm(),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const Icon(Icons.keyboard_arrow_down, size: 18),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Notifikasi',
                    onPressed: () => context.push('/notifikasi'),
                    icon: Badge(
                      isLabelVisible: state.unreadNotificationCount > 0,
                      backgroundColor: AppColors.action,
                      label: Text('${state.unreadNotificationCount}'),
                      child: const Icon(Icons.notifications_outlined),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      InkWell(
                        onTap: () => context.push('/keranjang'),
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        child: Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: AppColors.surfaceContainerLowest,
                            borderRadius: BorderRadius.circular(AppRadius.md),
                            border: Border.all(color: AppColors.outlineVariant),
                          ),
                          child: const Icon(
                            Icons.shopping_bag_outlined,
                            size: 20,
                            color: AppColors.onSurface,
                          ),
                        ),
                      ),
                      if (state.cartUnitCount > 0)
                        Positioned(
                          right: -4,
                          top: -4,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius:
                                  BorderRadius.circular(AppRadius.full),
                            ),
                            child: Text(
                              '${state.cartUnitCount}',
                              style: AppTextStyles.labelSm(
                                color: AppColors.onPrimary,
                              ).copyWith(fontSize: 10),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal:
              isDesktop ? AppSpacing.desktopPageMargin : AppSpacing.pageMargin,
          vertical: AppSpacing.md,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Search bar cepat
            TextField(
              controller: _searchCtrl,
              textInputAction: TextInputAction.search,
              onSubmitted: (q) => context.go(
                '/katalog?q=${Uri.encodeComponent(q.trim())}',
              ),
              decoration: InputDecoration(
                hintText: 'Cari tenda, carrier, sleeping bag, kompor...',
                prefixIcon: const Icon(
                  Icons.search,
                  color: AppColors.onSurfaceVariant,
                ),
                suffixIcon: IconButton(
                  tooltip: 'Cari',
                  icon: const Icon(
                    Icons.arrow_forward,
                    color: AppColors.primary,
                    size: 20,
                  ),
                  onPressed: () => context.go(
                    '/katalog?q=${Uri.encodeComponent(_searchCtrl.text.trim())}',
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // Jadwal Sewa + Promo Banner (side-by-side di Desktop, stacked di Mobile)
            if (isDesktop)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 5,
                    child: _buildScheduleCard(state),
                  ),
                  const SizedBox(width: AppSpacing.lg),
                  Expanded(
                    flex: 6,
                    child: _buildPromoBanner(context),
                  ),
                ],
              )
            else ...[
              _buildScheduleCard(state),
              const SizedBox(height: AppSpacing.lg),
            ],

            if (isDesktop) const SizedBox(height: AppSpacing.lg),

            // Kategori
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Kategori', style: AppTextStyles.titleMd()),
                TextButton(
                  onPressed: () => context.go('/katalog'),
                  child: Text(
                    'Lihat semua',
                    style: AppTextStyles.labelMd(color: AppColors.primary),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 88,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: categories.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  final cat = categories[index];
                  return InkWell(
                    onTap: () => context.go(
                      '/katalog?kategori=${Uri.encodeComponent(cat.label)}',
                    ),
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    child: SizedBox(
                      width: isDesktop ? 120 : 78,
                      child: Column(
                        children: [
                          Container(
                            width: 54,
                            height: 54,
                            decoration: BoxDecoration(
                              color: AppColors.surfaceContainerLowest,
                              borderRadius: BorderRadius.circular(AppRadius.md),
                              border:
                                  Border.all(color: AppColors.outlineVariant),
                            ),
                            child: Icon(
                              cat.icon,
                              color: AppColors.primary,
                              size: 24,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            cat.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: AppTextStyles.labelSm(
                              color: AppColors.onSurface,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            if (!isDesktop) ...[
              const SizedBox(height: AppSpacing.md),
              _buildPromoBanner(context),
            ],

            const SizedBox(height: AppSpacing.lg),

            // Sering disewa minggu ini
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Sering disewa minggu ini',
                  style: AppTextStyles.titleMd(),
                ),
                TextButton(
                  onPressed: () => context.go('/katalog'),
                  child: Text(
                    'Semua alat',
                    style: AppTextStyles.labelMd(color: AppColors.primary),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            LayoutBuilder(
              builder: (context, constraints) {
                final cols = isDesktop ? 4 : (constraints.maxWidth > 600 ? 3 : 2);
                return GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: featured.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: cols,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: isDesktop ? 0.80 : 0.72,
                  ),
                  itemBuilder: (context, i) {
                    final product = featured[i];
                    return ProductCard(
                      product: product,
                      showQuickRentButton: isDesktop,
                      onTap: () => context.push('/produk/${product.id}'),
                      onQuickRent: () {
                        ref.read(appStateProvider.notifier).addToCart(product.id);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              '${product.name} ditambahkan ke keranjang.',
                            ),
                            action: SnackBarAction(
                              label: 'Lihat',
                              textColor: AppColors.primaryContainer,
                              onPressed: () => context.push('/keranjang'),
                            ),
                          ),
                        );
                      },
                    );
                  },
                );
              },
            ),
            const SizedBox(height: AppSpacing.lg),
          ],
        ),
      ),
    );
  }

  Widget _buildScheduleCard(AppState state) {
    return SectionCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Jadwal sewa alat', style: AppTextStyles.titleMd()),
              AppStatusBadge(
                label: '${state.rentalDays} Hari',
                tone: BadgeTone.success,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _DateFieldTile(
                  label: 'Tanggal ambil',
                  value: AppFormatters.dateShort(state.rentalStartDate),
                  icon: Icons.calendar_today_outlined,
                  onTap: () => _pickDate(isStart: true),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _DateFieldTile(
                  label: 'Tanggal kembali',
                  value: AppFormatters.dateShort(state.rentalEndDate),
                  icon: Icons.event_available_outlined,
                  onTap: () => _pickDate(isStart: false),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          AppPrimaryButton(
            label: 'Cek Alat Tersedia',
            onPressed: () => context.go('/katalog'),
          ),
        ],
      ),
    );
  }

  Widget _buildPromoBanner(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Container(
        constraints: const BoxConstraints(minHeight: 178),
        color: AppColors.deepForestGreen,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                flex: 6,
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Hemat 15% untuk 2 orang',
                        style: AppTextStyles.labelSm(
                          color: AppColors.primaryContainer,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Paket Pendakian',
                        style: AppTextStyles.headlineSm(
                          color: AppColors.onPrimary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Tenda Dome 2P, 2 Carrier 60L, kompor portable, dan nesting.',
                        style: AppTextStyles.bodySm(
                          color: AppColors.onPrimary.withValues(alpha: 0.85),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 12,
                        runSpacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(
                                  text: 'Rp115.000',
                                  style: AppTextStyles.priceMd(
                                    color: AppColors.onPrimary,
                                  ),
                                ),
                                TextSpan(
                                  text: '/hari',
                                  style: AppTextStyles.bodySm(
                                    color: AppColors.onPrimary
                                        .withValues(alpha: 0.8),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          InkWell(
                            onTap: () {
                              ref
                                  .read(appStateProvider.notifier)
                                  .addPromoPackageToCart();
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: const Text(
                                    'Paket Pendakian dimasukkan ke keranjang.',
                                  ),
                                  action: SnackBarAction(
                                    label: 'Keranjang',
                                    textColor: AppColors.primaryContainer,
                                    onPressed: () =>
                                        context.push('/keranjang'),
                                  ),
                                ),
                              );
                            },
                            borderRadius: BorderRadius.circular(AppRadius.sm),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.action,
                                borderRadius:
                                    BorderRadius.circular(AppRadius.sm),
                              ),
                              child: Text(
                                'Sewa Paket',
                                style: AppTextStyles.labelSm(
                                  color: AppColors.onAction,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                flex: 4,
                child: Image.asset(
                  AppAssets.heroOutdoor,
                  fit: BoxFit.cover,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DateFieldTile extends StatelessWidget {
  const _DateFieldTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final String value;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: AppColors.outlineVariant),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 14, color: AppColors.onSurfaceVariant),
                const SizedBox(width: 5),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.bodySm(),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.titleSm(),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryChipData {
  const _CategoryChipData(this.label, this.icon);
  final String label;
  final IconData icon;
}
