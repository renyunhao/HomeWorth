import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/app_failure.dart';
import '../../../core/storage/token_storage.dart';
import '../data/auth_models.dart';
import '../data/auth_repository.dart';

/// access token 只放内存，不落盘；refresh token 由 TokenStore 持久化。
final accessTokenProvider = StateProvider<String?>((ref) => null);

enum AuthStatus { bootstrapping, bootstrapFailed, unauthenticated, authenticated }

class AuthState {
  const AuthState._(this.status, {this.user, this.failure});

  const AuthState.bootstrapping() : this._(AuthStatus.bootstrapping);

  const AuthState.bootstrapFailed(AppFailure failure)
      : this._(AuthStatus.bootstrapFailed, failure: failure);

  const AuthState.unauthenticated() : this._(AuthStatus.unauthenticated);

  const AuthState.authenticated(UserDto user)
      : this._(AuthStatus.authenticated, user: user);

  final AuthStatus status;
  final UserDto? user;
  final AppFailure? failure;
}

final authControllerProvider =
    NotifierProvider<AuthController, AuthState>(AuthController.new);

class AuthController extends Notifier<AuthState> {
  @override
  AuthState build() {
    Future<void>.microtask(_bootstrap);
    return const AuthState.bootstrapping();
  }

  Future<void> _bootstrap() async {
    final store = ref.read(tokenStoreProvider);
    final refreshToken = await store.readRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) {
      state = const AuthState.unauthenticated();
      return;
    }
    try {
      final auth = await ref.read(authRepositoryProvider).refresh(refreshToken);
      ref.read(accessTokenProvider.notifier).state = auth.accessToken;
      await store.writeRefreshToken(auth.refreshToken);
      state = AuthState.authenticated(auth.user);
    } on UnauthorizedFailure {
      await store.clear();
      state = const AuthState.unauthenticated();
    } on AppFailure catch (failure) {
      // 网络失败不清 refresh token，让用户可以重试恢复登录态。
      state = AuthState.bootstrapFailed(failure);
    }
  }

  Future<void> retryBootstrap() async {
    state = const AuthState.bootstrapping();
    await _bootstrap();
  }

  Future<void> login(String phone, String code) async {
    final auth = await ref.read(authRepositoryProvider).login(
          phone: phone,
          code: code,
        );
    ref.read(accessTokenProvider.notifier).state = auth.accessToken;
    await ref.read(tokenStoreProvider).writeRefreshToken(auth.refreshToken);
    state = AuthState.authenticated(auth.user);
  }

  Future<void> logout() async {
    final store = ref.read(tokenStoreProvider);
    final refreshToken = await store.readRefreshToken();
    if (refreshToken != null && refreshToken.isNotEmpty) {
      try {
        await ref.read(authRepositoryProvider).logout(refreshToken);
      } on AppFailure {
        // 本地退出必须成功，不因服务端不可达卡住用户。
      }
    }
    await store.clear();
    ref.read(accessTokenProvider.notifier).state = null;
    state = const AuthState.unauthenticated();
  }

  Future<void> handleSessionExpired() async {
    await ref.read(tokenStoreProvider).clear();
    ref.read(accessTokenProvider.notifier).state = null;
    state = const AuthState.unauthenticated();
  }
}