import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/formatters.dart';
import '../../shared/providers/app_providers.dart';
import '../../shared/widgets/app_buttons.dart';
import '../../shared/widgets/app_logo.dart';
import '../../shared/widgets/section_card.dart';

class OtpVerificationScreen extends ConsumerStatefulWidget {
  const OtpVerificationScreen({super.key});

  @override
  ConsumerState<OtpVerificationScreen> createState() =>
      _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends ConsumerState<OtpVerificationScreen> {
  final List<TextEditingController> _controllers =
      List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());
  int _secondsLeft = 45;
  Timer? _timer;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    setState(() => _secondsLeft = 45);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_secondsLeft <= 1) {
        setState(() => _secondsLeft = 0);
        timer.cancel();
      } else {
        setState(() => _secondsLeft--);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (final c in _controllers) {
      c.dispose();
    }
    for (final f in _focusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  String get _otpCode => _controllers.map((e) => e.text).join();

  void _verify() {
    if (_otpCode.length < 4) {
      setState(() => _errorText = 'Masukkan minimal 4 hingga 6 digit kode OTP.');
      return;
    }
    ref.read(appStateProvider.notifier).completeOtpVerification();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Verifikasi berhasil. Selamat datang!')),
    );
    context.go('/beranda');
  }

  void _autoFillDemoOtp() {
    const demo = '482910';
    for (int i = 0; i < 6; i++) {
      _controllers[i].text = demo[i];
    }
    setState(() => _errorText = null);
  }

  @override
  Widget build(BuildContext context) {
    final email = ref.watch(appStateProvider).pendingOtpEmail;

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(title: const AppLogo(compact: true)),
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
                  Text('Verifikasi Email', style: AppTextStyles.headlineMd()),
                  const SizedBox(height: 6),
                  Text(
                    'Masukkan 6 digit kode yang kami kirim ke $email.',
                    style: AppTextStyles.bodyMd(
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 20),
                  SectionCard(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Kode verifikasi 6 digit',
                              style: AppTextStyles.labelMd(),
                            ),
                            InkWell(
                              onTap: _autoFillDemoOtp,
                              child: Text(
                                'Isi kode demo',
                                style: AppTextStyles.labelSm(
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: List.generate(6, (i) {
                            return SizedBox(
                              width: 46,
                              child: TextField(
                                controller: _controllers[i],
                                focusNode: _focusNodes[i],
                                textAlign: TextAlign.center,
                                keyboardType: TextInputType.number,
                                maxLength: 1,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                ],
                                style: AppTextStyles.titleLg(),
                                decoration: const InputDecoration(
                                  counterText: '',
                                  contentPadding:
                                      EdgeInsets.symmetric(vertical: 12),
                                ),
                                onChanged: (val) {
                                  setState(() => _errorText = null);
                                  if (val.isNotEmpty && i < 5) {
                                    _focusNodes[i + 1].requestFocus();
                                  } else if (val.isEmpty && i > 0) {
                                    _focusNodes[i - 1].requestFocus();
                                  }
                                },
                              ),
                            );
                          }),
                        ),
                        if (_errorText != null) ...[
                          const SizedBox(height: 10),
                          Text(
                            _errorText!,
                            style: AppTextStyles.bodySm(color: AppColors.error),
                          ),
                        ],
                        const SizedBox(height: 18),
                        Center(
                          child: _secondsLeft > 0
                              ? Text(
                                  'Belum menerima kode? Kirim Ulang Kode (${AppFormatters.countdown(_secondsLeft)})',
                                  textAlign: TextAlign.center,
                                  style: AppTextStyles.bodySm(),
                                )
                              : TextButton(
                                  onPressed: () {
                                    _startTimer();
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          'Kode OTP baru dikirim ke $email.',
                                        ),
                                      ),
                                    );
                                  },
                                  child: Text(
                                    'Kirim Ulang Kode Sekarang',
                                    style: AppTextStyles.labelMd(
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ),
                        ),
                        const SizedBox(height: 16),
                        AppPrimaryButton(
                          label: 'Verifikasi Kode',
                          onPressed: _verify,
                        ),
                        const SizedBox(height: 12),
                        AppSecondaryButton(
                          label: 'Ubah email',
                          onPressed: () => context.pop(),
                        ),
                      ],
                    ),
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
