import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/validators.dart';
import '../../shared/providers/app_providers.dart';
import '../../shared/widgets/app_buttons.dart';
import '../../shared/widgets/app_shell.dart';
import '../../shared/widgets/app_text_field.dart';
import '../../shared/widgets/section_card.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  void _showEditProfileDialog(BuildContext context, WidgetRef ref) {
    final user = ref.read(appStateProvider).currentCustomer;
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController(text: user.name);
    final phoneCtrl = TextEditingController(text: user.phone);
    final emailCtrl = TextEditingController(text: user.email);

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Ubah Profil Saya', style: AppTextStyles.titleLg()),
        content: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppTextField(
                  label: 'Nama lengkap',
                  controller: nameCtrl,
                  validator: (v) => AppValidators.requiredField(v, 'Nama'),
                ),
                const SizedBox(height: 12),
                AppTextField(
                  label: 'Nomor WhatsApp',
                  controller: phoneCtrl,
                  validator: AppValidators.phone,
                ),
                const SizedBox(height: 12),
                AppTextField(
                  label: 'Email',
                  controller: emailCtrl,
                  validator: AppValidators.email,
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              if (!formKey.currentState!.validate()) return;
              ref.read(appStateProvider.notifier).updateCustomerProfile(
                    name: nameCtrl.text,
                    phone: phoneCtrl.text,
                    email: emailCtrl.text,
                  );
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Profil berhasil diperbarui.')),
              );
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  void _showHelpDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Bantuan & Lokasi Toko', style: AppTextStyles.titleLg()),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(AppConstants.appName, style: AppTextStyles.titleMd()),
            const SizedBox(height: 4),
            Text(AppConstants.storeAddress, style: AppTextStyles.bodyMd()),
            const SizedBox(height: 4),
            Text(
              AppConstants.storeHours,
              style: AppTextStyles.bodySm(color: AppColors.primary),
            ),
            const Divider(height: 20),
            Text('WhatsApp Layanan Basecamp:', style: AppTextStyles.labelMd()),
            Text('+62 812-2200-8899', style: AppTextStyles.bodyMd()),
            const SizedBox(height: 8),
            Text(AppConstants.storePickupRule, style: AppTextStyles.bodySm()),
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
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(appStateProvider);
    final user = state.currentCustomer;

    return CustomerShellScaffold(
      currentIndex: 3,
      mobileAppBar: AppBar(title: const Text('Profil Saya')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.pageMargin),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SectionCard(
                  padding: const EdgeInsets.all(18),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 28,
                        backgroundColor: AppColors.primaryContainer,
                        child: Text(
                          user.initials,
                          style: AppTextStyles.titleLg(
                            color: AppColors.onPrimaryContainer,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(user.name, style: AppTextStyles.titleMd()),
                            const SizedBox(height: 2),
                            Text(user.phone, style: AppTextStyles.bodySm()),
                            Text(user.email, style: AppTextStyles.bodySm()),
                          ],
                        ),
                      ),
                      OutlinedButton(
                        onPressed: () => _showEditProfileDialog(context, ref),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 36),
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                        ),
                        child: const Text('Ubah'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                SectionCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      _ProfileTile(
                        icon: Icons.history,
                        title: 'Riwayat Sewa',
                        subtitle: '${state.orders.length} transaksi tercatat',
                        onTap: () => context.go('/pesanan'),
                      ),
                      const Divider(),
                      _ProfileTile(
                        icon: Icons.notifications_outlined,
                        title: 'Notifikasi',
                        subtitle: state.unreadNotificationCount > 0
                            ? '${state.unreadNotificationCount} belum dibaca'
                            : 'Semua sudah dibaca',
                        badgeCount: state.unreadNotificationCount,
                        onTap: () => context.push('/notifikasi'),
                      ),
                      const Divider(),
                      _ProfileTile(
                        icon: Icons.help_outline,
                        title: 'Bantuan & Lokasi Toko',
                        subtitle: AppConstants.storeAddress,
                        onTap: () => _showHelpDialog(context),
                      ),
                      const Divider(),
                      _ProfileTile(
                        icon: Icons.admin_panel_settings_outlined,
                        title: 'Panel Admin Toko',
                        subtitle:
                            'Masuk sebagai petugas untuk verifikasi pembayaran & kelola inventaris',
                        onTap: () => context.go(
                          state.isAdminLoggedIn
                              ? '/admin/dashboard'
                              : '/admin/login',
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                AppSecondaryButton(
                  label: 'Keluar Akun',
                  icon: Icons.logout,
                  destructive: true,
                  onPressed: () {
                    ref.read(appStateProvider.notifier).logoutCustomer();
                    context.go('/masuk');
                  },
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ProfileTile extends StatelessWidget {
  const _ProfileTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.badgeCount = 0,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final int badgeCount;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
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
      subtitle: Text(
        subtitle,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTextStyles.bodySm(),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (badgeCount > 0)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
              margin: const EdgeInsets.only(right: 6),
              decoration: BoxDecoration(
                color: AppColors.action,
                borderRadius: BorderRadius.circular(AppRadius.full),
              ),
              child: Text(
                '$badgeCount',
                style: AppTextStyles.labelSm(color: AppColors.onAction),
              ),
            ),
          const Icon(Icons.chevron_right, size: 20),
        ],
      ),
    );
  }
}
