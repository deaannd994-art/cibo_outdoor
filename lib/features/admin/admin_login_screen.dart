import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../shared/providers/app_providers.dart';
import '../../shared/widgets/app_buttons.dart';
import '../../shared/widgets/app_logo.dart';
import '../../shared/widgets/app_status_badge.dart';
import '../../shared/widgets/app_text_field.dart';
import '../../shared/widgets/section_card.dart';

class AdminLoginScreen extends ConsumerStatefulWidget {
  const AdminLoginScreen({super.key});

  @override
  ConsumerState<AdminLoginScreen> createState() => _AdminLoginScreenState();
}

class _AdminLoginScreenState extends ConsumerState<AdminLoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _staffCtrl = TextEditingController(text: AppConstants.demoAdminId);
  final _passCtrl =
      TextEditingController(text: AppConstants.demoAdminPassword);
  bool _obscure = true;
  bool _rememberShift = true;
  String? _errorText;

  @override
  void dispose() {
    _staffCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final ok = ref.read(appStateProvider.notifier).loginAdmin(
          staffId: _staffCtrl.text,
          password: _passCtrl.text,
        );
    if (!ok) {
      setState(() {
        _errorText =
            'ID Staf atau kata sandi tidak valid. Gunakan staf.kuningan / admin123.';
      });
      return;
    }
    context.go('/admin/dashboard');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.pageMargin),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Center(
                    child: AppLogo(showSubtitle: true, isAdmin: true),
                  ),
                  const SizedBox(height: 24),
                  SectionCard(
                    padding: const EdgeInsets.all(24),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Masuk Panel Admin',
                            style: AppTextStyles.headlineSm(),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Khusus petugas toko untuk mengelola pesanan, serah terima, dan stok alat.',
                            style: AppTextStyles.bodySm(),
                          ),
                          const SizedBox(height: 14),
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceContainerLow,
                              borderRadius: BorderRadius.circular(AppRadius.sm),
                              border: Border.all(
                                color: AppColors.outlineVariant,
                              ),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.key_outlined,
                                  size: 16,
                                  color: AppColors.primary,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Demo Staf: ${AppConstants.demoAdminId}  •  Sandi: ${AppConstants.demoAdminPassword}',
                                    style: AppTextStyles.labelSm(
                                      color: AppColors.onSurface,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          AppTextField(
                            label: 'ID Staf atau Email',
                            controller: _staffCtrl,
                            prefixIcon: Icons.badge_outlined,
                            validator: (v) => (v ?? '').trim().isEmpty
                                ? 'ID Staf wajib diisi.'
                                : null,
                          ),
                          const SizedBox(height: 14),
                          AppTextField(
                            label: 'Kata Sandi',
                            controller: _passCtrl,
                            prefixIcon: Icons.lock_outline,
                            obscureText: _obscure,
                            validator: (v) => (v ?? '').trim().length < 4
                                ? 'Masukkan kata sandi petugas.'
                                : null,
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscure
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                                size: 19,
                              ),
                              onPressed: () =>
                                  setState(() => _obscure = !_obscure),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Checkbox(
                                value: _rememberShift,
                                activeColor: AppColors.primary,
                                onChanged: (v) =>
                                    setState(() => _rememberShift = v ?? true),
                              ),
                              Expanded(
                                child: Text(
                                  'Ingat perangkat shift ini',
                                  style: AppTextStyles.bodySm(
                                    color: AppColors.onSurface,
                                  ),
                                ),
                              ),
                              const AppStatusBadge(
                                label: 'Shift Pagi',
                                tone: BadgeTone.success,
                              ),
                            ],
                          ),
                          if (_errorText != null) ...[
                            const SizedBox(height: 8),
                            Text(
                              _errorText!,
                              style: AppTextStyles.bodySm(
                                color: AppColors.error,
                              ),
                            ),
                          ],
                          const SizedBox(height: 16),
                          AppPrimaryButton(
                            label: 'Masuk sebagai Admin',
                            icon: Icons.login,
                            onPressed: _submit,
                          ),
                          const SizedBox(height: 14),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(
                                Icons.verified_user_outlined,
                                size: 16,
                                color: AppColors.primary,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Akses tercatat otomatis atas nama petugas shift. Hubungi kepala toko jika lupa kata sandi.',
                                  style: AppTextStyles.bodySm(),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextButton.icon(
                    onPressed: () => context.go('/beranda'),
                    icon: const Icon(Icons.arrow_back, size: 18),
                    label: const Text('Kembali ke Aplikasi Pelanggan'),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Cibo Outdoor Admin v2.4 • Kuningan',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bodySm(),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
