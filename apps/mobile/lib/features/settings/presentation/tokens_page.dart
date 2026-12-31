import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/app_failure.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/confirm_dialog.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/failure_presenter.dart';
import '../../../shared/widgets/status_badge.dart';
import '../data/pat_models.dart';
import '../data/pat_repository.dart';

class TokensPage extends ConsumerStatefulWidget {
  const TokensPage({super.key});

  @override
  ConsumerState<TokensPage> createState() => _TokensPageState();
}

class _TokensPageState extends ConsumerState<TokensPage> {
  bool _busy = false;

  Future<void> _create() async {
    final name = await showDialog<String>(
      context: context,
      builder: (_) => const _PatNameDialog(),
    );
    if (name == null || !mounted) {
      return;
    }
    await _run(() async {
      final response = await ref.read(patRepositoryProvider).create(name);
      ref.invalidate(patListProvider);
      if (!mounted) {
        return;
      }
      await _showCreatedToken(response);
    });
  }

  Future<void> _showCreatedToken(PatCreateResponse response) {
    final token = response.token;
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: const Text('令牌已创建'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('明文只显示这一次，请立即复制并妥善保存。'),
            const SizedBox(height: 12),
            SelectableText(
              token,
              key: const ValueKey<String>('createdPatToken'),
              style: const TextStyle(fontFamily: 'monospace'),
            ),
            const SizedBox(height: 12),
            Text('名称：${response.personalAccessToken.name}'),
            Text('前缀：${response.personalAccessToken.tokenPrefix}'),
          ],
        ),
        actions: [
          TextButton(
            key: const ValueKey<String>('copyPatTokenButton'),
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: token));
              if (dialogContext.mounted) {
                ScaffoldMessenger.maybeOf(dialogContext)?.showSnackBar(
                  const SnackBar(content: Text('令牌已复制到剪贴板')),
                );
              }
            },
            child: const Text('复制'),
          ),
          FilledButton(
            key: const ValueKey<String>('closeCreatedPatDialogButton'),
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('我已保存'),
          ),
        ],
      ),
    );
  }

  Future<void> _revoke(PatDto pat) async {
    final confirmed = await showConfirmDialog(
      context,
      title: '撤销令牌',
      message: '撤销后使用「${pat.name}」的脚本或工具将立即失去访问权限，且无法恢复。',
      confirmLabel: '撤销',
      destructive: true,
    );
    if (!confirmed || !mounted) {
      return;
    }
    await _run(() async {
      await ref.read(patRepositoryProvider).revoke(pat.id);
      ref.invalidate(patListProvider);
      if (mounted) {
        final messenger = ScaffoldMessenger.of(context);
        messenger.hideCurrentSnackBar();
        messenger.showSnackBar(const SnackBar(content: Text('令牌已撤销')));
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

  Future<void> _refreshList() async {
    ref.invalidate(patListProvider);
    try {
      await ref.read(patListProvider.future);
    } on AppFailure catch (failure) {
      if (!mounted) {
        return;
      }
      await showFailure(context, failure);
    }
  }

  @override
  Widget build(BuildContext context) {
    final asyncList = ref.watch(patListProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('个人访问令牌')),
      body: RefreshIndicator(
        onRefresh: _refreshList,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
          children: [
            Text(
              '个人访问令牌用于脚本或命令行工具访问你的账号，明文只在创建时展示一次。',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.outline,
              ),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              key: const ValueKey<String>('createPatButton'),
              onPressed: _busy ? null : _create,
              icon: const Icon(Icons.vpn_key_outlined),
              label: const Text('创建令牌'),
            ),
            const SizedBox(height: 16),
            asyncList.when(
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: 32),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (error, _) => ErrorView(
                message: error is AppFailure ? error.message : '令牌列表加载失败',
                onRetry: () => ref.invalidate(patListProvider),
              ),
              data: (response) {
                if (response.items.isEmpty) {
                  return const EmptyState(
                    message: '还没有个人访问令牌',
                    icon: Icons.key_off_outlined,
                  );
                }
                return Column(
                  children: [
                    for (final pat in response.items) _buildPatCard(pat),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPatCard(PatDto pat) {
    final theme = Theme.of(context);
    return Card(
      key: ValueKey<String>('patCard-${pat.id}'),
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    pat.name,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                TagBadge(
                  label: pat.isActive ? '有效' : '已撤销',
                  background: pat.isActive
                      ? const Color(0xFFD9F2E1)
                      : const Color(0xFFEAEAEA),
                  foreground: pat.isActive
                      ? const Color(0xFF1F7A45)
                      : const Color(0xFF6B6B6B),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              '前缀 ${pat.tokenPrefix}',
              style: theme.textTheme.bodyMedium?.copyWith(
                fontFamily: 'monospace',
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '创建于 ${formatDateTime(pat.createdAt)} · '
              '最近使用 ${pat.lastUsedAt == null ? '从未使用' : formatDateTime(pat.lastUsedAt)}',
              style: theme.textTheme.bodySmall,
            ),
            if (!pat.isActive && pat.revokedAt != null)
              Text(
                '撤销于 ${formatDateTime(pat.revokedAt)}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.outline,
                ),
              ),
            if (pat.isActive)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  key: ValueKey<String>('revokePat-${pat.id}'),
                  onPressed: _busy ? null : () => _revoke(pat),
                  child: const Text('撤销'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _PatNameDialog extends StatefulWidget {
  const _PatNameDialog();

  @override
  State<_PatNameDialog> createState() => _PatNameDialogState();
}

class _PatNameDialogState extends State<_PatNameDialog> {
  final TextEditingController _nameController = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _error = '请填写令牌名称');
      return;
    }
    Navigator.of(context).pop(name);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('创建个人访问令牌'),
      content: TextField(
        key: const ValueKey<String>('patNameField'),
        controller: _nameController,
        maxLength: 60,
        decoration: InputDecoration(
          labelText: '令牌名称',
          hintText: '例如：我的脚本工具',
          errorText: _error,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('取消'),
        ),
        FilledButton(
          key: const ValueKey<String>('confirmCreatePatButton'),
          onPressed: _submit,
          child: const Text('创建'),
        ),
      ],
    );
  }
}