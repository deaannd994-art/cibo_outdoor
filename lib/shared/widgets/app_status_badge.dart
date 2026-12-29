import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../models/product.dart';
import '../models/rental_order.dart';

enum BadgeTone { success, warning, error, neutral, primary }

class AppStatusBadge extends StatelessWidget {
  const AppStatusBadge({
    super.key,
    required this.label,
    required this.tone,
    this.icon,
  });

  final String label;
  final BadgeTone tone;
  final IconData? icon;

  factory AppStatusBadge.forOrderStatus(OrderStatus status) {
    switch (status) {
      case OrderStatus.unpaid:
        return AppStatusBadge(label: status.label, tone: BadgeTone.warning);
      case OrderStatus.waitingVerification:
        return AppStatusBadge(label: status.label, tone: BadgeTone.warning);
      case OrderStatus.rejected:
        return AppStatusBadge(label: status.label, tone: BadgeTone.error);
      case OrderStatus.readyForPickup:
        return AppStatusBadge(label: status.label, tone: BadgeTone.primary);
      case OrderStatus.rented:
        return AppStatusBadge(label: status.label, tone: BadgeTone.success);
      case OrderStatus.overdue:
        return AppStatusBadge(label: status.label, tone: BadgeTone.error);
      case OrderStatus.completed:
        return AppStatusBadge(label: status.label, tone: BadgeTone.success);
      case OrderStatus.cancelled:
        return AppStatusBadge(label: status.label, tone: BadgeTone.neutral);
    }
  }

  factory AppStatusBadge.forProductStatus(ProductUnitStatus status) {
    switch (status) {
      case ProductUnitStatus.available:
        return AppStatusBadge(label: status.label, tone: BadgeTone.success);
      case ProductUnitStatus.rented:
        return AppStatusBadge(label: status.label, tone: BadgeTone.warning);
      case ProductUnitStatus.maintenance:
        return AppStatusBadge(label: status.label, tone: BadgeTone.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    late Color bg;
    late Color fg;
    switch (tone) {
      case BadgeTone.success:
        bg = AppColors.primaryContainer;
        fg = AppColors.onPrimaryContainer;
      case BadgeTone.warning:
        bg = AppColors.warningSurface;
        fg = AppColors.warning;
      case BadgeTone.error:
        bg = AppColors.errorSurface;
        fg = AppColors.error;
      case BadgeTone.primary:
        bg = AppColors.primary;
        fg = AppColors.onPrimary;
      case BadgeTone.neutral:
        bg = AppColors.surfaceContainer;
        fg = AppColors.onSurfaceVariant;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: fg),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.labelSm(color: fg),
          ),
        ],
      ),
    );
  }
}
