import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../shared/models/app_notification.dart';
import '../../shared/providers/app_providers.dart';
import '../../shared/widgets/app_shell.dart';
import '../../shared/widgets/app_status_badge.dart';
import '../../shared/widgets/section_card.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(appStateProvider);
    final notifications = state.notifications;

    return CustomerShellScaffold(
      currentIndex: 3,
      showBottomNavOnMobile: false,
      mobileAppBar: AppBar(
        title: const Text('Notifikasi'),
        actions: [
          if (state.unreadNotificationCount > 0)
            TextButton(
              onPressed: () => ref
                  .read(appStateProvider.notifier)
                  .markAllNotificationsRead(),
              child: Text(
                'Tandai dibaca',
                style: AppTextStyles.labelMd(color: AppColors.primary),
              ),
            ),
        ],
      ),
      body: notifications.isEmpty
          ? Center(
              child: Text(
                'Belum ada notifikasi.',
                style: AppTextStyles.bodyMd(color: AppColors.onSurfaceVariant),
              ),
            )
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 680),
                child: ListView.separated(
                  padding: const EdgeInsets.all(AppSpacing.pageMargin),
                  itemCount: notifications.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, i) {
                    final n = notifications[i];
                    return SectionCard(
                      color: n.isUnread
                          ? AppColors.primaryContainer.withValues(alpha: 0.22)
                          : AppColors.surfaceContainerLowest,
                      borderColor: n.isUnread
                          ? AppColors.primary.withValues(alpha: 0.4)
                          : AppColors.outlineVariant,
                      onTap: () {
                        ref
                            .read(appStateProvider.notifier)
                            .markNotificationRead(n.id);
                        if (n.orderId != null) {
                          context.push('/pesanan/${n.orderId}');
                        }
                      },
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: _iconBg(n.type),
                              borderRadius: BorderRadius.circular(AppRadius.md),
                            ),
                            child: Icon(
                              _iconData(n.type),
                              color: _iconFg(n.type),
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        n.title,
                                        style: AppTextStyles.titleSm(),
                                      ),
                                    ),
                                    if (n.isUnread)
                                      const AppStatusBadge(
                                        label: 'Baru',
                                        tone: BadgeTone.primary,
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  n.body,
                                  style: AppTextStyles.bodyMd(
                                    color: AppColors.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  n.timeLabel,
                                  style: AppTextStyles.bodySm(),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
    );
  }

  IconData _iconData(NotificationType t) {
    switch (t) {
      case NotificationType.reminder:
        return Icons.schedule_outlined;
      case NotificationType.paymentSuccess:
        return Icons.check_circle_outline;
      case NotificationType.paymentRejected:
        return Icons.cancel_outlined;
      case NotificationType.info:
        return Icons.info_outline;
    }
  }

  Color _iconBg(NotificationType t) {
    switch (t) {
      case NotificationType.reminder:
        return AppColors.warningSurface;
      case NotificationType.paymentSuccess:
        return AppColors.primaryContainer;
      case NotificationType.paymentRejected:
        return AppColors.errorSurface;
      case NotificationType.info:
        return AppColors.surfaceContainerLow;
    }
  }

  Color _iconFg(NotificationType t) {
    switch (t) {
      case NotificationType.reminder:
        return AppColors.warning;
      case NotificationType.paymentSuccess:
        return AppColors.primary;
      case NotificationType.paymentRejected:
        return AppColors.error;
      case NotificationType.info:
        return AppColors.primary;
    }
  }
}
