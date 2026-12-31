import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/app_failure.dart';
import '../../../shared/widgets/failure_presenter.dart';
import '../../sync/presentation/sync_controller.dart';
import '../data/recommended_templates.dart';
import '../data/template_models.dart';
import '../data/template_repository.dart';

Future<void> showRecommendedTemplatesSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (_) => const _RecommendedTemplatesSheet(),
  );
}

class _RecommendedTemplatesSheet extends ConsumerStatefulWidget {
  const _RecommendedTemplatesSheet();

  @override
  ConsumerState<_RecommendedTemplatesSheet> createState() =>
      _RecommendedTemplatesSheetState();
}

class _RecommendedTemplatesSheetState
    extends ConsumerState<_RecommendedTemplatesSheet> {
  String? _busyKey;

  String _presetKey(RecommendedTemplate item) =>
      '${item.category.wire}:${item.title}';

  Future<void> _add(RecommendedTemplate item) async {
    final key = _presetKey(item);
    if (_busyKey != null) {
      return;
    }
    setState(() => _busyKey = key);
    try {
      final response = await ref.read(templateRepositoryProvider).create(
            category: item.category,
            title: item.title,
            description: item.description,
            defaultPrice: item.defaultPrice,
          );
      ref.read(syncControllerProvider.notifier).applyTemplate(response.template);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('已添加「${item.title}」到清单')),
        );
      }
    } on AppFailure catch (failure) {
      if (mounted) {
        await showFailure(context, failure);
      }
    } finally {
      if (mounted) {
        setState(() => _busyKey = null);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final snapshot = ref.watch(syncControllerProvider).valueOrNull;
    final templates = snapshot?.templates ?? const <TaskTemplate>[];
    final existing = templates
        .map((item) => '${item.category.wire}:${item.title.trim()}')
        .toSet();
    final dislike = recommendedTemplates
        .where((item) => item.category == TemplateCategory.dislike)
        .toList();
    final like = recommendedTemplates
        .where((item) => item.category == TemplateCategory.like)
        .toList();

    Widget buildItem(RecommendedTemplate item, int index) {
      final key = _presetKey(item);
      final already = existing.contains(key);
      final busy = _busyKey == key;
      final categoryWire = item.category.wire;
      return Card(
        key: ValueKey<String>('recommendedTemplate-$categoryWire-$index'),
        margin: const EdgeInsets.only(bottom: 8),
        child: ListTile(
          title: Row(
            children: [
              Expanded(
                child: Text(
                  item.title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                '${item.defaultPrice} 家分',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          subtitle: Text(item.description),
          trailing: already
              ? const Text('已添加')
              : FilledButton.tonal(
                  key: ValueKey<String>(
                    'addRecommendedTemplate-$categoryWire-$index',
                  ),
                  onPressed: _busyKey == null ? () => _add(item) : null,
                  child: busy
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('添加'),
                ),
        ),
      );
    }

    return DraggableScrollableSheet(
      initialChildSize: 0.88,
      minChildSize: 0.5,
      maxChildSize: 0.94,
      expand: false,
      builder: (context, scrollController) {
        return ListView(
          controller: scrollController,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '推荐模板',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: '关闭',
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            Text(
              '按家庭常见事务准备好了模板，点「添加」就会进入对应清单，之后可以直接用它们发单。',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '不喜欢清单（${dislike.length}）',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            for (var i = 0; i < dislike.length; i++) buildItem(dislike[i], i),
            const SizedBox(height: 8),
            Text(
              '喜欢清单（${like.length}）',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            for (var i = 0; i < like.length; i++) buildItem(like[i], i),
          ],
        );
      },
    );
  }
}
