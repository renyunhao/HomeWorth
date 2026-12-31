import 'package:family_trade/app.dart';
import 'package:family_trade/core/storage/token_storage.dart';
import 'package:family_trade/features/auth/presentation/auth_controller.dart';
import 'package:family_trade/main.dart' as entry;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

/// 端到端测试依赖真实后端（开发环境固定验证码 123456）和 adb reverse 端口转发。
/// 每个账号首次使用 UI 手机号+验证码登录一次；后续切换账号通过恢复已保存的
/// refresh token 完成，避免触发后端同手机号 60 秒短信重发限制。
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    '三账号全流程：建家、清单、悬赏、喜欢、讨要还价、钱包与通知',
    (tester) async {
      final secureStore = SecureTokenStore();
      await secureStore.clear();

      entry.main();
      await tester.pump();
      await waitFor(tester, find.byKey(const ValueKey('phoneField')));
      await settle(tester);

      final container = ProviderScope.containerOf(
        tester.element(find.byType(FamilyTradeApp)),
      );

      // 每次运行生成唯一手机号，避免和历史数据冲突。
      final suffix =
          100000000 + (DateTime.now().millisecondsSinceEpoch % 700000000);
      String phoneFor(int offset) => '13${suffix + offset}';
      final phoneA = phoneFor(0);
      final phoneB = phoneFor(1);
      final phoneC = phoneFor(2);
      final nicknameB = '用户${phoneB.substring(phoneB.length - 4)}';
      final tokens = <String, String>{};

      // A：UI 登录并创建家庭。
      await loginWithUi(tester, container, phoneA, tokens);
      await inputText(tester, 'createHouseholdNameField', '测试家庭');
      await tapKey(tester, 'createHouseholdButton');
      await waitFor(tester, find.byKey(const ValueKey('tokensEntry')));
      await settle(tester);
      await waitFor(tester, find.text('测试家庭'));
      final inviteCode = await readInviteCode(tester);
      expect(inviteCode.isNotEmpty, isTrue);
      expect(await readBalance(tester), '0');

      // B：UI 登录并凭邀请码加入家庭。
      await goToLogin(tester, container);
      await loginWithUi(tester, container, phoneB, tokens);
      await inputText(tester, 'joinInviteCodeField', inviteCode);
      await tapKey(tester, 'joinHouseholdButton');
      await waitFor(tester, find.byKey(const ValueKey('tokensEntry')));
      await settle(tester);
      await waitFor(tester, find.text('测试家庭'));

      // B 新增不喜欢清单项，并用模板快捷发单（跑腿洗碗，5 家分）。
      await tester.tap(find.text('清单'));
      await tester.pump();
      await waitFor(tester, find.text('事务清单'));
      await tapKey(tester, 'addTemplateButton');
      await waitFor(tester, find.byKey(const ValueKey('templateTitleField')));
      await inputText(tester, 'templateTitleField', '洗碗');
      await inputText(tester, 'templateDescriptionField', '晚饭后的碗');
      await inputText(tester, 'templatePriceField', '5');
      await tapKey(tester, 'saveTemplateButton');
      final templateCard = byKeyPrefix('templateCard-');
      await waitFor(tester, templateCard);
      expect(
        find.descendant(of: templateCard, matching: find.text('洗碗')),
        findsOneWidget,
      );
      expect(find.text('默认 5 家分'), findsOneWidget);
      await clearSnackBars(tester);
      await tester.tap(
        find.descendant(of: templateCard, matching: find.text('用它发单')),
      );
      await tester.pump();
      await waitFor(tester, find.text('发布事务'));
      await settle(tester);
      expect(
        tester
            .widget<TextField>(
              find.byKey(const ValueKey('orderTitleField')),
            )
            .controller
            ?.text,
        '洗碗',
      );
      expect(
        tester
            .widget<TextField>(
              find.byKey(const ValueKey('orderPriceField')),
            )
            .controller
            ?.text,
        '5',
      );
      await tapKey(tester, 'submitOrderButton');
      await waitFor(tester, find.text('订单详情'));
      await settle(tester);
      await waitFor(tester, find.text('洗碗'));
      await waitFor(tester, find.text('5 家分'));
      expect(find.byKey(const ValueKey('action-cancel')), findsOneWidget);
      expect(find.byKey(const ValueKey('action-accept')), findsNothing);

      // C：UI 登录并加入家庭，接取并完成洗碗悬赏。
      await goToLogin(tester, container);
      await loginWithUi(tester, container, phoneC, tokens);
      await inputText(tester, 'joinInviteCodeField', inviteCode);
      await tapKey(tester, 'joinHouseholdButton');
      await waitFor(tester, find.byKey(const ValueKey('tokensEntry')));
      await settle(tester);
      await openOrderCard(tester, '洗碗');
      await tapKey(tester, 'action-accept');
      await waitFor(tester, find.byKey(const ValueKey('action-complete')));
      await waitFor(tester, find.text('已接取'));
      await tapKey(tester, 'action-complete');
      await waitFor(tester, find.text('当前状态暂无可执行操作'));
      expect(find.text('待确认'), findsOneWidget);
      expect(find.byKey(const ValueKey('action-confirm')), findsNothing);

      // B（恢复会话）：确认洗碗悬赏，铸币给 C。
      await switchToAccount(tester, container, tokens, phoneB);
      await openOrderCard(tester, '洗碗');
      await waitFor(
        tester,
        find.byKey(const ValueKey('action-confirm')),
      );
      await tapKey(tester, 'action-confirm');
      await waitFor(tester, find.text('已结算'));
      expect(find.byKey(const ValueKey('action-confirm')), findsNothing);
      await backAndWaitForHome(tester);
      expect(await readBalance(tester), '0');

      // C（恢复会话）：确认到账 5 家分和账本；发布喜欢悬赏（3 家分托管）。
      await switchToAccount(tester, container, tokens, phoneC);
      expect(await readBalance(tester), '5');
      await openWallet(tester);
      await waitFor(tester, find.text('洗碗'));
      expect(find.text('+5'), findsOneWidget);
      await backToHomeTab(tester);
      await tapKey(tester, 'createOrderFab');
      await waitFor(tester, find.text('发布事务'));
      await settle(tester);
      await tapKey(tester, 'type-LIKE_BOUNTY');
      await inputText(tester, 'orderTitleField', '夸夸家人');
      await inputText(tester, 'orderDescriptionField', '辛苦啦');
      await inputText(tester, 'orderPriceField', '3');
      await tapKey(tester, 'submitOrderButton');
      await waitFor(tester, find.text('订单详情'));
      await settle(tester);
      await waitFor(tester, find.text('夸夸家人'));
      await waitFor(tester, find.text('3 家分'));
      expect(find.byKey(const ValueKey('action-cancel')), findsOneWidget);
      await backAndWaitForHome(tester);
      expect(await readBalance(tester), '2');
      await openWallet(tester);
      await waitFor(tester, find.text('夸夸家人'));
      expect(find.text('-3'), findsOneWidget);
      await backToHomeTab(tester);

      // B（恢复会话）：接取并完成喜欢悬赏。
      await switchToAccount(tester, container, tokens, phoneB);
      await openOrderCard(tester, '夸夸家人');
      await tapKey(tester, 'action-accept');
      await waitFor(tester, find.byKey(const ValueKey('action-complete')));
      await tapKey(tester, 'action-complete');
      await waitFor(tester, find.text('当前状态暂无可执行操作'));

      // C（恢复会话）：确认喜欢悬赏，托管释放给 B。
      await switchToAccount(tester, container, tokens, phoneC);
      await openOrderCard(tester, '夸夸家人');
      await tapKey(tester, 'action-confirm');
      await waitFor(tester, find.text('已结算'));
      await waitFor(tester, find.text('锁定成交价'));
      await backAndWaitForHome(tester);
      expect(await readBalance(tester), '2');

      // A（恢复会话）：向 B 发起讨要（4 家分）。
      await switchToAccount(tester, container, tokens, phoneA);
      expect(await readBalance(tester), '0');
      await tapKey(tester, 'createOrderFab');
      await waitFor(tester, find.text('发布事务'));
      await settle(tester);
      await tapKey(tester, 'type-CLAIM');
      await waitFor(
        tester,
        find.byKey(const ValueKey('counterpartyDropdown-CLAIM')),
      );
      await selectDropdown(
        tester,
        'counterpartyDropdown-CLAIM',
        nicknameB,
      );
      await inputText(tester, 'orderTitleField', '跑腿讨要');
      await inputText(tester, 'orderDescriptionField', '帮忙取快递');
      await inputText(tester, 'orderPriceField', '4');
      await tapKey(tester, 'submitOrderButton');
      await waitFor(tester, find.text('订单详情'));
      await settle(tester);
      await waitFor(tester, find.text('跑腿讨要'));
      await waitFor(tester, find.text('4 家分'));
      expect(find.text('付款方'), findsOneWidget);
      expect(find.text(nicknameB), findsOneWidget);
      await backAndWaitForHome(tester);

      // B（恢复会话）：对讨要还价 3 家分。
      await switchToAccount(tester, container, tokens, phoneB);
      await openOrderCard(tester, '跑腿讨要');
      await waitFor(
        tester,
        find.byKey(const ValueKey('action-counter_offer')),
      );
      await tapKey(tester, 'action-counter_offer');
      await waitFor(tester, find.byKey(const ValueKey('offerAmountField')));
      await inputText(tester, 'offerAmountField', '3');
      await inputText(tester, 'offerReasonField', '便宜一点');
      await tapKey(tester, 'offerSubmitButton');
      await waitFor(tester, find.text('还价记录'));
      await waitFor(tester, find.text('第 1 轮'));
      expect(find.text('还价 3 家分'), findsOneWidget);
      expect(find.text('理由：便宜一点'), findsOneWidget);
      expect(find.text('待处理'), findsWidgets);

      // A（恢复会话）：接受还价，B 支付 3 家分给 A，订单立即结算。
      await switchToAccount(tester, container, tokens, phoneA);
      await openOrderCard(tester, '跑腿讨要');
      await waitFor(tester, find.text('接受还价（3 家分）'));
      expect(find.byKey(const ValueKey('action-decline_offer')), findsOneWidget);
      expect(find.byKey(const ValueKey('action-cancel')), findsOneWidget);
      await tapKey(tester, 'action-accept_offer');
      await waitFor(tester, find.text('已结算'));
      await waitFor(tester, find.text('锁定成交价'));
      expect(find.byKey(const ValueKey('action-accept_offer')), findsNothing);
      expect(find.text('已接受'), findsOneWidget);
      await backAndWaitForHome(tester);
      expect(await readBalance(tester), '3');

      // A：账本记录 +3。
      await openWallet(tester);
      await waitFor(tester, find.text('跑腿讨要'));
      expect(find.text('+3'), findsOneWidget);

      // A：通知列表存在未读通知，点开后已读并跳转订单详情。
      await tester.tap(find.text('通知'));
      await tester.pump();
      await waitFor(tester, byKeyPrefix('notification-'));
      expect(
        tester
            .widget<Text>(
              find.descendant(
                of: find.byType(AppBar),
                matching: find.textContaining('条未读'),
              ),
            )
            .data,
        '通知（3 条未读）',
      );
      await tester.tap(byKeyPrefix('notification-').first);
      await tester.pump();
      await waitFor(tester, find.text('订单详情'));
      await settle(tester);
      await waitFor(tester, find.text('跑腿讨要'));
      await tester.pageBack();
      await tester.pump();
      await waitFor(tester, byKeyPrefix('notification-'));
      await settle(tester);
      await waitFor(tester, find.text('通知（2 条未读）'));

      // 回到首页并走真实 UI 退出登录。
      await tester.tap(find.text('首页'));
      await tester.pump();
      await waitFor(tester, find.byKey(const ValueKey('createOrderFab')));
      await tapKey(tester, 'logoutButton');
      final confirmButton = find.widgetWithText(FilledButton, '退出登录');
      await waitFor(tester, confirmButton);
      await tester.tap(confirmButton);
      await tester.pump();
      await waitFor(tester, find.byKey(const ValueKey('phoneField')));
      await settle(tester);
      expect(find.text('家值'), findsOneWidget);
      expect(find.text('攒家分，把家值拉满'), findsOneWidget);
      expect(
        await container.read(tokenStoreProvider).readRefreshToken(),
        isNull,
      );
    },
    timeout: const Timeout(Duration(minutes: 8)),
  );
}

Finder byKeyPrefix(String prefix) {
  return find.byWidgetPredicate((widget) {
    final key = widget.key;
    return key is ValueKey<String> && key.value.startsWith(prefix);
  });
}

Finder orderCardWithTitle(String title) {
  return find.ancestor(
    of: find.text(title),
    matching: byKeyPrefix('orderCard-'),
  );
}

Future<String> readBalance(WidgetTester tester) async {
  final balanceFinder =
      find.byKey(const ValueKey<String>('balanceAvailable'));
  if (balanceFinder.evaluate().isEmpty) {
    // 首页成员较多时订单区在首屏以下，回到余额卡片需要向上滚动。
    await tester.scrollUntilVisible(
      balanceFinder,
      -300,
      scrollable: find.byType(Scrollable).first,
      maxScrolls: 30,
    );
    await tester.pump();
  }
  await tester.ensureVisible(balanceFinder);
  await tester.pump();
  return tester.widget<Text>(balanceFinder).data!;
}

Future<String> readInviteCode(WidgetTester tester) async {
  final inviteFinder = find.textContaining('邀请码 ');
  if (inviteFinder.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      inviteFinder,
      -300,
      scrollable: find.byType(Scrollable).first,
      maxScrolls: 20,
    );
    await tester.pump();
  }
  for (final text in tester.widgetList<Text>(inviteFinder)) {
    final data = text.data;
    if (data != null && data.startsWith('邀请码 ')) {
      return data.substring('邀请码 '.length).trim();
    }
  }
  final visibleTexts = tester
      .widgetList<Text>(find.byType(Text))
      .map((text) => text.data)
      .whereType<String>()
      .toList();
  fail('首页未找到邀请码，当前文本：$visibleTexts');
}

Future<void> waitFor(
  WidgetTester tester,
  Finder finder, {
  Duration timeout = const Duration(seconds: 25),
  String? reason,
}) async {
  final deadline = DateTime.now().add(timeout);
  while (DateTime.now().isBefore(deadline)) {
    if (finder.evaluate().isNotEmpty) {
      return;
    }
    await tester.pump();
    await Future<void>.delayed(const Duration(milliseconds: 150));
  }
  fail('等待超时：${reason ?? finder.toString()}');
}

/// 推进几帧真实时间，等路由转场动画走完，避免转场中途点击命中旧页面快照。
Future<void> settle(
  WidgetTester tester, [
  Duration duration = const Duration(milliseconds: 450),
]) async {
  final deadline = DateTime.now().add(duration);
  while (DateTime.now().isBefore(deadline)) {
    await tester.pump();
    await Future<void>.delayed(const Duration(milliseconds: 50));
  }
  await tester.pump();
}

Future<void> tapKey(WidgetTester tester, String key) async {
  final finder = find.byKey(ValueKey<String>(key));
  await waitFor(tester, finder);
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  await tester.pump();
}

Future<void> inputText(
  WidgetTester tester,
  String key,
  String text,
) async {
  final finder = find.byKey(ValueKey<String>(key));
  await waitFor(tester, finder);
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.enterText(finder, text);
  await tester.pump();
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pump();
}

Future<void> selectDropdown(
  WidgetTester tester,
  String key,
  String optionText,
) async {
  final dropdown = find.byKey(ValueKey<String>(key));
  await waitFor(tester, dropdown);
  await tester.ensureVisible(dropdown);
  await tester.pump();
  await tester.tap(dropdown);
  await tester.pump();
  final option = find.text(optionText).last;
  await waitFor(tester, option);
  await tester.tap(option);
  await tester.pump();
}

Future<void> loginWithUi(
  WidgetTester tester,
  ProviderContainer container,
  String phone,
  Map<String, String> tokens,
) async {
  await waitFor(tester, find.byKey(const ValueKey('phoneField')));
  await inputText(tester, 'phoneField', phone);
  await tapKey(tester, 'sendCodeButton');
  await waitFor(tester, find.text('验证码已发送，请注意查收'));
  await inputText(tester, 'codeField', '123456');
  await tapKey(tester, 'loginButton');
  await waitFor(tester, find.byKey(const ValueKey('createHouseholdNameField')));
  await settle(tester);
  await clearSnackBars(tester);
  final token = await container.read(tokenStoreProvider).readRefreshToken();
  expect(token, isNotNull, reason: '登录后应持久化 refresh token');
  tokens[phone] = token!;
}

Future<void> goToLogin(
  WidgetTester tester,
  ProviderContainer container,
) async {
  // 这里模拟会话失效而不是点击退出登录：真正 logout 会吊销 refresh token，
  // 后续就无法在不重新发短信的情况下切回该账号。
  await container.read(authControllerProvider.notifier).handleSessionExpired();
  await tester.pump();
  await waitFor(tester, find.byKey(const ValueKey('phoneField')));
  await settle(tester);
}

Future<void> switchToAccount(
  WidgetTester tester,
  ProviderContainer container,
  Map<String, String> tokens,
  String phone,
) async {
  await goToLogin(tester, container);
  final store = container.read(tokenStoreProvider);
  await store.writeRefreshToken(tokens[phone]!);
  await container.read(authControllerProvider.notifier).retryBootstrap();
  await tester.pump();
  await waitFor(
    tester,
    find.byKey(const ValueKey('tokensEntry')),
    reason: '切换到 $phone 后进入首页',
  );
  await settle(tester);
  final rotated = await store.readRefreshToken();
  expect(rotated, isNotNull);
  tokens[phone] = rotated!;
}

Future<void> openOrderCard(WidgetTester tester, String title) async {
  final card = orderCardWithTitle(title);
  if (card.evaluate().isEmpty) {
    // 首页 ListView 懒加载，成员多时订单卡片在首屏以下，先滚动到可见。
    await tester.scrollUntilVisible(
      card,
      300,
      scrollable: find.byType(Scrollable).first,
      maxScrolls: 30,
    );
    await tester.pump();
  }
  await tester.ensureVisible(card);
  await tester.pump();
  await tester.tap(card);
  await tester.pump();
  await waitFor(tester, find.text('订单详情'));
  await settle(tester);
}

Future<void> backAndWaitForHome(WidgetTester tester) async {
  await tester.pageBack();
  await tester.pump();
  await waitFor(tester, find.byKey(const ValueKey('tokensEntry')));
  await settle(tester);
}

Future<void> openWallet(WidgetTester tester) async {
  await tester.tap(find.text('钱包'));
  await tester.pump();
  await waitFor(tester, find.text('账本明细'));
  await settle(tester, const Duration(milliseconds: 250));
}

Future<void> backToHomeTab(WidgetTester tester) async {
  await tester.tap(find.text('首页'));
  await tester.pump();
  await waitFor(tester, find.byKey(const ValueKey('createOrderFab')));
  await settle(tester, const Duration(milliseconds: 250));
}

/// SnackBar 挂在根 ScaffoldMessenger 上，跨页面会继续遮挡底部按钮，操作前先清掉。
Future<void> clearSnackBars(WidgetTester tester) async {
  final scaffold = find.byType(Scaffold);
  if (scaffold.evaluate().isEmpty) {
    return;
  }
  final messenger = ScaffoldMessenger.maybeOf(tester.element(scaffold.first));
  messenger?.clearSnackBars();
  await tester.pump();
  await settle(tester, const Duration(milliseconds: 350));
}
