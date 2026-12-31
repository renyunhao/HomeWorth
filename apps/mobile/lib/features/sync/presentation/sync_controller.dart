import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/app_failure.dart';
import '../../../core/storage/snapshot_cache.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../household/data/household_models.dart';
import '../../notifications/data/notification_models.dart';
import '../../orders/data/order_models.dart';
import '../../rules/data/rule_models.dart';
import '../../templates/data/template_models.dart';
import '../data/sync_models.dart';
import '../data/sync_repository.dart';

final syncControllerProvider =
    AsyncNotifierProvider<SyncController, SyncSnapshot?>(SyncController.new);

class SyncController extends AsyncNotifier<SyncSnapshot?> {
  @override
  Future<SyncSnapshot?> build() async {
    final auth = ref.watch(authControllerProvider);
    if (auth.status != AuthStatus.authenticated) {
      return null;
    }
    final snapshot = await ref.read(syncRepositoryProvider).fetchSync();
    await _cache(snapshot);
    return snapshot;
  }

  Future<void> _cache(SyncSnapshot snapshot) async {
    try {
      await ref.read(snapshotCacheProvider).save(jsonEncode(snapshot.toJson()));
    } catch (_) {
      // 只读缓存写入失败不影响主流程。
    }
  }

  /// 重新拉取全量快照；已有数据时失败抛给调用方提示，并保留旧快照。
  Future<void> refresh() async {
    final auth = ref.read(authControllerProvider);
    if (auth.status != AuthStatus.authenticated) {
      return;
    }
    try {
      final snapshot = await ref.read(syncRepositoryProvider).fetchSync();
      await _cache(snapshot);
      state = AsyncData(snapshot);
    } on AppFailure catch (error, stackTrace) {
      if (state.value != null) {
        rethrow;
      }
      state = AsyncError<SyncSnapshot?>(error, stackTrace);
      rethrow;
    }
  }

  /// 写接口返回的 order/wallet/household 是服务端算好的快照，直接覆盖本地。
  void applyOrderMutation(OrderMutationResponse response) {
    final current = state.value;
    if (current == null) {
      return;
    }
    final summary = response.order.toSummary();
    final orders = List<OrderSummaryDto>.from(current.orders);
    final index = orders.indexWhere((item) => item.id == summary.id);
    if (index >= 0) {
      orders[index] = summary;
    } else {
      orders.insert(0, summary);
    }
    state = AsyncData(
      current.copyWith(
        household: response.household,
        wallet: response.wallet,
        orders: orders,
      ),
    );
  }

  void applyRuleMutation(RuleMutationResponse response) {
    final current = state.value;
    if (current == null) {
      return;
    }
    final summary = response.rule.toSummary();
    final rules = List<RuleSummaryDto>.from(current.rules);
    final index = rules.indexWhere((item) => item.id == summary.id);
    if (!summary.isActive) {
      if (index >= 0) {
        rules.removeAt(index);
      }
    } else if (index >= 0) {
      rules[index] = summary;
    } else {
      rules.insert(0, summary);
    }
    state = AsyncData(
      current.copyWith(
        household: response.household,
        wallet: response.wallet,
        rules: rules,
      ),
    );
  }

  void applyHousehold(HouseholdResponse response) {
    final current = state.value;
    if (current == null) {
      return;
    }
    state = AsyncData(
      current.copyWith(
        household: response.household,
        wallet: response.wallet,
      ),
    );
  }

  void applyTemplate(TaskTemplate template) {
    final current = state.value;
    if (current == null) {
      return;
    }
    final templates = List<TaskTemplate>.from(current.templates);
    final index = templates.indexWhere((item) => item.id == template.id);
    if (!template.isActive) {
      if (index >= 0) {
        templates.removeAt(index);
      }
    } else if (index >= 0) {
      templates[index] = template;
    } else {
      templates.add(template);
    }
    state = AsyncData(current.copyWith(templates: templates));
  }

  void applyNotifications(NotificationListResponse notifications) {
    final current = state.value;
    if (current == null) {
      return;
    }
    state = AsyncData(current.copyWith(notifications: notifications));
  }

  void applyNotificationRead(NotificationReadResponse response) {
    final current = state.value;
    if (current == null) {
      return;
    }
    final items = [
      for (final item in current.notifications.items)
        if (item.id == response.notification.id) response.notification else item,
    ];
    state = AsyncData(
      current.copyWith(
        notifications: NotificationListResponse(
          items: items,
          unreadCount: response.unreadCount,
        ),
      ),
    );
  }
}