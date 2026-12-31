import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/auth/presentation/auth_controller.dart';
import '../storage/token_storage.dart';
import 'dio_client.dart';

class AuthInterceptor extends InterceptorsWrapper {
  AuthInterceptor(this._ref);

  final Ref _ref;
  Future<String?>? _refreshing;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final token = _ref.read(accessTokenProvider);
    if (token != null && !options.path.startsWith('/api/auth/')) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final options = err.requestOptions;
    final isAuthEndpoint = options.path.startsWith('/api/auth/');
    final alreadyRetried = options.extra['jzlm_retried'] == true;
    if (err.response?.statusCode != 401 || isAuthEndpoint || alreadyRetried) {
      handler.next(err);
      return;
    }

    final newAccessToken = await _refreshAccessToken();
    if (newAccessToken == null) {
      handler.next(err);
      return;
    }

    try {
      options.extra['jzlm_retried'] = true;
      options.headers['Authorization'] = 'Bearer $newAccessToken';
      final response = await _ref.read(rawDioProvider).fetch<dynamic>(options);
      handler.resolve(response);
    } on DioException catch (retryError) {
      handler.next(retryError);
    }
  }

  /// 同一时刻只允许一个刷新请求在途，并发的 401 共用同一个 Future 排队等待。
  Future<String?> _refreshAccessToken() {
    return _refreshing ??= _doRefresh().whenComplete(() {
      _refreshing = null;
    });
  }

  Future<String?> _doRefresh() async {
    final store = _ref.read(tokenStoreProvider);
    final refreshToken = await store.readRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) {
      await _expireSession();
      return null;
    }
    try {
      final response = await _ref.read(rawDioProvider).post<dynamic>(
            '/api/auth/refresh',
            data: {'refreshToken': refreshToken},
          );
      final data = response.data;
      if (data is! Map) {
        await _expireSession();
        return null;
      }
      final json = Map<String, dynamic>.from(data);
      final accessToken = json['accessToken'] as String?;
      final newRefreshToken = json['refreshToken'] as String?;
      if (accessToken == null || newRefreshToken == null) {
        await _expireSession();
        return null;
      }
      await store.writeRefreshToken(newRefreshToken);
      _ref.read(accessTokenProvider.notifier).state = accessToken;
      return accessToken;
    } on DioException catch (error) {
      final status = error.response?.statusCode;
      if (status == 400 || status == 401) {
        await _expireSession();
      }
      return null;
    }
  }

  Future<void> _expireSession() async {
    await _ref.read(authControllerProvider.notifier).handleSessionExpired();
  }
}