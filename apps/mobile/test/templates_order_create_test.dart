import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_api.dart';
import 'support/test_app.dart';
import 'support/test_data.dart';

void main() {
  testWidgets('清单分组展示，快捷发单预填并提交创建订单', (tester) async {
    final router = StubRouter();
    registerBootstrapRoutes(
      router,
      syncBody: syncJson(
        templates: [
          templateJson(
            id: 't1',
            category: 'DISLIKE',
            title: '洗碗',
            description: '今晚的碗筷',
            defaultPrice: 5,
          ),
          templateJson(
            id: 't2',
            category: 'LIKE',
            title: '夸夸家人',
            description: '',
            defaultPrice: 3,
          ),
        ],
      ),
    );
    router.on('POST', '/api/orders', (request) {
      return StubResponse.ok(orderMutationJson(
        order: orderDetailJson(
          id: 'o-new',
          title: '洗碗',
          description: '今晚的碗筷',
          allowedActions: const ['cancel', 'accept'],
        ),
      ));
    });
    router.on('GET', '/api/orders/o-new', (request) {
      return StubResponse.ok(orderDetailJson(
        id: 'o-new',
        title: '洗碗',
        description: '今晚的碗筷',
        allowedActions: const ['cancel', 'accept'],
      ));
    });

    final harness = await pumpFamilyTradeApp(
      tester,
      router: router,
      refreshToken: 'refresh-1',
    );
    await tester.tap(find.text('清单'));
    await tester.pumpAndSettle();

    expect(find.text('不喜欢清单（1）'), findsOneWidget);
    expect(find.text('喜欢清单（1）'), findsOneWidget);
    expect(find.text('洗碗'), findsOneWidget);
    expect(find.text('夸夸家人'), findsOneWidget);
    expect(find.text('默认 5 家分'), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('editTemplate-t1')), findsOneWidget);
    expect(
      find.byKey(const ValueKey<String>('deactivateTemplate-t1')),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey<String>('useTemplate-t1')));
    await tester.pumpAndSettle();

    expect(find.text('发布事务'), findsOneWidget);
    expect(
      tester
          .widget<TextField>(find.byKey(const ValueKey<String>('orderTitleField')))
          .controller
          ?.text,
      '洗碗',
    );
    expect(
      tester
          .widget<TextField>(find.byKey(const ValueKey<String>('orderPriceField')))
          .controller
          ?.text,
      '5',
    );
    expect(find.text('发布悬赏'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey<String>('submitOrderButton')));
    await tester.pumpAndSettle();

    final createRequest = harness.requestsTo('POST', '/api/orders').single;
    expect(createRequest.body, {
      'type': 'DISLIKE_BOUNTY',
      'title': '洗碗',
      'description': '今晚的碗筷',
      'price': 5,
      'templateId': 't1',
    });
    expect(createRequest.idempotencyKey, isNotNull);
    expect(createRequest.idempotencyKey, isNotEmpty);

    expect(find.text('订单详情'), findsOneWidget);
    expect(find.text('洗碗'), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('action-accept')), findsOneWidget);
  });

  testWidgets('新增并停用清单项', (tester) async {
    final router = StubRouter();
    registerBootstrapRoutes(
      router,
      syncBody: syncJson(templates: [templateJson(id: 't1')]),
    );
    router.on('POST', '/api/templates', (request) {
      return StubResponse.ok({
        'template': templateJson(
          id: 't3',
          category: 'LIKE',
          title: '倒垃圾',
          description: '晚饭后顺手倒掉',
          defaultPrice: 2,
        ),
      });
    });
    router.on('DELETE', '/api/templates/t3', (request) {
      return StubResponse.ok({
        'template': templateJson(
          id: 't3',
          category: 'LIKE',
          title: '倒垃圾',
          description: '晚饭后顺手倒掉',
          defaultPrice: 2,
          isActive: false,
        ),
      });
    });

    final harness = await pumpFamilyTradeApp(
      tester,
      router: router,
      refreshToken: 'refresh-1',
    );
    await tester.tap(find.text('清单'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey<String>('addTemplateButton')));
    await tester.pumpAndSettle();

    await tester.tap(find.text('喜欢'));
    await tester.enterText(
      find.byKey(const ValueKey<String>('templateTitleField')),
      '倒垃圾',
    );
    await tester.enterText(
      find.byKey(const ValueKey<String>('templateDescriptionField')),
      '晚饭后顺手倒掉',
    );
    await tester.enterText(
      find.byKey(const ValueKey<String>('templatePriceField')),
      '2',
    );
    await tester.tap(find.byKey(const ValueKey<String>('saveTemplateButton')));
    await tester.pumpAndSettle();

    final createRequest = harness.requestsTo('POST', '/api/templates').single;
    expect(createRequest.body, {
      'category': 'LIKE',
      'title': '倒垃圾',
      'description': '晚饭后顺手倒掉',
      'defaultPrice': 2,
    });
    expect(createRequest.idempotencyKey, isNotNull);
    expect(find.text('倒垃圾'), findsOneWidget);
    expect(find.text('喜欢清单（1）'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey<String>('deactivateTemplate-t3')));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, '停用'));
    await tester.pumpAndSettle();

    final deleteRequest = harness.requestsTo('DELETE', '/api/templates/t3').single;
    expect(deleteRequest.idempotencyKey, isNotNull);
    expect(find.text('倒垃圾'), findsNothing);
    expect(find.text('喜欢清单（0）'), findsOneWidget);
  });
}