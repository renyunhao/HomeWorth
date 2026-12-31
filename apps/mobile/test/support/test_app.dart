import 'dart:ui';

import 'package:dio/dio.dart';
import 'package:family_trade/app.dart';
import 'package:family_trade/core/network/auth_interceptor.dart';
import 'package:family_trade/core/network/dio_client.dart';
import 'package:family_trade/core/storage/snapshot_cache.dart';
import 'package:family_trade/core/storage/token_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_api.dart';
import 'test_data.dart';

class TestHarness {
  TestHarness({required this.api, required this.tokenStore, required this.cache});

  final FakeApi api;
  final InMemoryTokenStore tokenStore;
  final InMemorySnapshotCache cache;

  List<RecordedRequest> requestsTo(String method, String path) {
    return api.requests
        .where((request) =>
            request.method.toUpperCase() == method.toUpperCase() &&
            request.path == path)
        .toList();
  }
}

Future<TestHarness> pumpFamilyTradeApp(
  WidgetTester tester, {
  required StubRouter router,
  String? refreshToken,
}) async {
  final api = FakeApi(router);
  final tokenStore = InMemoryTokenStore(refreshToken: refreshToken);
  final cache = InMemorySnapshotCache();

  // 默认 800x600 视口装不下首页全部分区，测试用高视口避免列表懒加载导致找不到控件。
  tester.view.physicalSize = const Size(900, 2600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        dioProvider.overrideWith((ref) {
          final dio = Dio(BaseOptions(baseUrl: 'http://stub.local'));
          dio.httpClientAdapter = api;
          dio.interceptors.add(AuthInterceptor(ref));
          return dio;
        }),
        rawDioProvider.overrideWith((ref) {
          final dio = Dio(BaseOptions(baseUrl: 'http://stub.local'));
          dio.httpClientAdapter = api;
          return dio;
        }),
        tokenStoreProvider.overrideWithValue(tokenStore),
        snapshotCacheProvider.overrideWithValue(cache),
      ],
      child: const FamilyTradeApp(),
    ),
  );
  await tester.pumpAndSettle();
  return TestHarness(api: api, tokenStore: tokenStore, cache: cache);
}

/// 启动时通过 refresh token 恢复登录态并拉取 /api/sync 的通用桩配置。
void registerBootstrapRoutes(
  StubRouter router, {
  Map<String, dynamic>? syncBody,
  Map<String, dynamic>? authBody,
}) {
  router.on('POST', '/api/auth/refresh', (request) {
    return StubResponse.ok(authBody ?? authJson());
  });
  router.on('GET', '/api/sync', (request) {
    return StubResponse.ok(syncBody ?? syncJson());
  });
}