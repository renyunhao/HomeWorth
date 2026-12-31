import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/app_failure.dart';
import '../../../shared/widgets/failure_presenter.dart';
import '../../sync/presentation/sync_controller.dart';
import '../../templates/data/template_models.dart';
import '../data/order_models.dart';
import '../data/order_repository.dart';

class OrderCreatePage extends ConsumerStatefulWidget {
  const OrderCreatePage({super.key, this.initialTemplateId});

  final String? initialTemplateId;

  @override
  ConsumerState<OrderCreatePage> createState() => _OrderCreatePageState();
}

class _OrderCreatePageState extends ConsumerState<OrderCreatePage> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();

  OrderType _type = OrderType.dislikeBounty;
  String? _templateId;
  String? _counterpartyId;
  bool _submitting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final templateId = widget.initialTemplateId;
    if (templateId != null) {
      final templates =
          ref.read(syncControllerProvider).valueOrNull?.templates ?? const [];
      for (final template in templates) {
        if (template.id == templateId) {
          _applyTemplate(template);
          break;
        }
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  void _applyTemplate(TaskTemplate template) {
    _templateId = template.id;
    _type = template.category == TemplateCategory.dislike
        ? OrderType.dislikeBounty
        : OrderType.likeBounty;
    _titleController.text = template.title;
    _descriptionController.text = template.description;
    _priceController.text = '${template.defaultPrice}';
  }

  List<TaskTemplate> _compatibleTemplates(List<TaskTemplate> all) {
    final category = switch (_type) {
      OrderType.dislikeBounty || OrderType.invite => TemplateCategory.dislike,
      OrderType.likeBounty => TemplateCategory.like,
      OrderType.claim => null,
    };
    if (category == null) {
      return const [];
    }
    return all.where((item) => item.category == category).toList();
  }

  void _selectType(OrderType type) {
    setState(() {
      _type = type;
      _error = null;
      if (type == OrderType.claim) {
        _templateId = null;
      }
      if (type != OrderType.invite && type != OrderType.claim) {
        _counterpartyId = null;
      }
    });
  }

  void _selectTemplate(TaskTemplate? template) {
    setState(() {
      if (template == null) {
        _templateId = null;
      } else {
        _applyTemplate(template);
      }
    });
  }

  Future<void> _submit() async {
    final snapshot = ref.read(syncControllerProvider).valueOrNull;
    if (snapshot == null) {
      return;
    }
    final title = _titleController.text.trim();
    final description = _descriptionController.text.trim();
    final price = int.tryParse(_priceController.text.trim());
    if (title.isEmpty) {
      setState(() => _error = '请填写标题');
      return;
    }
    if (price == null || price <= 0) {
      setState(() => _error = '币值必须为正整数');
      return;
    }
    final needsCounterparty =
        _type == OrderType.invite || _type == OrderType.claim;
    if (needsCounterparty && _counterpartyId == null) {
      setState(() => _error = _type == OrderType.invite ? '请选择邀请对象' : '请选择讨要对象');
      return;
    }
    final compatible = _compatibleTemplates(snapshot.templates);
    final templateId =
        _templateId != null && compatible.any((item) => item.id == _templateId)
            ? _templateId
            : null;

    setState(() {
      _error = null;
      _submitting = true;
    });
    try {
      final response = await ref.read(orderRepositoryProvider).createOrder(
            type: _type,
            title: title,
            description: description,
            price: price,
            templateId: templateId,
            counterpartyId: needsCounterparty ? _counterpartyId : null,
          );
      ref.read(syncControllerProvider.notifier).applyOrderMutation(response);
      if (mounted) {
        context.pushReplacement('/orders/${response.order.id}');
      }
    } on AppFailure catch (failure) {
      if (failure is BusinessFailure &&
          failure.code == 'INSUFFICIENT_BALANCE') {
        try {
          await ref.read(syncControllerProvider.notifier).refresh();
        } on AppFailure {
          // 保留旧快照，弹窗仍会显示服务端返回的可用余额。
        }
      }
      if (mounted) {
        await showFailure(context, failure);
      }
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  String get _submitLabel => switch (_type) {
        OrderType.dislikeBounty || OrderType.likeBounty => '发布悬赏',
        OrderType.invite => '发起邀请',
        OrderType.claim => '提交讨要',
      };

  String get _escrowHint => switch (_type) {
        OrderType.dislikeBounty =>
          '发布悬赏不会立即扣币。对方完成并经你确认后，才从你的可用余额扣除币值结算给做事方。',
        OrderType.likeBounty =>
          '发布时会立即把币值从你的可用余额扣入托管；确认完成后释放给做事方，撤单会退回托管。',
        OrderType.invite =>
          '发起邀请时会立即把币值扣入托管；对方接受后开始执行，确认完成后释放给对方。',
        OrderType.claim =>
          '提交讨要不会立即扣币，对方同意或接受你的还价时立即结算给你；对方也可以还价。',
      };

  @override
  Widget build(BuildContext context) {
    final snapshot = ref.watch(syncControllerProvider).valueOrNull;
    if (snapshot == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final household = snapshot.household;
    final members = household?.members
            .where((member) => member.userId != snapshot.user.id)
            .toList() ??
        const [];
    final templates = _compatibleTemplates(snapshot.templates);
    final validTemplateId =
        templates.any((item) => item.id == _templateId) ? _templateId : null;
    final validCounterpartyId =
        members.any((member) => member.userId == _counterpartyId)
            ? _counterpartyId
            : null;
    final needsCounterparty =
        _type == OrderType.invite || _type == OrderType.claim;

    return Scaffold(
      appBar: AppBar(title: const Text('发布事务')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          Text('事务类型', style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final type in OrderType.values)
                ChoiceChip(
                  key: ValueKey<String>('type-${type.wire}'),
                  label: Text(type.label),
                  selected: _type == type,
                  onSelected: (_) => _selectType(type),
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (_type != OrderType.claim) ...[
            DropdownButtonFormField<String?>(
              key: ValueKey<String>('templateDropdown-${_type.wire}'),
              value: validTemplateId,
              decoration: const InputDecoration(labelText: '引用清单项（可选）'),
              items: [
                const DropdownMenuItem<String?>(
                  value: null,
                  child: Text('不引用清单项'),
                ),
                for (final template in templates)
                  DropdownMenuItem<String?>(
                    value: template.id,
                    child: Text('${template.title}（${template.defaultPrice} 家分）'),
                  ),
              ],
              onChanged: (value) {
                if (value == null) {
                  _selectTemplate(null);
                } else {
                  for (final template in templates) {
                    if (template.id == value) {
                      _selectTemplate(template);
                      break;
                    }
                  }
                }
              },
            ),
            const SizedBox(height: 12),
          ],
          TextField(
            key: const ValueKey<String>('orderTitleField'),
            controller: _titleController,
            maxLength: 100,
            decoration: const InputDecoration(labelText: '标题'),
          ),
          const SizedBox(height: 8),
          TextField(
            key: const ValueKey<String>('orderDescriptionField'),
            controller: _descriptionController,
            maxLines: 3,
            maxLength: 1000,
            decoration: const InputDecoration(labelText: '说明（可选）'),
          ),
          const SizedBox(height: 8),
          TextField(
            key: const ValueKey<String>('orderPriceField'),
            controller: _priceController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: '币值（家分）',
              hintText: '正整数',
            ),
          ),
          if (needsCounterparty) ...[
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              key: ValueKey<String>('counterpartyDropdown-${_type.wire}'),
              value: validCounterpartyId,
              decoration: InputDecoration(
                labelText: _type == OrderType.invite ? '邀请对象' : '讨要对象',
              ),
              items: [
                for (final member in members)
                  DropdownMenuItem<String>(
                    value: member.userId,
                    child: Text(member.nickname),
                  ),
              ],
              onChanged: (value) => setState(() => _counterpartyId = value),
            ),
          ],
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.info_outline, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _escrowHint,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 10),
            Text(
              _error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ],
          const SizedBox(height: 16),
          FilledButton(
            key: const ValueKey<String>('submitOrderButton'),
            onPressed: _submitting ? null : _submit,
            child: _submitting
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(_submitLabel),
          ),
        ],
      ),
    );
  }
}