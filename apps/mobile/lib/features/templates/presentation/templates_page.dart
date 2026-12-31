import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/app_failure.dart';
import '../../../shared/widgets/confirm_dialog.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/failure_presenter.dart';
import '../../sync/presentation/sync_controller.dart';
import '../data/template_models.dart';
import '../data/template_repository.dart';
import 'recommended_templates_sheet.dart';

class TemplatesPage extends ConsumerStatefulWidget {
  const TemplatesPage({super.key});

  @override
  ConsumerState<TemplatesPage> createState() => _TemplatesPageState();
}

class _TemplatesPageState extends ConsumerState<TemplatesPage> {
  bool _busy = false;

  Future<void> _openCreate() async {
    final result = await showDialog<_TemplateFormResult>(
      context: context,
      builder: (_) => const _TemplateFormDialog(),
    );
    if (result == null || !mounted) {
      return;
    }
    await _run(() async {
      final response = await ref.read(templateRepositoryProvider).create(
            category: result.category,
            title: result.title,
            description: result.description,
            defaultPrice: result.defaultPrice,
          );
      ref.read(syncControllerProvider.notifier).applyTemplate(response.template);
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('已新增清单项')));
      }
    });
  }

  Future<void> _openEdit(TaskTemplate template) async {
    final result = await showDialog<_TemplateFormResult>(
      context: context,
      builder: (_) => _TemplateFormDialog(template: template),
    );
    if (result == null || !mounted) {
      return;
    }
    await _run(() async {
      final response = await ref.read(templateRepositoryProvider).update(
            template.id,
            category: result.category,
            title: result.title,
            description: result.description,
            defaultPrice: result.defaultPrice,
          );
      ref.read(syncControllerProvider.notifier).applyTemplate(response.template);
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('已保存修改')));
      }
    });
  }

  Future<void> _deactivate(TaskTemplate template) async {
    final confirmed = await showConfirmDialog(
      context,
      title: '停用清单项',
      message: '停用后家人将不能再用「${template.title}」快捷发单，历史订单不受影响。',
      confirmLabel: '停用',
      destructive: true,
    );
    if (!confirmed || !mounted) {
      return;
    }
    await _run(() async {
      final response =
          await ref.read(templateRepositoryProvider).deactivate(template.id);
      ref.read(syncControllerProvider.notifier).applyTemplate(response.template);
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('已停用')));
      }
    });
  }

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) {
      return;
    }
    setState(() => _busy = true);
    try {
      await action();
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
    final userId = snapshot?.user.id;
    final templates = snapshot?.templates ?? const <TaskTemplate>[];
    final dislike = templates
        .where((item) => item.category == TemplateCategory.dislike)
        .toList();
    final like = templates
        .where((item) => item.category == TemplateCategory.like)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('事务清单'),
        actions: [
          IconButton(
            key: const ValueKey<String>('addTemplateButton'),
            tooltip: '新增清单项',
            icon: const Icon(Icons.add),
            onPressed: _busy ? null : _openCreate,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Text(
                '清单只是快捷模板：发布订单时可以修改标题、说明和币值。'
                '「不喜欢」用于悬赏纠正，「喜欢」用于鼓励家人；家分只在家庭内部流转。',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              key: const ValueKey<String>('recommendedTemplatesButton'),
              leading: const Icon(Icons.auto_awesome_outlined),
              title: const Text('推荐模板'),
              subtitle: const Text('不喜欢、喜欢各有 8 条常见事务，一键添加到清单'),
              trailing: const Icon(Icons.chevron_right),
              onTap: _busy ? null : () => showRecommendedTemplatesSheet(context),
            ),
          ),
          SectionTitle('不喜欢清单（${dislike.length}）'),
          if (dislike.isEmpty)
            const EmptyState(
              message: '还没有不喜欢清单项',
              subtitle: '点右上角 + 新增一条，发布悬赏时可直接引用',
            )
          else
            ...dislike.map((item) => _TemplateCard(
                  template: item,
                  isOwner: item.ownerId == userId,
                  busy: _busy,
                  onUse: () => context.push('/orders/new?templateId=${item.id}'),
                  onEdit: () => _openEdit(item),
                  onDeactivate: () => _deactivate(item),
                )),
          SectionTitle('喜欢清单（${like.length}）'),
          if (like.isEmpty)
            const EmptyState(
              message: '还没有喜欢清单项',
              subtitle: '把希望家人多做的小事记下来，用家分表达感谢',
            )
          else
            ...like.map((item) => _TemplateCard(
                  template: item,
                  isOwner: item.ownerId == userId,
                  busy: _busy,
                  onUse: () => context.push('/orders/new?templateId=${item.id}'),
                  onEdit: () => _openEdit(item),
                  onDeactivate: () => _deactivate(item),
                )),
        ],
      ),
    );
  }
}

class _TemplateCard extends StatelessWidget {
  const _TemplateCard({
    required this.template,
    required this.isOwner,
    required this.busy,
    required this.onUse,
    required this.onEdit,
    required this.onDeactivate,
  });

  final TaskTemplate template;
  final bool isOwner;
  final bool busy;
  final VoidCallback onUse;
  final VoidCallback onEdit;
  final VoidCallback onDeactivate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      key: ValueKey<String>('templateCard-${template.id}'),
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    template.title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Text(
                  '默认 ${template.defaultPrice} 家分',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            if (template.description.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                template.description,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (isOwner) ...[
                  TextButton(
                    key: ValueKey<String>('editTemplate-${template.id}'),
                    onPressed: busy ? null : onEdit,
                    child: const Text('编辑'),
                  ),
                  TextButton(
                    key: ValueKey<String>('deactivateTemplate-${template.id}'),
                    onPressed: busy ? null : onDeactivate,
                    child: const Text('停用'),
                  ),
                ],
                FilledButton.tonal(
                  key: ValueKey<String>('useTemplate-${template.id}'),
                  onPressed: onUse,
                  child: const Text('用它发单'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TemplateFormResult {
  const _TemplateFormResult({
    required this.category,
    required this.title,
    required this.description,
    required this.defaultPrice,
  });

  final TemplateCategory category;
  final String title;
  final String description;
  final int defaultPrice;
}

class _TemplateFormDialog extends StatefulWidget {
  const _TemplateFormDialog({this.template});

  final TaskTemplate? template;

  @override
  State<_TemplateFormDialog> createState() => _TemplateFormDialogState();
}

class _TemplateFormDialogState extends State<_TemplateFormDialog> {
  late TemplateCategory _category;
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _priceController;
  String? _error;

  @override
  void initState() {
    super.initState();
    final template = widget.template;
    _category = template?.category ?? TemplateCategory.dislike;
    _titleController = TextEditingController(text: template?.title ?? '');
    _descriptionController =
        TextEditingController(text: template?.description ?? '');
    _priceController = TextEditingController(
      text: template == null ? '' : '${template.defaultPrice}',
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  void _submit() {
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
    Navigator.of(context).pop(
      _TemplateFormResult(
        category: _category,
        title: title,
        description: description,
        defaultPrice: price,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.template == null ? '新增清单项' : '编辑清单项'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SegmentedButton<TemplateCategory>(
              segments: const [
                ButtonSegment(
                  value: TemplateCategory.dislike,
                  label: Text('不喜欢'),
                ),
                ButtonSegment(
                  value: TemplateCategory.like,
                  label: Text('喜欢'),
                ),
              ],
              selected: {_category},
              onSelectionChanged: (selection) {
                setState(() => _category = selection.first);
              },
            ),
            const SizedBox(height: 12),
            TextField(
              key: const ValueKey<String>('templateTitleField'),
              controller: _titleController,
              maxLength: 100,
              decoration: const InputDecoration(labelText: '标题'),
            ),
            TextField(
              key: const ValueKey<String>('templateDescriptionField'),
              controller: _descriptionController,
              maxLines: 2,
              maxLength: 1000,
              decoration: const InputDecoration(labelText: '说明（可选）'),
            ),
            TextField(
              key: const ValueKey<String>('templatePriceField'),
              controller: _priceController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: '默认币值（家分）',
                hintText: '正整数',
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
          key: const ValueKey<String>('saveTemplateButton'),
          onPressed: _submit,
          child: const Text('保存'),
        ),
      ],
    );
  }
}