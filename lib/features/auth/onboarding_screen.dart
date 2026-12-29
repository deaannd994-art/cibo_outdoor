import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_assets.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/responsive.dart';
import '../../shared/providers/app_providers.dart';
import '../../shared/widgets/app_buttons.dart';
import '../../shared/widgets/app_logo.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _index = 0;

  static const List<_SlideData> _slides = [
    _SlideData(
      image: AppAssets.heroOutdoor,
      title: 'Sewa alat gunung siap pakai sebelum mendaki',
      description:
          'Pilih tenda, carrier, hingga kompor yang sudah diperiksa kebersihan dan kelengkapannya di Cibo Outdoor Kuningan.',
    ),
    _SlideData(
      image: AppAssets.tendaDome4p,
      title: 'Cek stok sesuai tanggal keberangkatan',
      description:
          'Tentukan tanggal ambil dan kembali secara langsung. Semua tarif sewa transparan per hari dengan deposit yang dikembalikan penuh.',
    ),
    _SlideData(
      image: AppAssets.carrier60l,
      title: 'Ambil cepat di basecamp dengan kode ambil',
      description:
          'Bayar via QRIS atau Transfer Bank BRI, unggah bukti transfer, lalu tunjukkan kode ambil dan identitas asli saat datang ke toko.',
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goTo(String route) {
    ref.read(appStateProvider.notifier).completeOnboarding();
    context.go(route);
  }

  @override
  Widget build(BuildContext context) {
    final isWide = AppResponsive.isWide(context);

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1080),
            child: Padding(
              padding: EdgeInsets.all(
                isWide ? AppSpacing.xl : AppSpacing.pageMargin,
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const AppLogo(compact: true),
                      TextButton(
                        onPressed: () => _goTo('/beranda'),
                        child: Text(
                          'Lewati',
                          style: AppTextStyles.labelLg(
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Expanded(
                    child: PageView.builder(
                      controller: _pageController,
                      itemCount: _slides.length,
                      onPageChanged: (i) => setState(() => _index = i),
                      itemBuilder: (context, i) {
                        final slide = _slides[i];
                        if (isWide) {
                          return Row(
                            children: [
                              Expanded(
                                flex: 6,
                                child: ClipRRect(
                                  borderRadius:
                                      BorderRadius.circular(AppRadius.lg),
                                  child: Image.asset(
                                    slide.image,
                                    fit: BoxFit.cover,
                                    height: double.infinity,
                                  ),
                                ),
                              ),
                              const SizedBox(width: AppSpacing.xl),
                              Expanded(
                                flex: 5,
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      slide.title,
                                      style: AppTextStyles.displayMdMobile(),
                                    ),
                                    const SizedBox(height: 14),
                                    Text(
                                      slide.description,
                                      style: AppTextStyles.bodyLg(
                                        color: AppColors.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          );
                        }

                        return SingleChildScrollView(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              AspectRatio(
                                aspectRatio: 4 / 3,
                                child: ClipRRect(
                                  borderRadius:
                                      BorderRadius.circular(AppRadius.lg),
                                  child: Image.asset(
                                    slide.image,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                              const SizedBox(height: AppSpacing.lg),
                              Text(
                                slide.title,
                                style: AppTextStyles.headlineMd(),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                slide.description,
                                style: AppTextStyles.bodyMd(
                                  color: AppColors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(_slides.length, (i) {
                      final active = i == _index;
                      return AnimatedContainer(
                        duration: AppMotion.stateChange,
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: active ? 24 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: active ? AppColors.primary : AppColors.outline,
                          borderRadius: BorderRadius.circular(AppRadius.full),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 460),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: AppSecondaryButton(
                                label: 'Masuk',
                                onPressed: () => _goTo('/masuk'),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: AppPrimaryButton(
                                label: _index < _slides.length - 1
                                    ? 'Lanjut'
                                    : 'Mulai Sekarang',
                                onPressed: () {
                                  if (_index < _slides.length - 1) {
                                    _pageController.nextPage(
                                      duration: AppMotion.surfaceEnter,
                                      curve: Curves.easeOut,
                                    );
                                  } else {
                                    _goTo('/daftar');
                                  }
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        TextButton(
                          onPressed: () => _goTo('/beranda'),
                          child: Text(
                            'Jelajahi katalog tanpa masuk',
                            style: AppTextStyles.labelMd(
                              color: AppColors.onSurfaceVariant,
                            ),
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
      ),
    );
  }
}

class _SlideData {
  const _SlideData({
    required this.image,
    required this.title,
    required this.description,
  });

  final String image;
  final String title;
  final String description;
}
