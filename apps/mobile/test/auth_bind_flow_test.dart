import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_api.dart';
import 'support/test_app.dart';
import 'support/test_data.dart';

void main() {
  testWidgets('手机号验证码登录、创建家庭并进入首页', (tester) async {
    final router = StubRouter();
    router.on('POST', '/api/auth/sms/send', (request) {
      return StubResponse.ok({
        'expiresInSeconds': 300,
        'resendAfterSeconds': 60,
      });
    });
    router.on('POST', '/api/auth/login', (request) {
      return StubResponse.ok(authJson(
        accessToken: 'access-new',
        refreshToken: 'refresh-new',
        user: userJson(id: 'u9', nickname: '新用户', phoneMasked: '138****8000'),
      ));
    });
    var householdCreated = false;
    var syncCalls = 0;
    router.on('GET', '/api/sync', (request) {
      syncCalls += 1;
      if (!householdCreated) {
        return StubResponse.ok(syncJson(withHousehold: false));
      }
      return StubResponse.ok(syncJson(
        user: userJson(id: 'u9', nickname: '新用户', phoneMasked: '138****8000'),
        household: householdJson(
          name: '新家庭',
          members: [
            memberJson(userId: 'u9', nickname: '新用户', role: 'owner', balance: 100),
          ],
        ),
        wallet: walletJson(available: 100, escrowed: 0),
      ));
    });
    router.on('POST', '/api/households', (request) {
      householdCreated = true;
      return StubResponse.ok({
        'household': householdJson(
          name: '新家庭',
          members: [
            memberJson(userId: 'u9', nickname: '新用户', role: 'owner', balance: 100),
          ],
        ),
        'wallet': walletJson(available: 100, escrowed: 0),
      });
    });

    final harness = await pumpFamilyTradeApp(tester, router: router);
    expect(find.byKey(const ValueKey<String>('phoneField')), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('loginButton')), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey<String>('phoneField')),
      '13800138000',
    );
    await tester.tap(find.byKey(const ValueKey<String>('sendCodeButton')));
    await tester.pumpAndSettle();

    expect(
      harness.requestsTo('POST', '/api/auth/sms/send').single.body?['phone'],
      '13800138000',
    );
    expect(find.text('60s 后重发'), findsOneWidget);
    expect(find.text('验证码已发送，请注意查收'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey<String>('codeField')),
      '123456',
    );
    await tester.tap(find.byKey(const ValueKey<String>('loginButton')));
    await tester.pumpAndSettle();

    final loginRequest = harness.requestsTo('POST', '/api/auth/login').single;
    expect(loginRequest.body, {'phone': '13800138000', 'code': '123456'});
    expect(harness.tokenStore.refreshToken, 'refresh-new');

    expect(find.text('创建新家庭'), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('createHouseholdNameField')), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey<String>('createHouseholdNameField')),
      '新家庭',
    );
    await tester.tap(find.byKey(const ValueKey<String>('createHouseholdButton')));
    await tester.pumpAndSettle();

    final createRequest = harness.requestsTo('POST', '/api/households').single;
    expect(createRequest.body, {'name': '新家庭'});
    expect(createRequest.idempotencyKey, isNotNull);
    expect(createRequest.idempotencyKey, isNotEmpty);
    expect(find.text('新家庭'), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const ValueKey<String>('balanceAvailable'))).data,
      '100',
    );
    expect(syncCalls, 2);
  });

  testWidgets('已有 refresh token 但刷新失败时清空并显示登录页', (tester) async {
    final router = StubRouter();
    router.on('POST', '/api/auth/refresh', (request) {
      return StubResponse.error(401, 'UNAUTHORIZED', '刷新令牌已失效');
    });

    final harness = await pumpFamilyTradeApp(
      tester,
      router: router,
      refreshToken: 'expired-refresh',
    );
    expect(find.byKey(const ValueKey<String>('phoneField')), findsOneWidget);
    expect(harness.tokenStore.refreshToken, isNull);
  });
}