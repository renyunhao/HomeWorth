import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/app_failure.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/confirm_dialog.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/failure_presenter.dart';
import '../../sync/presentation/sync_controller.dart';
import '../data/rule_models.dart';
import '../data/rule_repository.dart';
import 'rule_form_dialog.dart';
import 'rule_labels.dart';
import 'rule_learning_dialog.dart';
import 'rule_offer_dialog.dart';

class RuleDetailPage extends ConsumerStatefulWidget {
  const RuleDetailPage({super.key, required this.ruleId});

  final String ruleId;

  @override
  ConsumerState<RuleDetailPage> createState() => _RuleDetailPageState();
}

class _RuleDetailPageState extends ConsumerState<RuleDetailPage> {
  RuleDto? _rule;
  AppFailure? _failure;
  bool _loading = true;
  bool _acting = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _failure = null;
    });
    try {
      final rule = await ref.read(ruleRepositoryProvider).getRule(widget.ruleId);
      if (!mounted) {
        return;
      }
      setState(() => _rule = rule);
    } on AppFailure catch (failure) {
      if (!mounted) {
        return;
      }
      setState(() => _failure = failure);
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _act(
    Future<RuleMutationResponse> Function() action, {
    String? successMessage,
    VoidCallback? onSuccess,
  }) async {
    if (_acting) {
      return;
    }
    setState(() => _acting = true);
    try {
      final response = await action();
      ref.read(syncControllerProvider.notifier).applyRuleMutation(response);
      if (!mounted) {
        return;
      }
      setState(() => _rule = response.rule);
      if (successMessage != null) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(successMessage)));
      }
      onSuccess?.call();
    } on AppFailure catch (failure) {
      if (mounted) {
        await showFailure(context, failure);
      }
    } finally {
      if (mounted) {
        setState(() => _acting = false);
      }
    }
  }

  Future<void> _trigger() async {
    final rule = _rule;
    if (rule == null) {
      return;
    }
    final nextSequence = rule.violationCount + 1;
    final willWaive = nextSequence <= rule.waivableLimit;
    final confirmed = await showConfirmDialog(
      context,
      title: willWaive ? '发起第 $nextSequence 次提醒' : '发起第 $nextSequence 次扣除',
      message: willWaive
          ? '对方做了「${rule.title}」。这是前 3 次触发，会先提醒对方，'
              '对方可以学习免除或接受扣分。'
          : '对方做了「${rule.title}」。已超过前 3 次提醒，'
              '确认后将立即从对方账户扣除 ${rule.penaltyPrice} 家分，不能学习免除。',
      confirmLabel: '确认发起',
      destructive: !willWaive,
    );
    if (!confirmed || !mounted) {
      return;
    }
    await _act(
      () => ref
          .read(ruleRepositoryProvider)
          .triggerViolation(rule.id, rule.version),
      successMessage: willWaive ? '已提醒对方，等待对方处理' : '已发起并扣除家分',
    );
  }

  Future<void> _edit() async {
    final rule = _rule;
    final household = ref.read(syncControllerProvider).valueOrNull?.household;
    final userId = ref.read(syncControllerProvider).valueOrNull?.user.id;
    if (rule == null || household == null || userId == null) {
      return;
    }
    final result = await showDialog<RuleFormResult>(
      context: context,
      builder: (_) => RuleFormDialog(
        household: household,
        currentUserId: userId,
        rule: rule,
      ),
    );
    if (result == null || !mounted) {
      return;
    }
    await _act(
      () => ref.read(ruleRepositoryProvider).updateRule(
            rule.id,
            expectedVersion: rule.version,
            title: result.title,
            description: result.description,
            penaltyPrice: result.penaltyPrice,
          ),
      successMessage: '已保存修改',
    );
  }

  Future<void> _deactivate() async {
    final rule = _rule;
    if (rule == null) {
      return;
    }
    final confirmed = await showConfirmDialog(
      context,
      title: '停用雷区约定',
      message: '停用后「${rule.title}」不再生效，历史触发记录会保留。',
      confirmLabel: '停用',
      destructive: true,
    );
    if (!confirmed || !mounted) {
      return;
    }
    await _act(
      () => ref.read(ruleRepositoryProvider).deactivateRule(rule.id),
      successMessage: '已停用雷区约定',
      onSuccess: () {
        if (mounted) {
          context.pop();
        }
      },
    );
  }

  Future<void> _counterOffer() async {
    final rule = _rule;
    if (rule == null) {
      return;
    }
    final result = await showDialog<RuleOfferResult>(
      context: context,
      builder: (_) => RuleOfferDialog(currentPrice: rule.penaltyPrice),
    );
    if (result == null || !mounted) {
      return;
    }
    await _act(
      () => ref.read(ruleRepositoryProvider).submitOffer(
            ruleId: rule.id,
            amount: result.amount,
            reason: result.reason,
            expectedVersion: rule.version,
          ),
      successMessage: '议价已发出，等待对方回应',
    );
  }

  Future<void> _resolveOffer(RuleOfferDto offer, bool accept) async {
    final rule = _rule;
    if (rule == null) {
      return;
    }
    if (accept) {
      final confirmed = await showConfirmDialog(
        context,
        title: '接受议价',
        message: '接受后，惩罚值将从 ${rule.penaltyPrice} 家分调整为 ${offer.amount} 家分。',
        confirmLabel: '接受',
      );
      if (!confirmed || !mounted) {
        return;
      }
    }
    await _act(
      () => ref.read(ruleRepositoryProvider).resolveOffer(
            offerId: offer.id,
            accept: accept,
            expectedVersion: rule.version,
          ),
      successMessage: accept ? '已接受议价' : '已拒绝议价',
    );
  }

  Future<void> _learn(RuleViolationDto violation) async {
    final passed = await showDialog<bool>(
      context: context,
      builder: (_) => const RuleLearningDialog(),
    );
    if (passed != true || !mounted) {
      return;
    }
    await _act(
      () => ref
          .read(ruleRepositoryProvider)
          .learnViolation(violation.id, violation.version),
      successMessage: '学习通过，本次扣分已免除',
    );
  }

  Future<void> _pay(RuleViolationDto violation, String authorName) async {
    final confirmed = await showConfirmDialog(
      context,
      title: '接受扣分',
      message: '确认接受本次扣分？将从你的账户转给 $authorName '
          '${violation.penaltyPrice} 家分。',
      confirmLabel: '接受扣分',
      destructive: true,
    );
    if (!confirmed || !mounted) {
      return;
    }
    await _act(
      () => ref
          .read(ruleRepositoryProvider)
          .payViolation(violation.id, violation.version),
      successMessage: '已接受扣分',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('雷区详情'),
        actions: [
          IconButton(
            key: const ValueKey<String>('refreshRuleButton'),
            tooltip: '刷新',
            icon: const Icon(Icons.refresh),
            onPressed: _loading || _acting ? null : _load,
          ),
        ],
      ),
      body: _buildBody(context),
    );
  }

  Widget _buildBody(BuildContext context) {
    final rule = _rule;
    if (rule == null) {
      if (_loading) {
        return const Center(child: CircularProgressIndicator());
      }
      return ErrorView(
        message: _failure?.message ?? '加载失败',
        onRetry: _load,
      );
    }
    final snapshot = ref.watch(syncControllerProvider).valueOrNull;
    final household = snapshot?.household;
    final userId = snapshot?.user.id;
    if (household == null || userId == null) {
      return const Center(child: CircularProgressIndicator());
    }
    final theme = Theme.of(context);
    final authorName = rulePersonLabel(household, rule.authorId, userId);
    final targetName = rulePersonLabel(household, rule.targetId, userId);
    final pendingOffer = rule.pendingOffer;
    final pendingViolation = rule.pendingViolation;
    final hasAuthorActions = rule.can(RuleAllowedActions.trigger) ||
        rule.can(RuleAllowedActions.edit) ||
        rule.can(RuleAllowedActions.deactivate);
    final hasTargetAction = rule.can(RuleAllowedActions.counterOffer);

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          rule.title,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Chip(
                        label: Text(rule.isActive ? '生效中' : '已停用'),
                        visualDensity: VisualDensity.compact,
                      ),
                    ],
                  ),
                  if (rule.description.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(rule.description, style: theme.textTheme.bodyMedium),
                  ],
                  const SizedBox(height: 12),
                  Text(
                    '惩罚值 ${rule.penaltyPrice} 家分',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text('写下人：$authorName', style: theme.textTheme.bodySmall),
                  Text('约定对象：$targetName', style: theme.textTheme.bodySmall),
                  const SizedBox(height: 8),
                  Text(
                    '已触发 ${rule.violationCount} 次 · '
                    '前 3 次提醒机会还剩 ${rule.waivableRemaining} 次',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '规则：同一条约定前 3 次触发会先提醒对方，对方可以学习免除或接受扣分；'
                    '第 4 次起触发必定扣除约定家分，不能再学习免除。'
                    '对方可以事先对惩罚值议价。',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.outline,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (pendingViolation != null) ...[
            const SizedBox(height: 12),
            Card(
              key: const ValueKey<String>('pendingViolationCard'),
              color: theme.colorScheme.tertiaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '待处理提醒：第 ${pendingViolation.sequenceNo} 次触发 · '
                      '${pendingViolation.penaltyPrice} 家分',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: theme.colorScheme.onTertiaryContainer,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      rule.targetId == userId
                          ? '请选择去学习免除本次扣分，或直接接受扣分。'
                          : '已提醒对方，等待对方选择学习免除或接受扣分。',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onTertiaryContainer,
                      ),
                    ),
                    if (rule.targetId == userId) ...[
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          if (pendingViolation.can(RuleAllowedActions.learn))
                            FilledButton.icon(
                              key: const ValueKey<String>('learnViolationButton'),
                              onPressed: _acting
                                  ? null
                                  : () => _learn(pendingViolation),
                              icon: const Icon(Icons.school_outlined),
                              label: const Text('去学习免除'),
                            ),
                          if (pendingViolation.can(RuleAllowedActions.pay))
                            OutlinedButton.icon(
                              key: const ValueKey<String>('payViolationButton'),
                              onPressed: _acting
                                  ? null
                                  : () => _pay(pendingViolation, authorName),
                              icon: const Icon(Icons.payments_outlined),
                              label: Text(
                                '接受扣分（${pendingViolation.penaltyPrice} 家分）',
                              ),
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
          if (pendingOffer != null) ...[
            const SizedBox(height: 12),
            Card(
              key: const ValueKey<String>('pendingOfferCard'),
              color: theme.colorScheme.primaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '议价中（第 ${pendingOffer.roundNo} 轮）：期望 '
                      '${pendingOffer.amount} 家分',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: theme.colorScheme.onPrimaryContainer,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${rulePersonLabel(household, pendingOffer.proposerId, userId)}'
                      ' 提出：${pendingOffer.reason}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onPrimaryContainer,
                      ),
                    ),
                    if (rule.authorId == userId) ...[
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          if (rule.can(RuleAllowedActions.acceptOffer))
                            FilledButton(
                              key: const ValueKey<String>('acceptRuleOfferButton'),
                              onPressed: _acting
                                  ? null
                                  : () => _resolveOffer(pendingOffer, true),
                              child: const Text('接受议价'),
                            ),
                          if (rule.can(RuleAllowedActions.declineOffer))
                            OutlinedButton(
                              key: const ValueKey<String>('declineRuleOfferButton'),
                              onPressed: _acting
                                  ? null
                                  : () => _resolveOffer(pendingOffer, false),
                              child: const Text('拒绝议价'),
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
          if (hasAuthorActions || hasTargetAction || pendingViolation == null) ...[
            const SizedBox(height: 12),
            if (hasAuthorActions || hasTargetAction)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      if (rule.can(RuleAllowedActions.trigger))
                        FilledButton.icon(
                          key: const ValueKey<String>('triggerViolationButton'),
                          onPressed: _acting ? null : _trigger,
                          icon: const Icon(Icons.gavel_outlined),
                          label: Text(
                            '发起扣除（第 ${rule.violationCount + 1} 次）',
                          ),
                        ),
                      if (rule.can(RuleAllowedActions.counterOffer))
                        OutlinedButton.icon(
                          key: const ValueKey<String>('counterRuleOfferButton'),
                          onPressed: _acting ? null : _counterOffer,
                          icon: const Icon(Icons.handshake_outlined),
                          label: const Text('对惩罚值议价'),
                        ),
                      if (rule.can(RuleAllowedActions.edit))
                        OutlinedButton(
                          key: const ValueKey<String>('editRuleButton'),
                          onPressed: _acting ? null : _edit,
                          child: const Text('编辑约定'),
                        ),
                      if (rule.can(RuleAllowedActions.deactivate))
                        TextButton(
                          key: const ValueKey<String>('deactivateRuleButton'),
                          onPressed: _acting ? null : _deactivate,
                          child: const Text('停用约定'),
                        ),
                    ],
                  ),
                ),
              ),
          ],
          SectionTitle('议价记录（${rule.offers.length}）'),
          if (rule.offers.isEmpty)
            const EmptyState(message: '暂无议价记录', icon: Icons.handshake_outlined)
          else
            ...rule.offers.map(
              (offer) => Card(
                key: ValueKey<String>('offer-${offer.id}'),
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  title: Text(
                    '第 ${offer.roundNo} 轮 · ${offer.amount} 家分 · '
                    '${offerStatusLabel(offer.status)}',
                  ),
                  subtitle: Text(
                    '${rulePersonLabel(household, offer.proposerId, userId)}：'
                    '${offer.reason}\n${formatShortDateTime(offer.createdAt)}',
                  ),
                  isThreeLine: true,
                ),
              ),
            ),
          SectionTitle('触发记录（${rule.violations.length}）'),
          if (rule.violations.isEmpty)
            const EmptyState(message: '暂无触发记录', icon: Icons.history)
          else
            ...rule.violations.map(
              (violation) => Card(
                key: ValueKey<String>('violation-${violation.id}'),
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: CircleAvatar(child: Text('${violation.sequenceNo}')),
                  title: Text(
                    '第 ${violation.sequenceNo} 次 · '
                    '${violation.penaltyPrice} 家分 · '
                    '${violationStatusLabel(violation.status)}',
                  ),
                  subtitle: Text(formatDateTime(violation.createdAt)),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
