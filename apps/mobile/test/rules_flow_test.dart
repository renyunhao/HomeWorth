import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_api.dart';
import 'support/test_app.dart';
import 'support/test_data.dart';

void main() {
  testWidgets('被约定人从雷区详情完成学习免除，按 violation.version 调用 learn', (tester) async {
    final router = StubRouter();
    registerBootstrapRoutes(
      router,
      syncBody: syncJson(
        rules: [
          ruleSummaryJson(
            allowedActions: const [],
            violationCount: 1,
            waivableRemaining: 2,
            pendingViolationId: 'v1',
            pendingViolationSequence: 1,
            pendingViolationPrice: 5,
          ),
        ],
      ),
    );
    router.on('GET', '/api/rules/r1', (request) {
      return StubResponse.ok(ruleDetailJson(
        authorId: 'u2',
        targetId: 'u1',
        violationCount: 1,
        waivableRemaining: 2,
        allowedActions: const [],
        violations: [
          ruleViolationJson(),
        ],
      ));
    });
    router.on('POST', '/api/rule-violations/v1/learn', (request) {
      return StubResponse.ok(ruleMutationJson(
        rule: ruleDetailJson(
          authorId: 'u2',
          targetId: 'u1',
          violationCount: 1,
          waivableRemaining: 1,
          version: 2,
          allowedActions: const [],
          violations: [
            ruleViolationJson(
              status: 'WAIVED',
              isWaivable: false,
              version: 2,
              allowedActions: const [],
              resolvedAt: '2026-12-30T09:00:00Z',
            ),
          ],
        ),
        wallet: walletJson(available: 30),
      ));
    });

    final harness = await pumpFamilyTradeApp(
      tester,
      router: router,
      refreshToken: 'refresh-1',
    );

    await tester.tap(find.text('雷区'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey<String>('ruleCard-r1')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey<String>('ruleCard-r1')));
    await tester.pumpAndSettle();

    expect(find.text('雷区详情'), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('pendingViolationCard')), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('learnViolationButton')), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('payViolationButton')), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('triggerViolationButton')), findsNothing);

    await tester.tap(find.byKey(const ValueKey<String>('learnViolationButton')));
    await tester.pumpAndSettle();
    expect(find.text('雷区小课堂'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey<String>('learningOption-0-1')));
    await tester.tap(find.byKey(const ValueKey<String>('learningOption-1-1')));
    await tester.tap(find.byKey(const ValueKey<String>('learningOption-2-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('submitLearningButton')));
    await tester.pumpAndSettle();

    final post =
        harness.requestsTo('POST', '/api/rule-violations/v1/learn').single;
    expect(post.body?['expectedVersion'], 1);
    expect(post.idempotencyKey, isNotNull);
    expect(post.idempotencyKey, isNotEmpty);
    expect(find.textContaining('已学习免除'), findsWidgets);
    expect(find.byKey(const ValueKey<String>('pendingViolationCard')), findsNothing);
  });

  testWidgets('雷区详情按 allowedActions 展示议价入口，议价后本地规则状态更新', (tester) async {
    final router = StubRouter();
    registerBootstrapRoutes(
      router,
      syncBody: syncJson(
        rules: [
          ruleSummaryJson(
            authorId: 'u2',
            targetId: 'u1',
            allowedActions: const ['counter_offer'],
          ),
        ],
      ),
    );
    router.on('GET', '/api/rules/r1', (request) {
      return StubResponse.ok(ruleDetailJson(
        authorId: 'u2',
        targetId: 'u1',
        allowedActions: const ['counter_offer'],
      ));
    });
    router.on('POST', '/api/rules/r1/offers', (request) {
      return StubResponse.ok(ruleMutationJson(
        rule: ruleDetailJson(
          authorId: 'u2',
          targetId: 'u1',
          version: 2,
          allowedActions: const [],
          offers: [ruleOfferJson(proposerId: 'u1')],
        ),
      ));
    });

    final harness = await pumpFamilyTradeApp(
      tester,
      router: router,
      refreshToken: 'refresh-1',
    );
    await tester.tap(find.text('雷区'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('ruleCard-r1')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey<String>('counterRuleOfferButton')), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('triggerViolationButton')), findsNothing);
    await tester.tap(find.byKey(const ValueKey<String>('counterRuleOfferButton')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey<String>('offerAmountField')),
      '3',
    );
    await tester.enterText(
      find.byKey(const ValueKey<String>('offerReasonField')),
      '最近零花钱少',
    );
    await tester.tap(find.byKey(const ValueKey<String>('submitOfferButton')));
    await tester.pumpAndSettle();

    final post = harness.requestsTo('POST', '/api/rules/r1/offers').single;
    expect(post.body?['amount'], 3);
    expect(post.body?['reason'], '最近零花钱少');
    expect(post.body?['expectedVersion'], 1);
    expect(post.idempotencyKey, isNotEmpty);
    expect(find.byKey(const ValueKey<String>('pendingOfferCard')), findsOneWidget);
    expect(find.textContaining('议价中（第 1 轮）'), findsOneWidget);
  });

  testWidgets('推荐模板一键添加到清单，已添加项不重复显示按钮', (tester) async {
    final router = StubRouter();
    registerBootstrapRoutes(router, syncBody: syncJson());
    router.on('POST', '/api/templates', (request) {
      final body = request.body as Map<String, dynamic>;
      return StubResponse.ok({
        'template': templateJson(
          id: 't-new',
          category: body['category'] as String,
          title: body['title'] as String,
          description: body['description'] as String,
          defaultPrice: body['defaultPrice'] as int,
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
    await tester.tap(find.byKey(const ValueKey<String>('recommendedTemplatesButton')));
    await tester.pumpAndSettle();

    expect(find.text('推荐模板'), findsWidgets);
    expect(find.text('洗袜子'), findsOneWidget);
    expect(find.text('周末出去玩'), findsOneWidget);

    await tester.tap(
      find.byKey(const ValueKey<String>('addRecommendedTemplate-DISLIKE-1')),
    );
    await tester.pumpAndSettle();

    final post = harness.requestsTo('POST', '/api/templates').single;
    expect(post.body?['category'], 'DISLIKE');
    expect(post.body?['title'], '洗袜子');
    expect(post.idempotencyKey, isNotEmpty);
    expect(find.text('已添加'), findsOneWidget);
  });
}
