import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/app_failure.dart';
import '../../../core/router/app_flow.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/failure_presenter.dart';
import '../../sync/presentation/sync_controller.dart';
import 'auth_controller.dart';

class SplashPage extends ConsumerWidget {
  const SplashPage({super.key});

  Future<void> _retrySync(BuildContext context, WidgetRef ref) async {
    try {
      await ref.read(syncControllerProvider.notifier).refresh();
    } on AppFailure catch (failure) {
      if (context.mounted) {
        await showFailure(context, failure);
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final flow = ref.watch(appFlowProvider);
    final auth = ref.watch(authControllerProvider);
    final sync = ref.watch(syncControllerProvider);

    if (flow == AppFlow.authFailed) {
      return Scaffold(
        body: ErrorView(
          message: auth.failure?.message ?? '恢复登录状态失败',
          onRetry: () =>
              ref.read(authControllerProvider.notifier).retryBootstrap(),
        ),
      );
    }
    if (flow == AppFlow.syncFailed) {
      final error = sync.error;
      return Scaffold(
        body: ErrorView(
          message: error is AppFailure ? error.message : '同步数据失败',
          onRetry: () => _retrySync(context, ref),
        ),
      );
    }
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('正在恢复数据…'),
          ],
        ),
      ),
    );
  }
}