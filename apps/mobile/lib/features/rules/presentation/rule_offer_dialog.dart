import 'package:flutter/material.dart';

class RuleOfferResult {
  const RuleOfferResult({required this.amount, required this.reason});

  final int amount;
  final String reason;
}

class RuleOfferDialog extends StatefulWidget {
  const RuleOfferDialog({super.key, required this.currentPrice});

  final int currentPrice;

  @override
  State<RuleOfferDialog> createState() => _RuleOfferDialogState();
}

class _RuleOfferDialogState extends State<RuleOfferDialog> {
  late final TextEditingController _amountController;
  final TextEditingController _reasonController = TextEditingController();
  String? _error;

  @override
  void initState() {
    super.initState();
    _amountController = TextEditingController(text: '${widget.currentPrice}');
  }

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
      setState(() => _error = '议价金额必须为正整数');
      return;
    }
    if (reason.isEmpty) {
      setState(() => _error = '请填写议价理由');
      return;
    }
    Navigator.of(context).pop(RuleOfferResult(amount: amount, reason: reason));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('对惩罚值议价'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '当前惩罚值：${widget.currentPrice} 家分。提出你认为更合适的金额，由对方决定是否接受。',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            TextField(
              key: const ValueKey<String>('offerAmountField'),
              controller: _amountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: '期望惩罚家分',
                hintText: '正整数',
              ),
            ),
            TextField(
              key: const ValueKey<String>('offerReasonField'),
              controller: _reasonController,
              maxLines: 3,
              maxLength: 500,
              decoration: const InputDecoration(
                labelText: '理由',
                hintText: '说说为什么这个金额更合适',
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('取消'),
        ),
        FilledButton(
          key: const ValueKey<String>('submitOfferButton'),
          onPressed: _submit,
          child: const Text('发出议价'),
        ),
      ],
    );
  }
}
