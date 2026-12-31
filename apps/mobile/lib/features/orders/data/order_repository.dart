import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/dio_client.dart';
import 'order_models.dart';

class OrderRepository {
  OrderRepository(this._api);

  final ApiClient _api;

  Future<OrderListResponse> list({
    OrderStatus? status,
    OrderType? type,
  }) async {
    final query = <String, dynamic>{
      if (status != null) 'status': status.wire,
      if (type != null) 'type': type.wire,
    };
    final json = await _api.getJson('/api/orders', query: query);
    return OrderListResponse.fromJson(json);
  }

  Future<OrderDto> getOrder(String id) async {
    final json = await _api.getJson('/api/orders/$id');
    return OrderDto.fromJson(json);
  }

  Future<OrderMutationResponse> createOrder({
    required OrderType type,
    required String title,
    required String description,
    required int price,
    String? templateId,
    String? counterpartyId,
  }) async {
    final json = await _api.postWrite('/api/orders', {
      'type': type.wire,
      'title': title,
      'description': description,
      'price': price,
      if (templateId != null) 'templateId': templateId,
      if (counterpartyId != null) 'counterpartyId': counterpartyId,
    });
    return OrderMutationResponse.fromJson(json);
  }

  Future<OrderMutationResponse> orderAction(
    String orderId,
    String action,
    int expectedVersion,
  ) async {
    final json = await _api.postWrite(
      '/api/orders/$orderId/$action',
      {'expectedVersion': expectedVersion},
    );
    return OrderMutationResponse.fromJson(json);
  }

  Future<OrderMutationResponse> submitOffer({
    required String orderId,
    required int amount,
    required String reason,
    required int expectedVersion,
  }) async {
    final json = await _api.postWrite('/api/orders/$orderId/offers', {
      'amount': amount,
      'reason': reason,
      'expectedVersion': expectedVersion,
    });
    return OrderMutationResponse.fromJson(json);
  }

  Future<OrderMutationResponse> resolveOffer({
    required String offerId,
    required bool accept,
    required int expectedVersion,
  }) async {
    final action = accept ? 'accept' : 'decline';
    final json = await _api.postWrite(
      '/api/offers/$offerId/$action',
      {'expectedVersion': expectedVersion},
    );
    return OrderMutationResponse.fromJson(json);
  }
}

final orderRepositoryProvider = Provider<OrderRepository>(
  (ref) => OrderRepository(ref.watch(apiClientProvider)),
);