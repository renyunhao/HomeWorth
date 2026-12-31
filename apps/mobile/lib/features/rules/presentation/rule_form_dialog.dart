import 'package:flutter/material.dart';

import '../../household/data/household_models.dart';
import '../data/rule_models.dart';

class RuleFormResult {
  const RuleFormResult({
    required this.targetId,
    required this.title,
    required this.description,
    required this.penaltyPrice,
  });

  final String targetId;
  final String title;
  final String description;
  final int penaltyPrice;
}

class RuleFormDialog extends StatefulWidget {
  const RuleFormDialog({
    super.key,
    required this.household,
    required this.currentUserId,
    this.rule,
  });

  final HouseholdDto household;
  final String currentUserId;
  final RuleDto? rule;

  @override
  State<RuleFormDialog> createState() => _RuleFormDialogState();
}

class _RuleFormDialogState extends State<RuleFormDialog> {
  String? _targetId;
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _priceController;
  String? _error;

  bool get _isEdit => widget.rule != null;

  String _targetName() {
    final targetId = widget.rule?.targetId;
    for (final member in widget.household.members) {
      if (member.userId == targetId) {
        return member.nickname;
      }
    }
    return '成员';
  }

  @override
  void initState() {
    super.initState();
    final rule = widget.rule;
    _targetId = rule?.targetId;
    _titleController = TextEditingController(text: rule?.title ?? '');
    _descriptionController =
        TextEditingController(text: rule?.description ?? '');
    _priceController =
        TextEditingController(text: rule == null ? '' : '${rule.penaltyPrice}');
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  void _submit() {
    final targetId = _targetId;
    final title = _titleController.text.trim();
    final description = _descriptionController.text.trim();
    final price = int.tryParse(_priceController.text.trim());
    if (!_isEdit && targetId == null) {
      setState(() => _error = '请选择约定对象');
      return;
    }
    if (title.isEmpty) {
      setState(() => _error = '请填写你讨厌对方做的事');
      return;
    }
    if (price == null || price <= 0) {
      setState(() => _error = '惩罚家分必须为正整数');
      return;
    }
    Navigator.of(context).pop(
      RuleFormResult(
        targetId: targetId!,
        title: title,
        description: description,
        penaltyPrice: price,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final otherMembers = widget.household.members
        .where((member) => member.userId != widget.currentUserId)
        .toList();
    return AlertDialog(
      title: Text(_isEdit ? '编辑雷区约定' : '写下雷区'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!_isEdit) ...[
              DropdownButtonFormField<String>(
                key: const ValueKey<String>('ruleTargetDropdown'),
                value: _targetId,
                decoration: const InputDecoration(labelText: '约定对象'),
                items: [
                  for (final member in otherMembers)
                    DropdownMenuItem<String>(
                      value: member.userId,
                      child: Text(member.nickname),
                    ),
                ],
                onChanged: (value) => setState(() {
                  _targetId = value;
                  _error = null;
                }),
              ),
              const SizedBox(height: 12),
            ] else ...[
              Text(
                '约定对象：${_targetName()}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
            ],
            TextField(
              key: const ValueKey<String>('ruleTitleField'),
              controller: _titleController,
              maxLength: 100,
              decoration: const InputDecoration(
                labelText: '你讨厌对方做的事',
                hintText: '例如：洗完碗不擦灶台',
              ),
            ),
            TextField(
              key: const ValueKey<String>('ruleDescriptionField'),
              controller: _descriptionController,
              maxLines: 2,
              maxLength: 1000,
              decoration: const InputDecoration(
                labelText: '补充说明（可选）',
                hintText: '把边界说清楚，减少误会',
              ),
            ),
            TextField(
              key: const ValueKey<String>('rulePriceField'),
              controller: _priceController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: '触发后的惩罚家分',
                hintText: '正整数，从对方账户转给你',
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
          key: const ValueKey<String>('submitRuleButton'),
          onPressed: _submit,
          child: Text(_isEdit ? '保存修改' : '写下约定'),
        ),
      ],
    );
  }
}
