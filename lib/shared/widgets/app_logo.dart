import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';

/// Logo ikonik gunung Cibo Outdoor.
class AppLogo extends StatelessWidget {
  const AppLogo({
    super.key,
    this.showSubtitle = false,
    this.isAdmin = false,
    this.light = false,
    this.compact = false,
  });

  final bool showSubtitle;
  final bool isAdmin;
  final bool light;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final textColor = light ? AppColors.onPrimary : AppColors.onSurface;
    final subColor = light
        ? AppColors.onPrimary.withValues(alpha: 0.78)
        : AppColors.onSurfaceVariant;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: compact ? 32 : 36,
          height: compact ? 32 : 36,
          decoration: BoxDecoration(
            color: light ? AppColors.onPrimary.withValues(alpha: 0.14) : AppColors.primary,
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: const Icon(
            Icons.landscape_outlined,
            color: AppColors.onPrimary,
            size: 20,
          ),
        ),
        const SizedBox(width: 10),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      AppConstants.appName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.titleMd(color: textColor).copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (isAdmin) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primaryContainer,
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                      ),
                      child: Text(
                        'Admin',
                        style: AppTextStyles.labelSm(
                          color: AppColors.onPrimaryContainer,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              if (showSubtitle)
                Text(
                  AppConstants.storeCity,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodySm(color: subColor),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
