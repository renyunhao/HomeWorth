import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/app_failure.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/failure_presenter.dart';
import '../../sync/presentation/sync_controller.dart';
import '../data/notification_models.dart';
import '../data/notification_repository.dart';

class NotificationsPage extends ConsumerWidget {
  const NotificationsPage({super.key});

  Future<void> _refresh(BuildContext context, WidgetRef ref) async {
    try {
      final response = await ref.read(notificationRepositoryProvider).list();
      ref.read(syncControllerProvider.notifier).applyNotifications(response);
    } on AppFailure catch (failure) {
      if (context.mounted) {
        await showFailure(context, failure);
      }
    }
  }

  Future<void> _open(
    BuildContext context,
    WidgetRef ref,
    AppNotification notification,
  ) async {
    if (notification.isUnread) {
      try {
        final response = await ref
            .read(notificationRepositoryProvider)
            .markRead(notification.id);
        ref
            .read(syncControllerProvider.notifier)
            .applyNotificationRead(response);
      } on AppFailure catch (failure) {
        if (context.mounted) {
          await showFailure(context, failure);
        }
        return;
      }
    }
    if (!context.mounted) {
      return;
    }
    final orderId = notification.orderId;
    if (orderId != null) {
      context.push('/orders/$orderId');
      return;
    }
    final ruleId = notification.ruleId;
    if (ruleId != null) {
      context.push('/rules/$ruleId');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snapshot = ref.watch(syncControllerProvider).valueOrNull;
    final notifications = snapshot?.notifications ??
        const NotificationListResponse(items: [], unreadCount: 0);
    final unreadCount = notifications.unreadCount;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(unreadCount > 0 ? '通知（$unreadCount 条未读）' : '通知'),
      ),
      body: RefreshIndicator(
        onRefresh: () => _refresh(context, ref),
        child: notifications.items.isEmpty
            ? ListView(
                padding: const EdgeInsets.fromLTRB(16, 80, 16, 96),
                children: const [
                  EmptyState(
                    message: '暂无通知',
                    icon: Icons.notifications_none,
                    subtitle: '订单有新进展时会在这里提醒你',
                  ),
                ],
              )
            : ListView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                children: [
                  for (final item in notifications.items)
                    Card(
                      key: ValueKey<String>('notification-${item.id}'),
                      margin: const EdgeInsets.only(bottom: 10),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () => _open(context, ref, item),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Icon(
                                  item.isUnread
                                      ? Icons.circle
                                      : Icons.circle_outlined,
                                  size: 12,
                                  color: item.isUnread
                                      ? theme.colorScheme.primary
                                      : theme.colorScheme.outline,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.title,
                                      style: theme.textTheme.titleSmall?.copyWith(
                                        fontWeight: item.isUnread
                                            ? FontWeight.w700
                                            : FontWeight.w500,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      item.body,
                                      style: theme.textTheme.bodySmall,
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      formatDateTime(item.createdAt),
                                      style: theme.textTheme.bodySmall?.copyWith(
                                        color: theme.colorScheme.outline,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (item.orderId != null || item.ruleId != null)
                                Icon(
                                  Icons.chevron_right,
                                  color: theme.colorScheme.outline,
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
      ),
    );
  }
}