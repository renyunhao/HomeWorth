import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/app_failure.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/balance_card.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/failure_presenter.dart';
import '../../sync/presentation/sync_controller.dart';
import '../data/wallet_models.dart';
import '../data/wallet_repository.dart';

class WalletPage extends ConsumerWidget {
  const WalletPage({super.key});

  Future<void> _refresh(BuildContext context, WidgetRef ref) async {
    try {
      await ref.read(syncControllerProvider.notifier).refresh();
    } on AppFailure catch (failure) {
      if (context.mounted) {
        await showFailure(context, failure);
      }
    }
    ref.invalidate(walletLedgerProvider);
    try {
      await ref.read(walletLedgerProvider.future);
    } on AppFailure catch (failure) {
      if (context.mounted) {
        await showFailure(context, failure);
      }
    }
  }

  String _typeLabel(String type) => switch (type) {
        'MINT' => '初始铸币',
        'ESCROW_HOLD' => '扣入托管',
        'ESCROW_RELEASE' => '托管释放',
        'ESCROW_REFUND' => '托管退回',
        'ESCROW_ADJUST' => '托管调价',
        'TRANSFER' => '转账结算',
        'PENALTY_TRANSFER' => '雷区扣分',
        _ => type,
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snapshot = ref.watch(syncControllerProvider).valueOrNull;
    final asyncLedger = ref.watch(walletLedgerProvider);
    ref.listen<WalletDto?>(
      syncControllerProvider.select((state) => state.value?.wallet),
      (previous, next) {
        if (previous != null &&
            next != null &&
            (previous.availableBalance != next.availableBalance ||
                previous.escrowedAmount != next.escrowedAmount)) {
          ref.invalidate(walletLedgerProvider);
        }
      },
    );

    final syncWallet = snapshot?.wallet ??
        const WalletDto(availableBalance: 0, escrowedAmount: 0);
    final wallet = asyncLedger.valueOrNull?.wallet ?? syncWallet;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('钱包')),
      body: RefreshIndicator(
        onRefresh: () => _refresh(context, ref),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
          children: [
            BalanceCard(wallet: wallet),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                '家分是家庭内部记账单位，由服务端按已确认的事务结算，不可充值、提现或兑换现金。',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.outline,
                ),
              ),
            ),
            const SectionTitle('账本明细'),
            asyncLedger.when(
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: 32),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (error, _) => ErrorView(
                message: error is AppFailure ? error.message : '账本加载失败',
                onRetry: () => ref.invalidate(walletLedgerProvider),
              ),
              data: (ledger) {
                if (ledger.items.isEmpty) {
                  return const EmptyState(
                    message: '暂无账本记录',
                    icon: Icons.receipt_long_outlined,
                  );
                }
                return Card(
                  child: Column(
                    children: [
                      for (final entry in ledger.items)
                        ListTile(
                          key: ValueKey<String>('ledgerItem-${entry.id}'),
                          title: Text(
                            entry.orderTitle?.isNotEmpty == true
                                ? entry.orderTitle!
                                : _typeLabel(entry.transactionType),
                          ),
                          subtitle: Text(
                            '${_typeLabel(entry.transactionType)} · 余额 ${entry.balanceAfter} 家分 · ${formatShortDateTime(entry.createdAt)}',
                          ),
                          trailing: Text(
                            formatSignedAmount(entry.amount),
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: entry.amount >= 0
                                  ? const Color(0xFF1F7A45)
                                  : theme.colorScheme.error,
                            ),
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}