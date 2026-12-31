import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/app_failure.dart';
import '../../sync/presentation/sync_controller.dart';
import '../data/order_models.dart';
import '../data/order_repository.dart';

final orderDetailProvider =
    AsyncNotifierProvider.autoDispose.family<OrderDetailController, OrderDto, String>(
  OrderDetailController.new,
);

class OrderDetailController extends AutoDisposeFamilyAsyncNotifier<OrderDto, String> {
  @override
  Future<OrderDto> build(String arg) {
    return ref.watch(orderRepositoryProvider).getOrder(arg);
  }

  Future<OrderDto> reload() async {
    final order = await ref.read(orderRepositoryProvider).getOrder(arg);
    state = AsyncData(order);
    return order;
  }

  Future<AppFailure?> accept() =>
      _run((repo, version) => repo.orderAction(arg, AllowedActions.accept, version));

  Future<AppFailure?> complete() =>
      _run((repo, version) => repo.orderAction(arg, AllowedActions.complete, version));

  Future<AppFailure?> confirm() =>
      _run((repo, version) => repo.orderAction(arg, AllowedActions.confirm, version));

  Future<AppFailure?> cancel() =>
      _run((repo, version) => repo.orderAction(arg, AllowedActions.cancel, version));

  Future<AppFailure?> reject() =>
      _run((repo, version) => repo.orderAction(arg, AllowedActions.reject, version));

  Future<AppFailure?> submitOffer({
    required int amount,
    required String reason,
  }) {
    return _run(
      (repo, version) => repo.submitOffer(
        orderId: arg,
        amount: amount,
        reason: reason,
        expectedVersion: version,
      ),
    );
  }

  Future<AppFailure?> resolveOffer({
    required String offerId,
    required bool accept,
  }) {
    return _run(
      (repo, version) => repo.resolveOffer(
        offerId: offerId,
        accept: accept,
        expectedVersion: version,
      ),
    );
  }

  Future<AppFailure?> _run(
    Future<OrderMutationResponse> Function(OrderRepository repo, int version)
        action,
  ) async {
    final order = state.value;
    if (order == null) {
      return const UnknownFailure(message: '订单尚未加载完成');
    }
    try {
      final response = await action(
        ref.read(orderRepositoryProvider),
        order.version,
      );
      state = AsyncData(response.order);
      ref.read(syncControllerProvider.notifier).applyOrderMutation(response);
      return null;
    } on AppFailure catch (failure) {
      if (failure is ConflictFailure) {
        // 版本冲突/状态已变化：用服务端最新详情和钱包快照覆盖本地，再提示用户。
        try {
          await reload();
        } on AppFailure {
          // 刷新失败时保留原详情，仍把冲突提示给用户。
        }
        await _refreshSyncQuietly();
      } else if (failure is BusinessFailure &&
          failure.code == 'INSUFFICIENT_BALANCE') {
        await _refreshSyncQuietly();
      }
      return failure;
    }
  }

  Future<void> _refreshSyncQuietly() async {
    try {
      await ref.read(syncControllerProvider.notifier).refresh();
    } on AppFailure {
      // 旧快照仍可展示，失败不覆盖已有界面。
    }
  }
}