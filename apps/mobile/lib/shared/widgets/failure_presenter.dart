import 'package:flutter/material.dart';

import '../../core/network/app_failure.dart';

/// 余额不足必须弹窗明确展示当前余额与所需金额，其余失败用 SnackBar 提示。
Future<void> showFailure(BuildContext context, AppFailure failure) async {
  if (failure is BusinessFailure && failure.code == 'INSUFFICIENT_BALANCE') {
    final balance = failure.availableBalance;
    final required = failure.requiredPrice;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('家分不足'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              balance == null ? '当前可用余额不足。' : '当前可用余额：$balance 家分',
            ),
            const SizedBox(height: 6),
            Text(required == null ? '所需家分不足。' : '本次需要：$required 家分'),
            const SizedBox(height: 12),
            const Text('本次操作未扣款。可以发起还价，或先完成其他事务赚取家分。'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('知道了'),
          ),
        ],
      ),
    );
    return;
  }

  final messenger = ScaffoldMessenger.maybeOf(context);
  if (messenger == null) {
    return;
  }
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(SnackBar(content: Text(failure.message)));
}