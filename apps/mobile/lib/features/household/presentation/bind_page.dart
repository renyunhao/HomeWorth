import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/app_failure.dart';
import '../../../shared/widgets/failure_presenter.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../sync/presentation/sync_controller.dart';
import '../data/household_models.dart';
import '../data/household_repository.dart';

class BindPage extends ConsumerStatefulWidget {
  const BindPage({super.key});

  @override
  ConsumerState<BindPage> createState() => _BindPageState();
}

class _BindPageState extends ConsumerState<BindPage> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _inviteCodeController = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _nameController.dispose();
    _inviteCodeController.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _error = '请填写家庭名称');
      return;
    }
    await _run(() {
      return ref.read(householdRepositoryProvider).create(name);
    });
  }

  Future<void> _join() async {
    final inviteCode = _inviteCodeController.text.trim().toUpperCase();
    if (inviteCode.isEmpty) {
      setState(() => _error = '请输入邀请码');
      return;
    }
    await _run(() {
      return ref.read(householdRepositoryProvider).join(inviteCode);
    });
  }

  Future<void> _run(Future<HouseholdResponse> Function() action) async {
    if (_busy) {
      return;
    }
    setState(() {
      _error = null;
      _busy = true;
    });
    try {
      final response = await action();
      final notifier = ref.read(syncControllerProvider.notifier);
      notifier.applyHousehold(response);
      try {
        await notifier.refresh();
      } on AppFailure {
        // 已通过创建/加入响应拿到家庭与钱包，刷新失败不影响进入首页。
      }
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
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('加入家庭'),
        actions: [
          TextButton(
            onPressed: _busy
                ? null
                : () => ref.read(authControllerProvider.notifier).logout(),
            child: const Text('退出登录'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Text(
            '家分只在同一个家庭内流转。你可以创建新家庭，或用家人给的邀请码加入。',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    '创建新家庭',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    key: const ValueKey<String>('createHouseholdNameField'),
                    controller: _nameController,
                    maxLength: 60,
                    decoration: const InputDecoration(
                      labelText: '家庭名称',
                      hintText: '例如：幸福一家人',
                    ),
                  ),
                  FilledButton(
                    key: const ValueKey<String>('createHouseholdButton'),
                    onPressed: _busy ? null : _create,
                    child: const Text('创建家庭'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    '加入已有家庭',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    key: const ValueKey<String>('joinInviteCodeField'),
                    controller: _inviteCodeController,
                    textCapitalization: TextCapitalization.characters,
                    decoration: const InputDecoration(labelText: '邀请码'),
                  ),
                  const SizedBox(height: 4),
                  FilledButton.tonal(
                    key: const ValueKey<String>('joinHouseholdButton'),
                    onPressed: _busy ? null : _join,
                    child: const Text('加入家庭'),
                  ),
                ],
              ),
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(
              _error!,
              style: TextStyle(color: theme.colorScheme.error),
            ),
          ],
        ],
      ),
    );
  }
}