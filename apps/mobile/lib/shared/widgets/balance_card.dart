import 'package:flutter/material.dart';

import '../../core/utils/formatters.dart';
import '../../features/wallet/data/wallet_models.dart';

class BalanceCard extends StatelessWidget {
  const BalanceCard({super.key, required this.wallet, this.onTap});

  final WalletDto wallet;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final content = Padding(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('可用余额', style: theme.textTheme.labelLarge),
              const Spacer(),
              Text(
                '托管中 ${formatBalance(wallet.escrowedAmount)}',
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                '${wallet.availableBalance}',
                key: const ValueKey<String>('balanceAvailable'),
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(width: 6),
              Text('家分', style: theme.textTheme.titleMedium),
              const Spacer(),
              if (onTap != null)
                Icon(Icons.chevron_right, color: theme.colorScheme.outline),
            ],
          ),
        ],
      ),
    );
    return Card(
      child: onTap == null
          ? content
          : InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: onTap,
              child: content,
            ),
    );
  }
}