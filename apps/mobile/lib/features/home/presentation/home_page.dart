import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/app_failure.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/balance_card.dart';
import '../../../shared/widgets/confirm_dialog.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/failure_presenter.dart';
import '../../../shared/widgets/order_card.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../household/data/household_models.dart';
import '../../notifications/data/notification_models.dart';
import '../../notifications/data/notification_repository.dart';
import '../../orders/data/order_models.dart';
import '../../sync/presentation/sync_controller.dart';
import '../../wallet/data/wallet_models.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  String _memberName(HouseholdDto household, String? userId) {
    if (userId == null) {
      return '成员';
    }
    for (final member in household.members) {
      if (member.userId == userId) {
        return member.nickname;
      }
    }
    return '成员';
  }

  Future<void> _refresh(BuildContext context, WidgetRef ref) async {
    try {
      await ref.read(syncControllerProvider.notifier).refresh();
    } on AppFailure catch (failure) {
      if (context.mounted) {
        await showFailure(context, failure);
      }
    }
  }

  Future<void> _copyInviteCode(BuildContext context, String code) async {
    await Clipboard.setData(ClipboardData(text: code));
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('邀请码已复制')));
    }
  }

  Future<void> _openNotification(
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
      return;
    }
    context.go('/notifications');
  }

  Future<void> _logout(BuildContext context, WidgetRef ref) async {
    final confirmed = await showConfirmDialog(
      context,
      title: '退出登录',
      message: '退出后需要重新使用手机号和验证码登录。',
      confirmLabel: '退出登录',
      destructive: true,
    );
    if (!confirmed || !context.mounted) {
      return;
    }
    await ref.read(authControllerProvider.notifier).logout();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snapshot = ref.watch(syncControllerProvider).valueOrNull;
    if (snapshot == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final theme = Theme.of(context);
    final user = snapshot.user;
    final household = snapshot.household;
    if (household == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final wallet = snapshot.wallet ??
        const WalletDto(availableBalance: 0, escrowedAmount: 0);
    final pendingConfirm = snapshot.orders
        .where((order) =>
            order.status == OrderStatus.completed &&
            order.creatorId == user.id)
        .toList();
    final ongoing = snapshot.orders
        .where((order) =>
            order.status == OrderStatus.open ||
            order.status == OrderStatus.accepted)
        .toList();
    final latest = snapshot.notifications.items.take(3).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('家值'),
        actions: [
          IconButton(
            key: const ValueKey<String>('tokensEntry'),
            tooltip: '令牌管理',
            icon: const Icon(Icons.key_outlined),
            onPressed: () => context.push('/settings/tokens'),
          ),
          IconButton(
            key: const ValueKey<String>('logoutButton'),
            tooltip: '退出登录',
            icon: const Icon(Icons.logout),
            onPressed: () => _logout(context, ref),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const ValueKey<String>('createOrderFab'),
        onPressed: () => context.push('/orders/new'),
        icon: const Icon(Icons.add),
        label: const Text('发布'),
      ),
      body: RefreshIndicator(
        onRefresh: () => _refresh(context, ref),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        household.name,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        '攒家分，把家值拉满',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                ActionChip(
                  avatar: const Icon(Icons.content_copy, size: 16),
                  label: Text('邀请码 ${household.inviteCode}'),
                  onPressed: () => _copyInviteCode(context, household.inviteCode),
                ),
              ],
            ),
            const SizedBox(height: 12),
            BalanceCard(
              wallet: wallet,
              onTap: () => context.go('/wallet'),
            ),
            const SectionTitle('成员余额'),
            Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Column(
                  children: [
                    for (final member in household.members)
                      ListTile(
                        dense: true,
                        title: Text(
                          '${member.nickname}${member.userId == user.id ? '（我）' : ''}'
                          '${member.role == 'owner' ? ' · 创建者' : ''}',
                        ),
                        trailing: Text(
                          formatBalance(member.balance),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            SectionTitle(
              '待确认（${pendingConfirm.length}）',
            ),
            if (pendingConfirm.isEmpty)
              const EmptyState(message: '暂无待确认订单', icon: Icons.task_alt)
            else
              ...pendingConfirm.map(
                (order) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: OrderCard(
                    order: order,
                    memberName: _memberName(household, order.doerId),
                    onTap: () => context.push('/orders/${order.id}'),
                  ),
                ),
              ),
            SectionTitle('进行中（${ongoing.length}）'),
            if (ongoing.isEmpty)
              const EmptyState(
                message: '暂无进行中订单',
                icon: Icons.pending_actions_outlined,
                subtitle: '点右下角「发布」，记录家里第一件事',
              )
            else
              ...ongoing.map(
                (order) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: OrderCard(
                    order: order,
                    memberName: _memberName(household, order.creatorId),
                    onTap: () => context.push('/orders/${order.id}'),
                  ),
                ),
              ),
            SectionTitle(
              '最新动态',
              trailing: TextButton(
                onPressed: () => context.go('/notifications'),
                child: const Text('查看全部'),
              ),
            ),
            if (latest.isEmpty)
              const EmptyState(message: '暂无动态', icon: Icons.notifications_none)
            else
              Card(
                child: Column(
                  children: [
                    for (final item in latest)
                      ListTile(
                        leading: Icon(
                          item.isUnread
                              ? Icons.circle
                              : Icons.circle_outlined,
                          size: 12,
                          color: item.isUnread
                              ? theme.colorScheme.primary
                              : theme.colorScheme.outline,
                        ),
                        title: Text(
                          item.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: Text(
                          '${item.body} · ${formatShortDateTime(item.createdAt)}',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        onTap: () => _openNotification(context, ref, item),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}