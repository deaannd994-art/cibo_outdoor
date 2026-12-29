import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_assets.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/responsive.dart';
import '../../core/utils/validators.dart';
import '../../shared/providers/app_providers.dart';
import '../../shared/widgets/app_buttons.dart';
import '../../shared/widgets/app_logo.dart';
import '../../shared/widgets/app_text_field.dart';
import '../../shared/widgets/section_card.dart';

/// Halaman Masuk adaptif (`masuk` di Mobile & `masuk_desktop` di Desktop).
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController(text: AppConstants.demoUserEmail);
  final _passwordCtrl =
      TextEditingController(text: AppConstants.demoUserPassword);
  bool _obscure = true;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    ref
        .read(appStateProvider.notifier)
        .loginCustomer(emailOrPhone: _emailCtrl.text);
    context.go('/beranda');
  }

  void _loginGoogle() {
    ref.read(appStateProvider.notifier).loginCustomer(
          emailOrPhone: AppConstants.demoUserEmail,
          displayName: 'Bagas Pratama',
        );
    context.go('/beranda');
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = AppResponsive.isDesktop(context);

    if (isDesktop) {
      return Scaffold(
        backgroundColor: AppColors.surface,
        body: Row(
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(AppAssets.heroOutdoor, fit: BoxFit.cover),
                  Container(
                    color: AppColors.deepForestGreen.withValues(alpha: 0.72),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(40),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const AppLogo(light: true),
                        const Spacer(),
                        Text(
                          'Sewa alat naik gunung\nterawat sebelum berangkat.',
                          style: AppTextStyles.displayMd(
                            color: AppColors.onPrimary,
                          ),
                        ),
                        const SizedBox(height: 14),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 460),
                          child: Text(
                            'Ambil langsung di Cibo Outdoor Kuningan. Semua tenda, carrier, dan kompor dicek kering dan bersih sebelum diserahkan.',
                            style: AppTextStyles.bodyLg(
                              color: AppColors.onPrimary.withValues(alpha: 0.85),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(40),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: _buildFormBody(isDesktop: true),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.pageMargin),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 12),
                  const AppLogo(),
                  const SizedBox(height: 24),
                  _buildFormBody(isDesktop: false),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFormBody({required bool isDesktop}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          isDesktop ? 'Masuk ke Akun' : 'Masuk ke akun',
          style: AppTextStyles.headlineMd(),
        ),
        const SizedBox(height: 6),
        Text(
          isDesktop
              ? 'Gunakan email atau nomor WhatsApp yang terdaftar.'
              : 'Cek jadwal sewa dan status pengambilan alat di toko.',
          style: AppTextStyles.bodyMd(color: AppColors.onSurfaceVariant),
        ),
        const SizedBox(height: 20),
        SectionCard(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppTextField(
                  label: 'Email atau Nomor HP',
                  controller: _emailCtrl,
                  hintText: 'bagas.pratama@gmail.com',
                  keyboardType: TextInputType.emailAddress,
                  validator: AppValidators.emailOrPhone,
                ),
                const SizedBox(height: 16),
                AppTextField(
                  label: 'Kata Sandi',
                  controller: _passwordCtrl,
                  hintText: 'Masukkan kata sandi',
                  obscureText: _obscure,
                  validator: AppValidators.password,
                  trailingLabel: InkWell(
                    onTap: () => context.push('/lupa-kata-sandi'),
                    child: Text(
                      'Lupa kata sandi?',
                      style: AppTextStyles.labelMd(color: AppColors.primary),
                    ),
                  ),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscure
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      size: 19,
                      color: AppColors.onSurfaceVariant,
                    ),
                    onPressed: () => setState(() => _obscure = !_obscure),
                  ),
                ),
                const SizedBox(height: 20),
                AppPrimaryButton(
                  label: 'Masuk',
                  onPressed: _submit,
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    const Expanded(child: Divider()),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Text('atau', style: AppTextStyles.bodySm()),
                    ),
                    const Expanded(child: Divider()),
                  ],
                ),
                const SizedBox(height: 16),
                AppSecondaryButton(
                  label: 'Masuk dengan Google',
                  icon: Icons.account_circle_outlined,
                  onPressed: _loginGoogle,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Belum punya akun? ',
              style: AppTextStyles.bodyMd(color: AppColors.onSurfaceVariant),
            ),
            InkWell(
              onTap: () => context.push('/daftar'),
              child: Text(
                'Daftar sekarang',
                style: AppTextStyles.labelLg(color: AppColors.primary),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Center(
          child: TextButton.icon(
            onPressed: () => context.go('/admin/login'),
            icon: const Icon(
              Icons.admin_panel_settings_outlined,
              size: 18,
              color: AppColors.onSurfaceVariant,
            ),
            label: Text(
              'Masuk sebagai Petugas Admin',
              style: AppTextStyles.labelMd(color: AppColors.onSurfaceVariant),
            ),
          ),
        ),
      ],
    );
  }
}
