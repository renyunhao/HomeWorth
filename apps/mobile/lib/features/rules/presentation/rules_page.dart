import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/app_failure.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/failure_presenter.dart';
import '../../household/data/household_models.dart';
import '../../sync/presentation/sync_controller.dart';
import '../data/rule_models.dart';
import '../data/rule_repository.dart';
import 'rule_form_dialog.dart';
import 'rule_labels.dart';

class RulesPage extends ConsumerStatefulWidget {
  const RulesPage({super.key});

  @override
  ConsumerState<RulesPage> createState() => _RulesPageState();
}

class _RulesPageState extends ConsumerState<RulesPage> {
  bool _busy = false;

  Future<void> _refresh() async {
    try {
      await ref.read(syncControllerProvider.notifier).refresh();
    } on AppFailure catch (failure) {
      if (mounted) {
        await showFailure(context, failure);
      }
    }
  }

  Future<void> _openCreate() async {
    final snapshot = ref.read(syncControllerProvider).valueOrNull;
    if (snapshot == null || snapshot.household == null) {
      return;
    }
    final household = snapshot.household!;
    final otherMembers = household.members
        .where((member) => member.userId != snapshot.user.id)
        .toList();
    if (otherMembers.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('家庭至少需要两名成员，才能写下雷区约定')),
      );
      return;
    }
    final result = await showDialog<RuleFormResult>(
      context: context,
      builder: (_) => RuleFormDialog(
        household: household,
        currentUserId: snapshot.user.id,
      ),
    );
    if (result == null || !mounted || _busy) {
      return;
    }
    setState(() => _busy = true);
    try {
      final response = await ref.read(ruleRepositoryProvider).createRule(
            targetId: result.targetId,
            title: result.title,
            description: result.description,
            penaltyPrice: result.penaltyPrice,
          );
      ref.read(syncControllerProvider.notifier).applyRuleMutation(response);
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('已写下雷区约定')));
      }
    } on AppFailure catch (failure) {
      if (mounted) {
        await showFailure(context, failure);
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final snapshot = ref.watch(syncControllerProvider).valueOrNull;
    final household = snapshot?.household;
    if (snapshot == null || household == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final userId = snapshot.user.id;
    final rules = snapshot.rules;

    bool needsAction(RuleSummaryDto rule) {
      final pendingForMe = rule.targetId == userId &&
          rule.pendingViolationId != null &&
          rule.can(RuleAllowedActions.learn);
      final offerForMe = rule.authorId == userId &&
          rule.pendingOfferId != null &&
          (rule.can(RuleAllowedActions.acceptOffer) ||
              rule.can(RuleAllowedActions.declineOffer));
      return pendingForMe || offerForMe;
    }

    final attention = rules.where(needsAction).toList();
    final authored = rules
        .where((rule) => rule.authorId == userId && !needsAction(rule))
        .toList();
    final targeted = rules
        .where((rule) => rule.targetId == userId && !needsAction(rule))
        .toList();
    final others = rules
        .where((rule) =>
            rule.authorId != userId &&
            rule.targetId != userId &&
            !needsAction(rule))
        .toList();

    Widget card(RuleSummaryDto rule) => Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: _RuleCard(
            rule: rule,
            household: household,
            currentUserId: userId,
            onTap: () => context.push('/rules/${rule.id}'),
          ),
        );

    return Scaffold(
      appBar: AppBar(
        title: const Text('雷区'),
        actions: [
          IconButton(
            key: const ValueKey<String>('refreshRulesButton'),
            tooltip: '刷新',
            icon: const Icon(Icons.refresh),
            onPressed: _busy ? null : _refresh,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const ValueKey<String>('createRuleFab'),
        heroTag: 'rulesCreateFab',
        onPressed: _busy ? null : _openCreate,
        icon: const Icon(Icons.add),
        label: const Text('写雷区'),
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Text(
                  '写下你讨厌对方对你做的事，并约定惩罚家分。'
                  '对方做了就可以发起扣除：同一条约定前 3 次会先提醒对方，'
                  '对方可通过学习免除或接受扣分；第 4 次起必定扣除。'
                  '对方也可以事先对惩罚值议价。',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ),
            if (rules.isEmpty)
              Column(
                children: [
                  const EmptyState(
                    message: '还没有雷区约定',
                    icon: Icons.shield_outlined,
                    subtitle: '把不能接受的边界写下来，让家分替你说话',
                  ),
                  FilledButton.icon(
                    key: const ValueKey<String>('createRuleButton'),
                    onPressed: _busy ? null : _openCreate,
                    icon: const Icon(Icons.add),
                    label: const Text('写下第一条雷区'),
                  ),
                ],
              ),
            if (attention.isNotEmpty) ...[
              const SectionTitle('需要我处理'),
              ...attention.map(card),
            ],
            if (authored.isNotEmpty) ...[
              SectionTitle('我写下的（${authored.length}）'),
              ...authored.map(card),
            ],
            if (targeted.isNotEmpty) ...[
              SectionTitle('对我写下的（${targeted.length}）'),
              ...targeted.map(card),
            ],
            if (others.isNotEmpty) ...[
              SectionTitle('家庭其他约定（${others.length}）'),
              ...others.map(card),
            ],
          ],
        ),
      ),
    );
  }
}

class _RuleCard extends StatelessWidget {
  const _RuleCard({
    required this.rule,
    required this.household,
    required this.currentUserId,
    required this.onTap,
  });

  final RuleSummaryDto rule;
  final HouseholdDto household;
  final String currentUserId;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final author = rulePersonLabel(household, rule.authorId, currentUserId);
    final target = rulePersonLabel(household, rule.targetId, currentUserId);
    final pendingViolation = rule.pendingViolationId != null;
    final pendingOffer = rule.pendingOfferId != null;

    String? notice;
    Color? noticeColor;
    if (pendingViolation) {
      notice = rule.targetId == currentUserId
          ? '第 ${rule.pendingViolationSequence} 次触发待你处理：学习免除或接受扣分'
          : '第 ${rule.pendingViolationSequence} 次触发已提醒，等待对方处理';
      noticeColor = theme.colorScheme.tertiary;
    } else if (pendingOffer) {
      notice = rule.authorId == currentUserId
          ? '对方议价 ${rule.pendingOfferAmount} 家分，待你回应'
          : '议价中：期望 ${rule.pendingOfferAmount} 家分，等待对方回应';
      noticeColor = theme.colorScheme.primary;
    }

    return Card(
      key: ValueKey<String>('ruleCard-${rule.id}'),
      margin: EdgeInsets.zero,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      rule.title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${rule.penaltyPrice} 家分',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              if (rule.description.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  rule.description,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
              const SizedBox(height: 8),
              Text(
                '$author → $target',
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 2),
              Text(
                rule.waivableRemaining > 0
                    ? '已触发 ${rule.violationCount} 次 · 前 3 次可学习免除，还剩 ${rule.waivableRemaining} 次'
                    : '已触发 ${rule.violationCount} 次 · 再触发必定扣除',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.outline,
                ),
              ),
              if (notice != null) ...[
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: noticeColor!.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    notice,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: noticeColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
