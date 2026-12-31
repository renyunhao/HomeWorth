import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/app_failure.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/confirm_dialog.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/failure_presenter.dart';
import '../../../shared/widgets/status_badge.dart';
import '../../household/data/household_models.dart';
import '../../sync/presentation/sync_controller.dart';
import '../data/order_models.dart';
import 'order_detail_controller.dart';

class OrderDetailPage extends ConsumerStatefulWidget {
  const OrderDetailPage({super.key, required this.orderId});

  final String orderId;

  @override
  ConsumerState<OrderDetailPage> createState() => _OrderDetailPageState();
}

class _OrderDetailPageState extends ConsumerState<OrderDetailPage> {
  bool _acting = false;

  Future<void> _run(Future<AppFailure?> Function(OrderDetailController c) action) async {
    if (_acting) {
      return;
    }
    setState(() => _acting = true);
    try {
      final failure = await action(
        ref.read(orderDetailProvider(widget.orderId).notifier),
      );
      if (failure != null && mounted) {
        await showFailure(context, failure);
      }
    } finally {
      if (mounted) {
        setState(() => _acting = false);
      }
    }
  }

  Future<void> _cancelOrder() async {
    final confirmed = await showConfirmDialog(
      context,
      title: '撤销订单',
      message: '撤单后订单不可恢复，待处理的还价会一并作废，托管中的家分会退回。',
      confirmLabel: '确认撤单',
      destructive: true,
    );
    if (!confirmed || !mounted) {
      return;
    }
    await _run((c) => c.cancel());
  }

  Future<void> _rejectOrder() async {
    final confirmed = await showConfirmDialog(
      context,
      title: '拒绝订单',
      message: '拒绝后订单将关闭，托管中的家分会退回给对方。',
      confirmLabel: '确认拒绝',
      destructive: true,
    );
    if (!confirmed || !mounted) {
      return;
    }
    await _run((c) => c.reject());
  }

  Future<void> _counterOffer() async {
    final result = await showDialog<_OfferResult>(
      context: context,
      builder: (_) => const _OfferDialog(),
    );
    if (result == null || !mounted) {
      return;
    }
    await _run((c) => c.submitOffer(amount: result.amount, reason: result.reason));
  }

  Future<void> _resolveOffer({required bool accept}) async {
    final order = ref.read(orderDetailProvider(widget.orderId)).valueOrNull;
    final pending = order?.pendingOffer;
    if (pending == null) {
      return;
    }
    await _run((c) => c.resolveOffer(offerId: pending.id, accept: accept));
  }

  Future<void> _reload() async {
    try {
      await ref.read(orderDetailProvider(widget.orderId).notifier).reload();
    } on AppFailure catch (failure) {
      if (mounted) {
        await showFailure(context, failure);
      }
    }
  }

  String _memberName(HouseholdDto? household, String? userId, String fallback) {
    if (userId == null) {
      return '-';
    }
    if (household != null) {
      for (final member in household.members) {
        if (member.userId == userId) {
          return member.nickname;
        }
      }
    }
    return fallback;
  }

  @override
  Widget build(BuildContext context) {
    final asyncOrder = ref.watch(orderDetailProvider(widget.orderId));
    final snapshot = ref.watch(syncControllerProvider).valueOrNull;
    final household = snapshot?.household;
    final myId = snapshot?.user.id;

    return Scaffold(
      appBar: AppBar(
        title: const Text('订单详情'),
        actions: [
          IconButton(
            tooltip: '刷新',
            icon: const Icon(Icons.refresh),
            onPressed: _acting ? null : _reload,
          ),
        ],
      ),
      body: asyncOrder.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => ErrorView(
          message: error is AppFailure ? error.message : '订单加载失败',
          onRetry: () => ref.invalidate(orderDetailProvider(widget.orderId)),
        ),
        data: (order) => _buildContent(context, order, household, myId),
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    OrderDto order,
    HouseholdDto? household,
    String? myId,
  ) {
    final theme = Theme.of(context);
    final pendingOffer = order.pendingOffer;
    final hasActions = order.allowedActions.isNotEmpty;

    return RefreshIndicator(
      onRefresh: _reload,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      TagBadge(label: order.type.label),
                      const SizedBox(width: 8),
                      OrderStatusBadge(status: order.status),
                      const Spacer(),
                      Text('版本 ${order.version}', style: theme.textTheme.bodySmall),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    order.title,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (order.description.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(order.description),
                  ],
                  const SizedBox(height: 12),
                  _InfoRow(
                    label: '当前币价',
                    value: formatBalance(order.currentPrice),
                    emphasize: true,
                  ),
                  if (order.acceptedPrice != null)
                    _InfoRow(
                      label: '锁定成交价',
                      value: formatBalance(order.acceptedPrice!),
                      emphasize: true,
                    ),
                  _InfoRow(
                    label: '发起人',
                    value: _memberName(
                      household,
                      order.creatorId,
                      order.creatorId == myId ? '我' : '成员',
                    ),
                  ),
                  if (order.doerId != null)
                    _InfoRow(
                      label: '做事人',
                      value: _memberName(household, order.doerId, '成员'),
                    ),
                  if (order.counterpartyId != null)
                    _InfoRow(
                      label: order.type == OrderType.claim ? '付款方' : '邀请对象',
                      value: _memberName(household, order.counterpartyId, '成员'),
                    ),
                  _InfoRow(label: '创建时间', value: formatDateTime(order.createdAt)),
                ],
              ),
            ),
          ),
          if (hasActions) ...[
            const SectionTitle('操作'),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: _buildActionButtons(order, pendingOffer),
                ),
              ),
            ),
          ] else ...[
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Text(
                  '当前状态暂无可执行操作',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          ],
          if (order.offers.isNotEmpty) ...[
            const SectionTitle('还价记录'),
            ...order.offers.map(
              (offer) => Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            '第 ${offer.roundNo} 轮',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(_memberName(household, offer.proposerId, '成员')),
                          const Spacer(),
                          OfferStatusBadge(status: offer.status),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '还价 ${formatBalance(offer.amount)}',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (offer.reason.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text('理由：${offer.reason}'),
                      ],
                      const SizedBox(height: 6),
                      Text(
                        '提出于 ${formatDateTime(offer.createdAt)}'
                        '${offer.resolvedAt == null ? '' : ' · 处理于 ${formatDateTime(offer.resolvedAt)}'}',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
          const SectionTitle('状态时间线'),
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Column(
                children: [
                  for (final event in order.events)
                    ListTile(
                      dense: true,
                      leading: const Icon(Icons.circle, size: 10),
                      title: Text(_eventLabel(event.eventType)),
                      subtitle: Text(
                        '${_memberName(household, event.actorId, '成员')} · ${formatDateTime(event.createdAt)}',
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildActionButtons(OrderDto order, OfferDto? pendingOffer) {
    final buttons = <Widget>[];
    if (order.can(AllowedActions.accept)) {
      final label = switch (order.type) {
        OrderType.dislikeBounty || OrderType.likeBounty => '接取悬赏',
        OrderType.invite => '接受邀请',
        OrderType.claim => '同意并付款',
      };
      buttons.add(FilledButton(
        key: const ValueKey<String>('action-accept'),
        onPressed: _acting ? null : () => _run((c) => c.accept()),
        child: Text(label),
      ));
    }
    if (order.can(AllowedActions.complete)) {
      buttons.add(FilledButton(
        key: const ValueKey<String>('action-complete'),
        onPressed: _acting ? null : () => _run((c) => c.complete()),
        child: const Text('标记完成'),
      ));
    }
    if (order.can(AllowedActions.confirm)) {
      buttons.add(FilledButton(
        key: const ValueKey<String>('action-confirm'),
        onPressed: _acting ? null : () => _run((c) => c.confirm()),
        child: const Text('确认结算'),
      ));
    }
    if (order.can(AllowedActions.counterOffer)) {
      buttons.add(OutlinedButton(
        key: const ValueKey<String>('action-counter_offer'),
        onPressed: _acting ? null : _counterOffer,
        child: const Text('还价'),
      ));
    }
    if (order.can(AllowedActions.acceptOffer)) {
      buttons.add(FilledButton(
        key: const ValueKey<String>('action-accept_offer'),
        onPressed: _acting || pendingOffer == null
            ? null
            : () => _resolveOffer(accept: true),
        child: Text(
          pendingOffer == null
              ? '接受还价'
              : '接受还价（${pendingOffer.amount} 家分）',
        ),
      ));
    }
    if (order.can(AllowedActions.declineOffer)) {
      buttons.add(OutlinedButton(
        key: const ValueKey<String>('action-decline_offer'),
        onPressed: _acting || pendingOffer == null
            ? null
            : () => _resolveOffer(accept: false),
        child: const Text('拒绝还价'),
      ));
    }
    if (order.can(AllowedActions.reject)) {
      buttons.add(OutlinedButton(
        key: const ValueKey<String>('action-reject'),
        onPressed: _acting ? null : _rejectOrder,
        child: const Text('拒绝'),
      ));
    }
    if (order.can(AllowedActions.cancel)) {
      buttons.add(OutlinedButton(
        key: const ValueKey<String>('action-cancel'),
        onPressed: _acting ? null : _cancelOrder,
        child: const Text('撤单'),
      ));
    }
    return buttons;
  }

  String _eventLabel(String eventType) => switch (eventType) {
        'CREATED' => '创建订单',
        'ACCEPTED' => '接取/接受',
        'COMPLETED' => '标记完成',
        'CONFIRMED' => '确认结算',
        'CANCELED' => '已取消',
        'REJECTED' => '已拒绝',
        'OFFER_SUBMITTED' => '提交还价',
        'OFFER_ACCEPTED' => '接受还价',
        'OFFER_DECLINED' => '拒绝还价',
        _ => eventType,
      };
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.label,
    required this.value,
    this.emphasize = false,
  });

  final String label;
  final String value;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 76,
            child: Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.outline,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: emphasize
                  ? theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.primary,
                    )
                  : theme.textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}

class _OfferResult {
  const _OfferResult({required this.amount, required this.reason});

  final int amount;
  final String reason;
}

class _OfferDialog extends StatefulWidget {
  const _OfferDialog();

  @override
  State<_OfferDialog> createState() => _OfferDialogState();
}

class _OfferDialogState extends State<_OfferDialog> {
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _reasonController = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _amountController.dispose();
    _reasonController.dispose();
    super.dispose();
  }

  void _submit() {
    final amount = int.tryParse(_amountController.text.trim());
    final reason = _reasonController.text.trim();
    if (amount == null || amount <= 0) {
      setState(() => _error = '还价金额必须为正整数');
      return;
    }
    if (reason.isEmpty) {
      setState(() => _error = '请填写还价理由');
      return;
    }
    Navigator.of(context).pop(_OfferResult(amount: amount, reason: reason));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('发起还价'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              key: const ValueKey<String>('offerAmountField'),
              controller: _amountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: '还价金额（家分）'),
            ),
            const SizedBox(height: 10),
            TextField(
              key: const ValueKey<String>('offerReasonField'),
              controller: _reasonController,
              maxLines: 2,
              maxLength: 500,
              decoration: const InputDecoration(labelText: '还价理由'),
            ),
            if (_error != null)
              Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('取消'),
        ),
        FilledButton(
          key: const ValueKey<String>('offerSubmitButton'),
          onPressed: _submit,
          child: const Text('提交还价'),
        ),
      ],
    );
  }
}