import 'package:flutter/material.dart';

import '../../core/utils/formatters.dart';
import '../../features/orders/data/order_models.dart';
import 'status_badge.dart';

class OrderCard extends StatelessWidget {
  const OrderCard({
    super.key,
    required this.order,
    this.onTap,
    this.memberName,
  });

  final OrderSummaryDto order;
  final VoidCallback? onTap;
  final String? memberName;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final content = Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              TagBadge(label: order.type.label),
              const SizedBox(width: 8),
              OrderStatusBadge(status: order.status),
              const Spacer(),
              Text(
                formatShortDateTime(order.createdAt),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.outline,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            order.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          if (order.description.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              order.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
          const SizedBox(height: 10),
          Row(
            children: [
              Text(
                '当前币价 ${formatBalance(order.currentPrice)}',
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (order.acceptedPrice != null) ...[
                const SizedBox(width: 8),
                Text(
                  '成交 ${formatBalance(order.acceptedPrice!)}',
                  style: theme.textTheme.bodySmall,
                ),
              ],
              const Spacer(),
              if (memberName != null)
                Text(
                  memberName!,
                  style: theme.textTheme.bodySmall,
                ),
            ],
          ),
        ],
      ),
    );
    return Card(
      key: ValueKey<String>('orderCard-${order.id}'),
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