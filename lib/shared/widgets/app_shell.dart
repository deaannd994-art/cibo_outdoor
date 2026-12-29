import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/responsive.dart';
import '../providers/app_providers.dart';
import 'app_logo.dart';

/// Shell adaptif untuk sisi Pelanggan:
/// - Mobile/Tablet: AppBar opsional + BottomNavigationBar (Beranda, Katalog, Pesanan, Profil)
/// - Desktop (> 1024px): Top Navigation Bar sesuai desain `katalog_desktop` & `checkout_desktop`
class CustomerShellScaffold extends ConsumerWidget {
  const CustomerShellScaffold({
    super.key,
    required this.currentIndex,
    required this.body,
    this.mobileAppBar,
    this.floatingActionButton,
    this.bottomSheet,
    this.showBottomNavOnMobile = true,
  });

  /// 0: Beranda, 1: Katalog, 2: Pesanan, 3: Profil, -1: sub-halaman
  final int currentIndex;
  final Widget body;
  final PreferredSizeWidget? mobileAppBar;
  final Widget? floatingActionButton;
  final Widget? bottomSheet;
  final bool showBottomNavOnMobile;

  void _navigateTab(BuildContext context, int index) {
    switch (index) {
      case 0:
        context.go('/beranda');
      case 1:
        context.go('/katalog');
      case 2:
        context.go('/pesanan');
      case 3:
        context.go('/profil');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDesktop = AppResponsive.isDesktop(context);
    final state = ref.watch(appStateProvider);

    if (isDesktop) {
      return Scaffold(
        backgroundColor: AppColors.surface,
        body: Column(
          children: [
            _DesktopCustomerHeader(
              currentIndex: currentIndex,
              state: state,
              onSelectTab: (i) => _navigateTab(context, i),
            ),
            Expanded(
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AppSpacing.maxContentWidth,
                  ),
                  child: body,
                ),
              ),
            ),
          ],
        ),
        bottomNavigationBar: bottomSheet,
      );
    }

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: mobileAppBar,
      body: body,
      floatingActionButton: floatingActionButton,
      bottomNavigationBar: bottomSheet ??
          (showBottomNavOnMobile
              ? _MobileCustomerBottomNav(
                  currentIndex: currentIndex < 0 ? 0 : currentIndex,
                  onTap: (i) => _navigateTab(context, i),
                )
              : null),
    );
  }
}

class _DesktopCustomerHeader extends StatelessWidget {
  const _DesktopCustomerHeader({
    required this.currentIndex,
    required this.state,
    required this.onSelectTab,
  });

  final int currentIndex;
  final AppState state;
  final ValueChanged<int> onSelectTab;

  @override
  Widget build(BuildContext context) {
    final tabs = const ['Beranda', 'Katalog', 'Pesanan', 'Profil'];
    return Container(
      height: 68,
      decoration: const BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        border: Border(bottom: BorderSide(color: AppColors.outlineVariant)),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppSpacing.maxContentWidth,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.desktopPageMargin,
            ),
            child: Row(
              children: [
                InkWell(
                  onTap: () => onSelectTab(0),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  child: const AppLogo(compact: true),
                ),
                const SizedBox(width: 20),
                for (int i = 0; i < tabs.length; i++) ...[
                  _DesktopNavItem(
                    label: tabs[i],
                    active: currentIndex == i,
                    onTap: () => onSelectTab(i),
                  ),
                  const SizedBox(width: 4),
                ],
                const Spacer(),
                Flexible(
                  child: InkWell(
                    onTap: () => context.go('/katalog'),
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        border: Border.all(color: AppColors.outlineVariant),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.date_range_outlined,
                            size: 16,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              '${AppFormatters.dateRange(state.rentalStartDate, state.rentalEndDate)} (${state.rentalDays} hr)',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.labelMd(),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                _HeaderIconBadge(
                  icon: Icons.notifications_outlined,
                  count: state.unreadNotificationCount,
                  onTap: () => context.push('/notifikasi'),
                ),
                const SizedBox(width: 8),
                _HeaderIconBadge(
                  icon: Icons.shopping_bag_outlined,
                  count: state.cartUnitCount,
                  badgeColor: AppColors.action,
                  onTap: () => context.push('/keranjang'),
                ),
                const SizedBox(width: 10),
                const VerticalDivider(indent: 18, endIndent: 18),
                const SizedBox(width: 10),
                InkWell(
                  onTap: () => onSelectTab(3),
                  borderRadius: BorderRadius.circular(AppRadius.full),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircleAvatar(
                        radius: 16,
                        backgroundColor: AppColors.primaryContainer,
                        child: Text(
                          state.currentCustomer.initials,
                          style: AppTextStyles.labelSm(
                            color: AppColors.onPrimaryContainer,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 90),
                        child: Text(
                          state.currentCustomer.name.split(' ').first,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.labelLg(),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DesktopNavItem extends StatelessWidget {
  const _DesktopNavItem({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.sm),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: active ? AppColors.primary : Colors.transparent,
              width: 2,
            ),
          ),
        ),
        child: Text(
          label,
          style: AppTextStyles.labelLg(
            color: active ? AppColors.primary : AppColors.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

class _HeaderIconBadge extends StatelessWidget {
  const _HeaderIconBadge({
    required this.icon,
    required this.count,
    required this.onTap,
    this.badgeColor = AppColors.primary,
  });

  final IconData icon;
  final int count;
  final VoidCallback onTap;
  final Color badgeColor;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(color: AppColors.outlineVariant),
            ),
            child: Icon(icon, size: 20, color: AppColors.onSurface),
          ),
        ),
        if (count > 0)
          Positioned(
            right: -4,
            top: -4,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
              decoration: BoxDecoration(
                color: badgeColor,
                borderRadius: BorderRadius.circular(AppRadius.full),
              ),
              child: Text(
                count > 99 ? '99+' : '$count',
                style: AppTextStyles.labelSm(color: AppColors.onPrimary)
                    .copyWith(fontSize: 10),
              ),
            ),
          ),
      ],
    );
  }
}

class _MobileCustomerBottomNav extends StatelessWidget {
  const _MobileCustomerBottomNav({
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        border: Border(top: BorderSide(color: AppColors.outlineVariant)),
      ),
      child: NavigationBar(
        selectedIndex: currentIndex,
        onDestinationSelected: onTap,
        backgroundColor: AppColors.surfaceContainerLowest,
        indicatorColor: AppColors.primaryContainer,
        elevation: 0,
        height: 68,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home, color: AppColors.primary),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.grid_view_outlined),
            selectedIcon: Icon(Icons.grid_view, color: AppColors.primary),
            label: 'Katalog',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long, color: AppColors.primary),
            label: 'Pesanan',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person, color: AppColors.primary),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}

/// Shell adaptif untuk Panel Admin:
/// - Desktop (> 1024px): Sidebar kiri tetap (Dashboard, Verifikasi & Pesanan, Pengembalian, Barang, Pelanggan, Laporan) + info petugas shift + logout
/// - Mobile/Tablet: AppBar + BottomNav ringkas + menu drawer
class AdminShellScaffold extends ConsumerWidget {
  const AdminShellScaffold({
    super.key,
    required this.currentRoute,
    required this.title,
    required this.body,
    this.subtitle,
    this.headerActions,
    this.floatingActionButton,
  });

  final String currentRoute;
  final String title;
  final String? subtitle;
  final Widget body;
  final List<Widget>? headerActions;
  final Widget? floatingActionButton;

  static const List<_AdminMenuItem> _menus = [
    _AdminMenuItem(
      route: '/admin/dashboard',
      label: 'Dashboard',
      icon: Icons.dashboard_outlined,
    ),
    _AdminMenuItem(
      route: '/admin/verifikasi',
      label: 'Verifikasi',
      icon: Icons.verified_outlined,
    ),
    _AdminMenuItem(
      route: '/admin/pesanan',
      label: 'Pesanan',
      icon: Icons.receipt_long_outlined,
    ),
    _AdminMenuItem(
      route: '/admin/pengembalian',
      label: 'Pengembalian',
      icon: Icons.assignment_return_outlined,
    ),
    _AdminMenuItem(
      route: '/admin/barang',
      label: 'Barang',
      icon: Icons.inventory_2_outlined,
    ),
    _AdminMenuItem(
      route: '/admin/pelanggan',
      label: 'Pelanggan',
      icon: Icons.people_outline,
    ),
    _AdminMenuItem(
      route: '/admin/laporan',
      label: 'Laporan',
      icon: Icons.bar_chart_outlined,
    ),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDesktop = AppResponsive.isDesktop(context);
    final state = ref.watch(appStateProvider);

    if (isDesktop) {
      return Scaffold(
        backgroundColor: AppColors.surface,
        body: Row(
          children: [
            _AdminSidebar(
              currentRoute: currentRoute,
              staffName: state.adminStaffName,
              staffId: state.adminStaffId,
              onLogout: () {
                ref.read(appStateProvider.notifier).logoutAdmin();
                context.go('/admin/login');
              },
            ),
            Expanded(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(28, 22, 28, 12),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(title, style: AppTextStyles.headlineMd()),
                              if (subtitle != null) ...[
                                const SizedBox(height: 2),
                                Text(subtitle!, style: AppTextStyles.bodySm()),
                              ],
                            ],
                          ),
                        ),
                        if (headerActions != null) ...headerActions!,
                      ],
                    ),
                  ),
                  Expanded(child: body),
                ],
              ),
            ),
          ],
        ),
        floatingActionButton: floatingActionButton,
      );
    }

    int mobileNavIndex = 0;
    if (currentRoute.startsWith('/admin/pesanan') ||
        currentRoute.startsWith('/admin/verifikasi')) {
      mobileNavIndex = 1;
    } else if (currentRoute.startsWith('/admin/barang')) {
      mobileNavIndex = 2;
    } else if (currentRoute.startsWith('/admin/pengembalian') ||
        currentRoute.startsWith('/admin/pelanggan') ||
        currentRoute.startsWith('/admin/laporan')) {
      mobileNavIndex = 3;
    }

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: AppTextStyles.titleMd()),
            if (subtitle != null)
              Text(
                subtitle!,
                style: AppTextStyles.bodySm(),
                overflow: TextOverflow.ellipsis,
              ),
          ],
        ),
        actions: headerActions,
      ),
      drawer: Drawer(
        backgroundColor: AppColors.surfaceContainerLowest,
        child: SafeArea(
          child: _AdminSidebar(
            currentRoute: currentRoute,
            staffName: state.adminStaffName,
            staffId: state.adminStaffId,
            inDrawer: true,
            onLogout: () {
              ref.read(appStateProvider.notifier).logoutAdmin();
              context.go('/admin/login');
            },
          ),
        ),
      ),
      body: body,
      floatingActionButton: floatingActionButton,
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppColors.surfaceContainerLowest,
          border: Border(top: BorderSide(color: AppColors.outlineVariant)),
        ),
        child: NavigationBar(
          selectedIndex: mobileNavIndex,
          backgroundColor: AppColors.surfaceContainerLowest,
          indicatorColor: AppColors.primaryContainer,
          elevation: 0,
          height: 66,
          onDestinationSelected: (i) {
            switch (i) {
              case 0:
                context.go('/admin/dashboard');
              case 1:
                context.go('/admin/pesanan');
              case 2:
                context.go('/admin/barang');
              case 3:
                _showAdminMoreSheet(context);
            }
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.dashboard_outlined),
              selectedIcon: Icon(Icons.dashboard, color: AppColors.primary),
              label: 'Dashboard',
            ),
            NavigationDestination(
              icon: Icon(Icons.receipt_long_outlined),
              selectedIcon: Icon(Icons.receipt_long, color: AppColors.primary),
              label: 'Pesanan',
            ),
            NavigationDestination(
              icon: Icon(Icons.inventory_2_outlined),
              selectedIcon: Icon(Icons.inventory_2, color: AppColors.primary),
              label: 'Barang',
            ),
            NavigationDestination(
              icon: Icon(Icons.more_horiz),
              selectedIcon: Icon(Icons.more_horiz, color: AppColors.primary),
              label: 'Lainnya',
            ),
          ],
        ),
      ),
    );
  }

  void _showAdminMoreSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Menu Admin Lainnya', style: AppTextStyles.titleMd()),
              const SizedBox(height: 12),
              _MoreTile(
                icon: Icons.verified_outlined,
                title: 'Verifikasi Pembayaran',
                subtitle: 'Setujui atau tolak bukti transfer penyewa',
                onTap: () {
                  Navigator.pop(ctx);
                  context.go('/admin/verifikasi');
                },
              ),
              _MoreTile(
                icon: Icons.assignment_return_outlined,
                title: 'Pengembalian Alat',
                subtitle: 'Cek kondisi alat, denda, dan pencairan deposit',
                onTap: () {
                  Navigator.pop(ctx);
                  context.go('/admin/pengembalian');
                },
              ),
              _MoreTile(
                icon: Icons.people_outline,
                title: 'Data Pelanggan',
                subtitle: 'Daftar penyewa terdaftar dan riwayat sewa',
                onTap: () {
                  Navigator.pop(ctx);
                  context.go('/admin/pelanggan');
                },
              ),
              _MoreTile(
                icon: Icons.bar_chart_outlined,
                title: 'Laporan Pendapatan',
                subtitle: 'Ringkasan pendapatan, denda, dan ekspor CSV',
                onTap: () {
                  Navigator.pop(ctx);
                  context.go('/admin/laporan');
                },
              ),
              _MoreTile(
                icon: Icons.storefront_outlined,
                title: 'Buka Aplikasi Pelanggan',
                subtitle: 'Kembali ke tampilan beranda pelanggan',
                onTap: () {
                  Navigator.pop(ctx);
                  context.go('/beranda');
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MoreTile extends StatelessWidget {
  const _MoreTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: Icon(icon, color: AppColors.primary, size: 20),
      ),
      title: Text(title, style: AppTextStyles.titleSm()),
      subtitle: Text(subtitle, style: AppTextStyles.bodySm()),
      trailing: const Icon(Icons.chevron_right, size: 20),
      onTap: onTap,
    );
  }
}

class _AdminSidebar extends StatelessWidget {
  const _AdminSidebar({
    required this.currentRoute,
    required this.staffName,
    required this.staffId,
    required this.onLogout,
    this.inDrawer = false,
  });

  final String currentRoute;
  final String staffName;
  final String staffId;
  final VoidCallback onLogout;
  final bool inDrawer;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: inDrawer ? double.infinity : AppSpacing.adminSidebarWidth,
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        border: inDrawer
            ? null
            : const Border(
                right: BorderSide(color: AppColors.outlineVariant),
              ),
      ),
      child: Column(
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 20, 16, 16),
            child: Align(
              alignment: Alignment.centerLeft,
              child: AppLogo(showSubtitle: true, isAdmin: true),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                for (final item in AdminShellScaffold._menus)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Material(
                      color: currentRoute.startsWith(item.route)
                          ? AppColors.primaryContainer
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        onTap: () {
                          if (inDrawer) Navigator.pop(context);
                          context.go(item.route);
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 11,
                          ),
                          child: Row(
                            children: [
                              Icon(
                                item.icon,
                                size: 20,
                                color: currentRoute.startsWith(item.route)
                                    ? AppColors.onPrimaryContainer
                                    : AppColors.onSurfaceVariant,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  item.label,
                                  style: AppTextStyles.labelLg(
                                    color: currentRoute.startsWith(item.route)
                                        ? AppColors.onPrimaryContainer
                                        : AppColors.onSurfaceVariant,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: Divider(),
                ),
                Material(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    onTap: () {
                      if (inDrawer) Navigator.pop(context);
                      context.go('/beranda');
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 11,
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.storefront_outlined,
                            size: 20,
                            color: AppColors.onSurfaceVariant,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Mode Pelanggan',
                              style: AppTextStyles.labelLg(
                                color: AppColors.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        staffName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.labelMd(),
                      ),
                      Text(
                        staffId,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.bodySm(),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Keluar Admin',
                  icon: const Icon(
                    Icons.logout,
                    size: 20,
                    color: AppColors.onSurfaceVariant,
                  ),
                  onPressed: onLogout,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AdminMenuItem {
  const _AdminMenuItem({
    required this.route,
    required this.label,
    required this.icon,
  });

  final String route;
  final String label;
  final IconData icon;
}
