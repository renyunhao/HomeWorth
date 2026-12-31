import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_api.dart';
import 'support/test_app.dart';
import 'support/test_data.dart';

void main() {
  testWidgets('启动时用 refresh token 恢复登录并展示首页数据', (tester) async {
    final router = StubRouter();
    registerBootstrapRoutes(
      router,
      syncBody: syncJson(
        templates: [templateJson()],
        orders: [orderSummaryJson()],
        notifications: notificationsJson(
          items: [notificationJson()],
          unreadCount: 1,
        ),
      ),
    );

    final harness = await pumpFamilyTradeApp(
      tester,
      router: router,
      refreshToken: 'refresh-1',
    );

    expect(find.text('幸福一家人'), findsOneWidget);
    expect(find.text('进行中（1）'), findsOneWidget);
    expect(find.text('洗碗小事'), findsOneWidget);
    expect(find.text('待确认（0）'), findsOneWidget);
    expect(find.textContaining('ABCD2345'), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('balanceAvailable')), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const ValueKey<String>('balanceAvailable'))).data,
      '30',
    );

    final syncRequest = harness.requestsTo('GET', '/api/sync').single;
    expect(syncRequest.authorization, 'Bearer access-1');
    expect(harness.tokenStore.refreshToken, 'refresh-1');
    expect(harness.cache.saveCount, 1);
  });

  testWidgets('订单详情操作按钮严格按 allowedActions 渲染', (tester) async {
    final router = StubRouter();
    registerBootstrapRoutes(
      router,
      syncBody: syncJson(orders: [orderSummaryJson()]),
    );
    router.on('GET', '/api/orders/o1', (request) {
      return StubResponse.ok(orderDetailJson(
        allowedActions: const ['accept', 'counter_offer'],
      ));
    });

    await pumpFamilyTradeApp(tester, router: router, refreshToken: 'refresh-1');
    await tester.tap(find.byKey(const ValueKey<String>('orderCard-o1')));
    await tester.pumpAndSettle();

    expect(find.text('订单详情'), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('action-accept')), findsOneWidget);
    expect(find.text('接取悬赏'), findsOneWidget);
    expect(
      find.byKey(const ValueKey<String>('action-counter_offer')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey<String>('action-confirm')), findsNothing);
    expect(find.byKey(const ValueKey<String>('action-cancel')), findsNothing);
    expect(find.byKey(const ValueKey<String>('action-reject')), findsNothing);
    expect(find.byKey(const ValueKey<String>('action-complete')), findsNothing);
    expect(find.byKey(const ValueKey<String>('action-accept_offer')), findsNothing);
    expect(find.byKey(const ValueKey<String>('action-decline_offer')), findsNothing);
    expect(find.text('创建订单'), findsOneWidget);
  });

  testWidgets('接受还价使用 expectedVersion 与幂等键，并用返回快照覆盖本地余额', (tester) async {
    final router = StubRouter();
    final syncBody = syncJson(
      orders: [
        orderSummaryJson(
          status: 'OPEN',
          allowedActions: const ['cancel', 'accept_offer', 'decline_offer'],
        ),
      ],
    );
    registerBootstrapRoutes(router, syncBody: syncBody);
    router.on('GET', '/api/orders/o1', (request) {
      return StubResponse.ok(orderDetailJson(
        version: 3,
        allowedActions: const ['cancel', 'accept_offer', 'decline_offer'],
        offers: [offerJson(id: 'offer-1', amount: 4)],
      ));
    });
    router.on('POST', '/api/offers/offer-1/accept', (request) {
      return StubResponse.ok(orderMutationJson(
        order: orderDetailJson(
          status: 'SETTLED',
          version: 4,
          acceptedPrice: 4,
          allowedActions: const [],
          offers: [
            offerJson(
              id: 'offer-1',
              amount: 4,
              status: 'ACCEPTED',
              resolvedAt: '2026-12-30T09:05:00Z',
            ),
          ],
          events: [
            orderEventJson(id: 'e1'),
            orderEventJson(id: 'e2', actorId: 'u2', eventType: 'OFFER_SUBMITTED'),
            orderEventJson(id: 'e3', actorId: 'u1', eventType: 'OFFER_ACCEPTED'),
            orderEventJson(id: 'e4', actorId: 'u1', eventType: 'CONFIRMED'),
          ],
        ),
        wallet: walletJson(available: 34, escrowed: 0),
        household: householdJson(
          members: [
            memberJson(userId: 'u1', nickname: '小林', role: 'owner', balance: 34),
            memberJson(userId: 'u2', nickname: '小周', balance: 16),
          ],
        ),
      ));
    });

    final harness = await pumpFamilyTradeApp(
      tester,
      router: router,
      refreshToken: 'refresh-1',
    );
    await tester.tap(find.byKey(const ValueKey<String>('orderCard-o1')));
    await tester.pumpAndSettle();

    expect(find.text('还价记录'), findsOneWidget);
    expect(find.text('接受还价（4 家分）'), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('action-cancel')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey<String>('action-accept_offer')));
    await tester.pumpAndSettle();

    final post = harness.requestsTo('POST', '/api/offers/offer-1/accept').single;
    expect(post.body?['expectedVersion'], 3);
    expect(post.idempotencyKey, isNotNull);
    expect(post.idempotencyKey, isNotEmpty);

    expect(find.text('已结算'), findsOneWidget);
    expect(find.text('锁定成交价'), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('action-accept_offer')), findsNothing);
    expect(find.text('接受还价'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(
      tester.widget<Text>(find.byKey(const ValueKey<String>('balanceAvailable'))).data,
      '34',
    );
    expect(find.text('进行中（0）'), findsOneWidget);
  });

  testWidgets('余额不足时弹窗显示当前可用余额与所需金额，订单保持原状态', (tester) async {
    final router = StubRouter();
    final syncBody = syncJson(
      wallet: walletJson(available: 3),
      household: householdJson(
        members: [
          memberJson(userId: 'u1', nickname: '小林', role: 'owner', balance: 3),
          memberJson(userId: 'u2', nickname: '小周', balance: 20),
        ],
      ),
      orders: [
        orderSummaryJson(
          creatorId: 'u2',
          title: '喜欢悬赏',
          status: 'OPEN',
        ),
      ],
    );
    registerBootstrapRoutes(router, syncBody: syncBody);
    router.on('GET', '/api/orders/o1', (request) {
      return StubResponse.ok(orderDetailJson(
        creatorId: 'u2',
        title: '喜欢悬赏',
        allowedActions: const ['accept'],
      ));
    });
    router.on('POST', '/api/orders/o1/accept', (request) {
      return StubResponse.error(
        422,
        'INSUFFICIENT_BALANCE',
        '可用余额不足',
        details: {'availableBalance': 3, 'requiredPrice': 10},
      );
    });

    final harness = await pumpFamilyTradeApp(
      tester,
      router: router,
      refreshToken: 'refresh-1',
    );
    await tester.tap(find.byKey(const ValueKey<String>('orderCard-o1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('action-accept')));
    await tester.pumpAndSettle();

    expect(find.text('家分不足'), findsOneWidget);
    expect(find.text('当前可用余额：3 家分'), findsOneWidget);
    expect(find.text('本次需要：10 家分'), findsOneWidget);
    expect(
      find.text('本次操作未扣款。可以发起还价，或先完成其他事务赚取家分。'),
      findsOneWidget,
    );
    expect(harness.requestsTo('GET', '/api/sync').length, 2);

    await tester.tap(find.text('知道了'));
    await tester.pumpAndSettle();
    expect(find.text('家分不足'), findsNothing);
    expect(find.text('待处理'), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('action-accept')), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(
      tester.widget<Text>(find.byKey(const ValueKey<String>('balanceAvailable'))).data,
      '3',
    );
  });

  testWidgets('状态冲突时重新拉取订单详情和钱包快照并提示', (tester) async {
    final router = StubRouter();
    registerBootstrapRoutes(
      router,
      syncBody: syncJson(
        orders: [orderSummaryJson(status: 'ACCEPTED', version: 5)],
      ),
    );
    var detailCalls = 0;
    router.on('GET', '/api/orders/o1', (request) {
      detailCalls += 1;
      if (detailCalls == 1) {
        return StubResponse.ok(orderDetailJson(
          status: 'ACCEPTED',
          version: 5,
          allowedActions: const ['complete'],
        ));
      }
      return StubResponse.ok(orderDetailJson(
        status: 'SETTLED',
        version: 6,
        acceptedPrice: 5,
        allowedActions: const [],
      ));
    });
    router.on('POST', '/api/orders/o1/complete', (request) {
      return StubResponse.error(
        409,
        'VERSION_CONFLICT',
        '订单状态已变化，请刷新后重试',
      );
    });

    final harness = await pumpFamilyTradeApp(
      tester,
      router: router,
      refreshToken: 'refresh-1',
    );
    await tester.tap(find.byKey(const ValueKey<String>('orderCard-o1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('action-complete')));
    await tester.pumpAndSettle();

    expect(find.text('订单状态已变化，请刷新后重试'), findsOneWidget);
    expect(find.text('已结算'), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('action-complete')), findsNothing);
    expect(detailCalls, 2);
    expect(harness.requestsTo('GET', '/api/sync').length, 2);
  });

  testWidgets('401 时用 refresh token 刷新一次并重放原请求', (tester) async {
    final router = StubRouter();
    var refreshCalls = 0;
    router.on('POST', '/api/auth/refresh', (request) {
      refreshCalls += 1;
      if (refreshCalls == 1) {
        return StubResponse.ok(authJson(
          accessToken: 'access-1',
          refreshToken: 'refresh-1',
        ));
      }
      return StubResponse.ok(authJson(
        accessToken: 'access-2',
        refreshToken: 'refresh-2',
      ));
    });
    router.on('GET', '/api/sync', (request) {
      return StubResponse.ok(syncJson(orders: [orderSummaryJson()]));
    });
    var detailCalls = 0;
    router.on('GET', '/api/orders/o1', (request) {
      detailCalls += 1;
      if (detailCalls == 1) {
        return StubResponse.error(401, 'UNAUTHORIZED', '登录状态已失效');
      }
      return StubResponse.ok(orderDetailJson());
    });

    final harness = await pumpFamilyTradeApp(
      tester,
      router: router,
      refreshToken: 'refresh-1',
    );
    await tester.tap(find.byKey(const ValueKey<String>('orderCard-o1')));
    await tester.pumpAndSettle();

    expect(find.text('订单详情'), findsOneWidget);
    final orderRequests = harness.requestsTo('GET', '/api/orders/o1');
    expect(orderRequests.length, 2);
    expect(orderRequests.first.authorization, 'Bearer access-1');
    expect(orderRequests.last.authorization, 'Bearer access-2');
    expect(harness.tokenStore.refreshToken, 'refresh-2');
    expect(refreshCalls, 2);
  });

  testWidgets('refresh 失败时清空登录态并回到登录页', (tester) async {
    final router = StubRouter();
    var refreshCalls = 0;
    router.on('POST', '/api/auth/refresh', (request) {
      refreshCalls += 1;
      if (refreshCalls == 1) {
        return StubResponse.ok(authJson());
      }
      return StubResponse.error(401, 'UNAUTHORIZED', '刷新令牌已失效');
    });
    router.on('GET', '/api/sync', (request) {
      return StubResponse.ok(syncJson(orders: [orderSummaryJson()]));
    });
    router.on('GET', '/api/orders/o1', (request) {
      return StubResponse.error(401, 'UNAUTHORIZED', '登录状态已失效');
    });

    final harness = await pumpFamilyTradeApp(
      tester,
      router: router,
      refreshToken: 'refresh-1',
    );
    await tester.tap(find.byKey(const ValueKey<String>('orderCard-o1')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey<String>('phoneField')), findsOneWidget);
    expect(find.text('家值'), findsOneWidget);
    expect(find.text('攒家分，把家值拉满'), findsOneWidget);
    expect(harness.tokenStore.refreshToken, isNull);
  });
}