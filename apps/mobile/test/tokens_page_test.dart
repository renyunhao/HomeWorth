import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_api.dart';
import 'support/test_app.dart';

void main() {
  testWidgets('令牌管理：创建后明文只展示一次、复制并撤销', (tester) async {
    final router = StubRouter();
    registerBootstrapRoutes(router);
    final createdPat = {
      'id': 'pat-2',
      'name': '新工具',
      'tokenPrefix': 'jzlm_pat_newt',
      'createdAt': '2026-12-30T09:10:00Z',
      'lastUsedAt': null,
      'revokedAt': null,
      'isActive': true,
    };
    final activePat = {
      'id': 'pat-1',
      'name': '我的脚本工具',
      'tokenPrefix': 'jzlm_pat_abcd',
      'createdAt': '2026-12-29T09:00:00Z',
      'lastUsedAt': '2026-12-30T08:00:00Z',
      'revokedAt': null,
      'isActive': true,
    };
    final revokedPat = {
      ...activePat,
      'isActive': false,
      'revokedAt': '2026-12-30T09:20:00Z',
    };
    var listCalls = 0;
    router.on('GET', '/api/personal-access-tokens', (request) {
      listCalls += 1;
      if (listCalls == 1) {
        return StubResponse.ok({
          'items': [activePat],
        });
      }
      if (listCalls == 2) {
        return StubResponse.ok({
          'items': [activePat, createdPat],
        });
      }
      return StubResponse.ok({
        'items': [revokedPat, createdPat],
      });
    });
    router.on('POST', '/api/personal-access-tokens', (request) {
      return StubResponse.ok({
        'token': 'jzlm_pat_full_secret_token',
        'personalAccessToken': createdPat,
      });
    });
    router.on('DELETE', '/api/personal-access-tokens/pat-1', (request) {
      return StubResponse.ok({'ok': true});
    });

    String? copiedText;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copiedText = (call.arguments as Map)['text'] as String?;
        }
        return null;
      },
    );
    addTearDown(() {
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      );
    });

    final harness = await pumpFamilyTradeApp(
      tester,
      router: router,
      refreshToken: 'refresh-1',
    );
    await tester.tap(find.byKey(const ValueKey<String>('tokensEntry')));
    await tester.pumpAndSettle();

    expect(find.text('个人访问令牌'), findsOneWidget);
    expect(find.text('我的脚本工具'), findsOneWidget);
    expect(find.text('前缀 jzlm_pat_abcd'), findsOneWidget);
    expect(find.text('有效'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey<String>('createPatButton')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey<String>('patNameField')),
      '新工具',
    );
    await tester.tap(find.byKey(const ValueKey<String>('confirmCreatePatButton')));
    await tester.pumpAndSettle();

    final createRequest =
        harness.requestsTo('POST', '/api/personal-access-tokens').single;
    expect(createRequest.body, {'name': '新工具'});
    expect(find.text('令牌已创建'), findsOneWidget);
    expect(find.text('jzlm_pat_full_secret_token'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey<String>('copyPatTokenButton')));
    await tester.pumpAndSettle();
    expect(copiedText, 'jzlm_pat_full_secret_token');
    expect(find.text('令牌已复制到剪贴板'), findsOneWidget);

    await tester.tap(
      find.byKey(const ValueKey<String>('closeCreatedPatDialogButton')),
    );
    await tester.pumpAndSettle();
    expect(find.text('令牌已创建'), findsNothing);
    expect(find.text('新工具'), findsOneWidget);
    // 明文只在创建弹窗出现，关闭后不再展示。
    expect(find.text('jzlm_pat_full_secret_token'), findsNothing);

    await tester.tap(find.byKey(const ValueKey<String>('revokePat-pat-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, '撤销'));
    await tester.pumpAndSettle();

    expect(
      harness.requestsTo('DELETE', '/api/personal-access-tokens/pat-1').length,
      1,
    );
    expect(find.byKey(const ValueKey<String>('revokePat-pat-1')), findsNothing);
    expect(find.text('已撤销'), findsOneWidget);
    expect(find.text('令牌已撤销'), findsOneWidget);
  });
}