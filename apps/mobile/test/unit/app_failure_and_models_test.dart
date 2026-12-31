import 'package:dio/dio.dart';
import 'package:family_trade/core/network/api_client.dart';
import 'package:family_trade/core/network/app_failure.dart';
import 'package:family_trade/features/orders/data/order_models.dart';
import 'package:family_trade/features/notifications/data/notification_models.dart';
import 'package:family_trade/features/sync/data/sync_models.dart';
import 'package:family_trade/features/wallet/data/wallet_models.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_api.dart';
import '../support/test_data.dart';

DioException _badResponse(int status, Map<String, dynamic> data) {
  final options = RequestOptions(path: '/api/test');
  return DioException(
    requestOptions: options,
    type: DioExceptionType.badResponse,
    response: Response(
      requestOptions: options,
      statusCode: status,
      data: data,
    ),
  );
}

void main() {
  group('错误映射', () {
    test('409 映射为 ConflictFailure 并保留 code/details', () {
      final failure = mapDioException(
        _badResponse(409, {
          'error': {
            'code': 'VERSION_CONFLICT',
            'message': '订单已被其他人更新',
            'details': {'currentVersion': 3},
          },
        }),
      );
      expect(failure, isA<ConflictFailure>());
      expect(failure.code, 'VERSION_CONFLICT');
      expect(failure.message, '订单已被其他人更新');
      expect(failure.statusCode, 409);
      expect(failure.details?['currentVersion'], 3);
    });

    test('422 INSUFFICIENT_BALANCE 暴露余额与所需金额', () {
      final failure = mapDioException(
        _badResponse(422, {
          'error': {
            'code': 'INSUFFICIENT_BALANCE',
            'message': '可用余额不足',
            'details': {'availableBalance': 3, 'requiredPrice': 10},
          },
        }),
      );
      expect(failure, isA<BusinessFailure>());
      expect(failure.code, 'INSUFFICIENT_BALANCE');
      expect(failure.availableBalance, 3);
      expect(failure.requiredPrice, 10);
    });

    test('401 映射为 UnauthorizedFailure', () {
      final failure = mapDioException(
        _badResponse(401, {
          'error': {
            'code': 'UNAUTHORIZED',
            'message': '登录状态已失效',
            'details': null,
          },
        }),
      );
      expect(failure, isA<UnauthorizedFailure>());
      expect(failure.message, '登录状态已失效');
    });

    test('网络超时映射为 NetworkFailure', () {
      final failure = mapDioException(
        DioException(
          requestOptions: RequestOptions(path: '/api/sync'),
          type: DioExceptionType.connectionTimeout,
        ),
      );
      expect(failure, isA<NetworkFailure>());
      expect(failure.message, contains('网络'));
    });

    test('服务端未返回错误信封时使用兜底提示', () {
      final failure = mapDioException(
        _badResponse(500, {'unexpected': true}),
      );
      expect(failure, isA<BusinessFailure>());
      expect(failure.statusCode, 500);
      expect(failure.message, '请求失败，请稍后重试');
    });
  });

  group('模型解析', () {
    test('SyncSnapshot 解析服务端枚举和可空字段', () {
      final snapshot = SyncSnapshot.fromJson(syncJson(
        templates: [templateJson()],
        orders: [orderSummaryJson()],
        notifications: notificationsJson(
          items: [notificationJson()],
          unreadCount: 1,
        ),
      ));
      expect(snapshot.household?.name, '幸福一家人');
      expect(snapshot.wallet?.availableBalance, 30);
      expect(snapshot.templates.single.title, '洗碗');
      expect(snapshot.orders.single.type, OrderType.dislikeBounty);
      expect(snapshot.orders.single.status, OrderStatus.open);
      expect(snapshot.notifications.unreadCount, 1);
      expect(snapshot.notifications.items.single.isUnread, isTrue);
      expect(snapshot.notifications.items.single.orderId, 'o1');
    });

    test('OrderDto 解析还价、事件和 allowedActions', () {
      final order = OrderDto.fromJson(orderDetailJson(
        allowedActions: const ['accept', 'counter_offer'],
        offers: [offerJson(id: 'offer-9', amount: 4)],
      ));
      expect(order.allowedActions, ['accept', 'counter_offer']);
      expect(order.can(AllowedActions.accept), isTrue);
      expect(order.can(AllowedActions.cancel), isFalse);
      expect(order.offers.single.status, OfferStatus.pending);
      expect(order.offers.single.amount, 4);
      expect(order.events.single.eventType, 'CREATED');
      expect(order.toSummary().id, order.id);
    });

    test('非法枚举线值直接报错', () {
      expect(() => OrderType.fromWire('UNKNOWN'), throwsFormatException);
      expect(() => OrderStatus.fromWire('open'), throwsFormatException);
      expect(() => OfferStatus.fromWire('PENDING '), throwsFormatException);
    });

    test('WalletDto/LedgerResponse 解析', () {
      final ledger = LedgerResponse.fromJson({
        'items': [
          {
            'id': 'l1',
            'txnId': 'tx1',
            'transactionType': 'MINT',
            'amount': 100,
            'balanceAfter': 100,
            'refType': 'HOUSEHOLD',
            'refId': 'h1',
            'orderTitle': null,
            'createdAt': '2026-12-30T08:00:00Z',
          },
        ],
        'wallet': walletJson(available: 100),
      });
      expect(ledger.wallet.availableBalance, 100);
      expect(ledger.items.single.amount, 100);
      expect(ledger.items.single.orderTitle, isNull);
    });
  });

  group('ApiClient 幂等与重试', () {
    test('网络超时重试复用同一个 Idempotency-Key，重新调用生成新 key', () async {
      final router = StubRouter();
      var calls = 0;
      router.on('POST', '/api/orders', (request) {
        calls += 1;
        if (calls == 1) {
          throw DioException(
            requestOptions: RequestOptions(path: request.path),
            type: DioExceptionType.connectionTimeout,
          );
        }
        return StubResponse.ok({'ok': true});
      });
      final api = FakeApi(router);
      final dio = Dio(BaseOptions(baseUrl: 'http://stub.local'));
      dio.httpClientAdapter = api;
      final client = ApiClient(dio);

      final result = await client.postWrite('/api/orders', {'title': '洗碗'});
      expect(result['ok'], isTrue);
      expect(api.requests.length, 2);
      expect(api.requests[0].idempotencyKey, isNotNull);
      expect(api.requests[0].idempotencyKey, api.requests[1].idempotencyKey);

      await client.postWrite('/api/orders', {'title': '洗碗'});
      expect(api.requests.length, 3);
      expect(
        api.requests[2].idempotencyKey,
        isNot(api.requests[0].idempotencyKey),
      );
    });

    test('业务错误不重试，直接抛出 AppFailure', () async {
      final router = StubRouter();
      router.on('POST', '/api/orders', (request) {
        return StubResponse.error(
          422,
          'INSUFFICIENT_BALANCE',
          '可用余额不足',
          details: {'availableBalance': 1, 'requiredPrice': 5},
        );
      });
      final api = FakeApi(router);
      final dio = Dio(BaseOptions(baseUrl: 'http://stub.local'));
      dio.httpClientAdapter = api;
      final client = ApiClient(dio);

      await expectLater(
        client.postWrite('/api/orders', {'title': '洗碗'}),
        throwsA(
          isA<BusinessFailure>().having(
            (failure) => failure.availableBalance,
            'availableBalance',
            1,
          ),
        ),
      );
      expect(api.requests.length, 1);
    });
  });
}