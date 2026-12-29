import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/validators.dart';
import '../../shared/widgets/app_buttons.dart';
import '../../shared/widgets/app_logo.dart';
import '../../shared/widgets/app_status_badge.dart';
import '../../shared/widgets/app_text_field.dart';
import '../../shared/widgets/section_card.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController(text: AppConstants.demoUserEmail);
  final _otpCtrl = TextEditingController();
  final _newPassCtrl = TextEditingController();
  final _confirmPassCtrl = TextEditingController();
  bool _codeSent = false;
  bool _obscure1 = true;
  bool _obscure2 = true;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _otpCtrl.dispose();
    _newPassCtrl.dispose();
    _confirmPassCtrl.dispose();
    super.dispose();
  }

  void _sendCode() {
    final err = AppValidators.email(_emailCtrl.text);
    if (err != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
      return;
    }
    setState(() {
      _codeSent = true;
      _otpCtrl.text = '620941';
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Kode pemulihan 6 digit terkirim ke ${_emailCtrl.text}.'),
      ),
    );
  }

  void _savePassword() {
    if (!_formKey.currentState!.validate()) return;
    if (_newPassCtrl.text != _confirmPassCtrl.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Konfirmasi kata sandi tidak cocok.')),
      );
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Kata sandi berhasil diperbarui. Silakan masuk kembali.'),
      ),
    );
    context.go('/masuk');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(title: const AppLogo(compact: true)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.pageMargin),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 8),
                    Text(
                      'Atur ulang kata sandi',
                      style: AppTextStyles.headlineMd(),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Minta kode pemulihan terlebih dahulu, lalu buat kata sandi baru untuk akun Anda.',
                      style: AppTextStyles.bodyMd(
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 20),
                    SectionCard(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '1. Kirim kode pemulihan',
                                style: AppTextStyles.titleSm(),
                              ),
                              if (_codeSent)
                                const AppStatusBadge(
                                  label: 'Terkirim',
                                  tone: BadgeTone.success,
                                ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          AppTextField(
                            label: 'Email',
                            controller: _emailCtrl,
                            keyboardType: TextInputType.emailAddress,
                            validator: AppValidators.email,
                          ),
                          const SizedBox(height: 12),
                          AppForestButton(
                            label: 'Kirim Kode ke Email',
                            fullWidth: true,
                            onPressed: _sendCode,
                          ),
                          if (_codeSent) ...[
                            const SizedBox(height: 14),
                            AppTextField(
                              label: 'Kode verifikasi (6 digit)',
                              controller: _otpCtrl,
                              hintText: 'Masukkan 6 digit kode',
                              helperText:
                                  'Masukkan 6 digit kode yang dikirim ke ${_emailCtrl.text}.',
                              keyboardType: TextInputType.number,
                              validator: (v) {
                                if ((v ?? '').trim().length < 4) {
                                  return 'Masukkan kode verifikasi yang valid.';
                                }
                                return null;
                              },
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    SectionCard(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '2. Kata sandi baru',
                            style: AppTextStyles.titleSm(),
                          ),
                          const SizedBox(height: 14),
                          AppTextField(
                            label: 'Kata sandi baru',
                            controller: _newPassCtrl,
                            hintText: 'Minimal 6 karakter',
                            obscureText: _obscure1,
                            validator: AppValidators.password,
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscure1
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                                size: 19,
                              ),
                              onPressed: () =>
                                  setState(() => _obscure1 = !_obscure1),
                            ),
                          ),
                          const SizedBox(height: 14),
                          AppTextField(
                            label: 'Ulangi kata sandi baru',
                            controller: _confirmPassCtrl,
                            hintText: 'Ketik ulang kata sandi baru',
                            helperText:
                                'Gunakan kombinasi huruf besar, kecil, dan angka.',
                            obscureText: _obscure2,
                            validator: AppValidators.password,
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscure2
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                                size: 19,
                              ),
                              onPressed: () =>
                                  setState(() => _obscure2 = !_obscure2),
                            ),
                          ),
                          const SizedBox(height: 18),
                          AppPrimaryButton(
                            label: 'Simpan Kata Sandi Baru',
                            onPressed: _savePassword,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
