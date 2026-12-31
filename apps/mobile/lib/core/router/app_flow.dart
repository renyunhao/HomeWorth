import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/auth/presentation/auth_controller.dart';
import '../../features/sync/presentation/sync_controller.dart';

enum AppFlow {
  bootstrapping,
  authFailed,
  unauthenticated,
  noHousehold,
  syncFailed,
  ready,
}

final appFlowProvider = Provider<AppFlow>((ref) {
  final auth = ref.watch(authControllerProvider);
  switch (auth.status) {
    case AuthStatus.bootstrapping:
      return AppFlow.bootstrapping;
    case AuthStatus.bootstrapFailed:
      return AppFlow.authFailed;
    case AuthStatus.unauthenticated:
      return AppFlow.unauthenticated;
    case AuthStatus.authenticated:
      break;
  }
  final sync = ref.watch(syncControllerProvider);
  final snapshot = sync.valueOrNull;
  if (sync.hasError && snapshot == null) {
    return AppFlow.syncFailed;
  }
  if (snapshot == null) {
    return AppFlow.bootstrapping;
  }
  if (snapshot.household == null) {
    return AppFlow.noHousehold;
  }
  return AppFlow.ready;
});