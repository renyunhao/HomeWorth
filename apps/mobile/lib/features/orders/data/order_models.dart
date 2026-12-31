// ignore_for_file: invalid_annotation_target

import 'package:freezed_annotation/freezed_annotation.dart';

import '../../household/data/household_models.dart';
import '../../wallet/data/wallet_models.dart';

part 'order_models.freezed.dart';
part 'order_models.g.dart';

enum OrderType {
  dislikeBounty('DISLIKE_BOUNTY', '悬赏·不喜欢'),
  likeBounty('LIKE_BOUNTY', '悬赏·喜欢'),
  invite('INVITE', '邀请'),
  claim('CLAIM', '主动讨要');

  const OrderType(this.wire, this.label);

  final String wire;
  final String label;

  static OrderType fromWire(String value) => switch (value) {
        'DISLIKE_BOUNTY' => OrderType.dislikeBounty,
        'LIKE_BOUNTY' => OrderType.likeBounty,
        'INVITE' => OrderType.invite,
        'CLAIM' => OrderType.claim,
        _ => throw FormatException('未知订单类型: $value'),
      };
}

enum OrderStatus {
  open('OPEN', '待处理'),
  accepted('ACCEPTED', '已接取'),
  completed('COMPLETED', '待确认'),
  settled('SETTLED', '已结算'),
  canceled('CANCELED', '已取消');

  const OrderStatus(this.wire, this.label);

  final String wire;
  final String label;

  static OrderStatus fromWire(String value) => switch (value) {
        'OPEN' => OrderStatus.open,
        'ACCEPTED' => OrderStatus.accepted,
        'COMPLETED' => OrderStatus.completed,
        'SETTLED' => OrderStatus.settled,
        'CANCELED' => OrderStatus.canceled,
        _ => throw FormatException('未知订单状态: $value'),
      };
}

enum OfferStatus {
  pending('PENDING', '待处理'),
  accepted('ACCEPTED', '已接受'),
  declined('DECLINED', '已拒绝'),
  canceled('CANCELED', '已作废');

  const OfferStatus(this.wire, this.label);

  final String wire;
  final String label;

  static OfferStatus fromWire(String value) => switch (value) {
        'PENDING' => OfferStatus.pending,
        'ACCEPTED' => OfferStatus.accepted,
        'DECLINED' => OfferStatus.declined,
        'CANCELED' => OfferStatus.canceled,
        _ => throw FormatException('未知还价状态: $value'),
      };
}

class OrderTypeConverter extends JsonConverter<OrderType, String> {
  const OrderTypeConverter();

  @override
  OrderType fromJson(String json) => OrderType.fromWire(json);

  @override
  String toJson(OrderType object) => object.wire;
}

class OrderStatusConverter extends JsonConverter<OrderStatus, String> {
  const OrderStatusConverter();

  @override
  OrderStatus fromJson(String json) => OrderStatus.fromWire(json);

  @override
  String toJson(OrderStatus object) => object.wire;
}

class OfferStatusConverter extends JsonConverter<OfferStatus, String> {
  const OfferStatusConverter();

  @override
  OfferStatus fromJson(String json) => OfferStatus.fromWire(json);

  @override
  String toJson(OfferStatus object) => object.wire;
}

/// allowedActions 取值，与后端一致。
abstract final class AllowedActions {
  static const String accept = 'accept';
  static const String complete = 'complete';
  static const String confirm = 'confirm';
  static const String cancel = 'cancel';
  static const String reject = 'reject';
  static const String counterOffer = 'counter_offer';
  static const String acceptOffer = 'accept_offer';
  static const String declineOffer = 'decline_offer';
}

@freezed
class OfferDto with _$OfferDto {
  const factory OfferDto({
    required String id,
    required String orderId,
    required int roundNo,
    required String proposerId,
    required int amount,
    required String reason,
    @OfferStatusConverter() required OfferStatus status,
    required DateTime createdAt,
    DateTime? resolvedAt,
  }) = _OfferDto;

  factory OfferDto.fromJson(Map<String, dynamic> json) => _$OfferDtoFromJson(json);
}

@freezed
class OrderEventDto with _$OrderEventDto {
  const factory OrderEventDto({
    required String id,
    required String orderId,
    required String actorId,
    required String eventType,
    @Default(<String, dynamic>{}) Map<String, dynamic> payload,
    required DateTime createdAt,
  }) = _OrderEventDto;

  factory OrderEventDto.fromJson(Map<String, dynamic> json) => _$OrderEventDtoFromJson(json);
}

@freezed
class OrderDto with _$OrderDto {
  const factory OrderDto({
    required String id,
    required String householdId,
    @OrderTypeConverter() required OrderType type,
    @OrderStatusConverter() required OrderStatus status,
    required String creatorId,
    String? doerId,
    String? counterpartyId,
    String? templateId,
    required String title,
    required String description,
    required int currentPrice,
    int? acceptedPrice,
    required int version,
    @Default(<String>[]) List<String> allowedActions,
    @Default(<OfferDto>[]) List<OfferDto> offers,
    @Default(<OrderEventDto>[]) List<OrderEventDto> events,
    required DateTime createdAt,
    required DateTime updatedAt,
    DateTime? acceptedAt,
    DateTime? completedAt,
    DateTime? settledAt,
    DateTime? canceledAt,
  }) = _OrderDto;

  factory OrderDto.fromJson(Map<String, dynamic> json) => _$OrderDtoFromJson(json);
}

@freezed
class OrderSummaryDto with _$OrderSummaryDto {
  const factory OrderSummaryDto({
    required String id,
    required String householdId,
    @OrderTypeConverter() required OrderType type,
    @OrderStatusConverter() required OrderStatus status,
    required String creatorId,
    String? doerId,
    String? counterpartyId,
    String? templateId,
    required String title,
    required String description,
    required int currentPrice,
    int? acceptedPrice,
    required int version,
    @Default(<String>[]) List<String> allowedActions,
    required DateTime createdAt,
    required DateTime updatedAt,
    DateTime? acceptedAt,
    DateTime? completedAt,
    DateTime? settledAt,
    DateTime? canceledAt,
  }) = _OrderSummaryDto;

  factory OrderSummaryDto.fromJson(Map<String, dynamic> json) => _$OrderSummaryDtoFromJson(json);
}

@freezed
class OrderListResponse with _$OrderListResponse {
  const factory OrderListResponse({required List<OrderSummaryDto> orders}) = _OrderListResponse;

  factory OrderListResponse.fromJson(Map<String, dynamic> json) => _$OrderListResponseFromJson(json);
}

@freezed
class OrderMutationResponse with _$OrderMutationResponse {
  const factory OrderMutationResponse({
    required OrderDto order,
    required WalletDto wallet,
    required HouseholdDto household,
  }) = _OrderMutationResponse;

  factory OrderMutationResponse.fromJson(Map<String, dynamic> json) => _$OrderMutationResponseFromJson(json);
}

extension OrderDtoX on OrderDto {
  bool can(String action) => allowedActions.contains(action);

  OfferDto? get pendingOffer {
    for (final offer in offers) {
      if (offer.status == OfferStatus.pending) {
        return offer;
      }
    }
    return null;
  }

  OrderSummaryDto toSummary() => OrderSummaryDto(
        id: id,
        householdId: householdId,
        type: type,
        status: status,
        creatorId: creatorId,
        doerId: doerId,
        counterpartyId: counterpartyId,
        templateId: templateId,
        title: title,
        description: description,
        currentPrice: currentPrice,
        acceptedPrice: acceptedPrice,
        version: version,
        allowedActions: allowedActions,
        createdAt: createdAt,
        updatedAt: updatedAt,
        acceptedAt: acceptedAt,
        completedAt: completedAt,
        settledAt: settledAt,
        canceledAt: canceledAt,
      );
}