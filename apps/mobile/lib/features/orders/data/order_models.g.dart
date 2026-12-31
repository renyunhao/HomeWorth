// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$OfferDtoImpl _$$OfferDtoImplFromJson(Map<String, dynamic> json) =>
    _$OfferDtoImpl(
      id: json['id'] as String,
      orderId: json['orderId'] as String,
      roundNo: (json['roundNo'] as num).toInt(),
      proposerId: json['proposerId'] as String,
      amount: (json['amount'] as num).toInt(),
      reason: json['reason'] as String,
      status: const OfferStatusConverter().fromJson(json['status'] as String),
      createdAt: DateTime.parse(json['createdAt'] as String),
      resolvedAt: json['resolvedAt'] == null
          ? null
          : DateTime.parse(json['resolvedAt'] as String),
    );

Map<String, dynamic> _$$OfferDtoImplToJson(_$OfferDtoImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'orderId': instance.orderId,
      'roundNo': instance.roundNo,
      'proposerId': instance.proposerId,
      'amount': instance.amount,
      'reason': instance.reason,
      'status': const OfferStatusConverter().toJson(instance.status),
      'createdAt': instance.createdAt.toIso8601String(),
      'resolvedAt': instance.resolvedAt?.toIso8601String(),
    };

_$OrderEventDtoImpl _$$OrderEventDtoImplFromJson(Map<String, dynamic> json) =>
    _$OrderEventDtoImpl(
      id: json['id'] as String,
      orderId: json['orderId'] as String,
      actorId: json['actorId'] as String,
      eventType: json['eventType'] as String,
      payload:
          json['payload'] as Map<String, dynamic>? ?? const <String, dynamic>{},
      createdAt: DateTime.parse(json['createdAt'] as String),
    );

Map<String, dynamic> _$$OrderEventDtoImplToJson(_$OrderEventDtoImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'orderId': instance.orderId,
      'actorId': instance.actorId,
      'eventType': instance.eventType,
      'payload': instance.payload,
      'createdAt': instance.createdAt.toIso8601String(),
    };

_$OrderDtoImpl _$$OrderDtoImplFromJson(Map<String, dynamic> json) =>
    _$OrderDtoImpl(
      id: json['id'] as String,
      householdId: json['householdId'] as String,
      type: const OrderTypeConverter().fromJson(json['type'] as String),
      status: const OrderStatusConverter().fromJson(json['status'] as String),
      creatorId: json['creatorId'] as String,
      doerId: json['doerId'] as String?,
      counterpartyId: json['counterpartyId'] as String?,
      templateId: json['templateId'] as String?,
      title: json['title'] as String,
      description: json['description'] as String,
      currentPrice: (json['currentPrice'] as num).toInt(),
      acceptedPrice: (json['acceptedPrice'] as num?)?.toInt(),
      version: (json['version'] as num).toInt(),
      allowedActions: (json['allowedActions'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const <String>[],
      offers: (json['offers'] as List<dynamic>?)
              ?.map((e) => OfferDto.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <OfferDto>[],
      events: (json['events'] as List<dynamic>?)
              ?.map((e) => OrderEventDto.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <OrderEventDto>[],
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      acceptedAt: json['acceptedAt'] == null
          ? null
          : DateTime.parse(json['acceptedAt'] as String),
      completedAt: json['completedAt'] == null
          ? null
          : DateTime.parse(json['completedAt'] as String),
      settledAt: json['settledAt'] == null
          ? null
          : DateTime.parse(json['settledAt'] as String),
      canceledAt: json['canceledAt'] == null
          ? null
          : DateTime.parse(json['canceledAt'] as String),
    );

Map<String, dynamic> _$$OrderDtoImplToJson(_$OrderDtoImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'householdId': instance.householdId,
      'type': const OrderTypeConverter().toJson(instance.type),
      'status': const OrderStatusConverter().toJson(instance.status),
      'creatorId': instance.creatorId,
      'doerId': instance.doerId,
      'counterpartyId': instance.counterpartyId,
      'templateId': instance.templateId,
      'title': instance.title,
      'description': instance.description,
      'currentPrice': instance.currentPrice,
      'acceptedPrice': instance.acceptedPrice,
      'version': instance.version,
      'allowedActions': instance.allowedActions,
      'offers': instance.offers,
      'events': instance.events,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
      'acceptedAt': instance.acceptedAt?.toIso8601String(),
      'completedAt': instance.completedAt?.toIso8601String(),
      'settledAt': instance.settledAt?.toIso8601String(),
      'canceledAt': instance.canceledAt?.toIso8601String(),
    };

_$OrderSummaryDtoImpl _$$OrderSummaryDtoImplFromJson(
        Map<String, dynamic> json) =>
    _$OrderSummaryDtoImpl(
      id: json['id'] as String,
      householdId: json['householdId'] as String,
      type: const OrderTypeConverter().fromJson(json['type'] as String),
      status: const OrderStatusConverter().fromJson(json['status'] as String),
      creatorId: json['creatorId'] as String,
      doerId: json['doerId'] as String?,
      counterpartyId: json['counterpartyId'] as String?,
      templateId: json['templateId'] as String?,
      title: json['title'] as String,
      description: json['description'] as String,
      currentPrice: (json['currentPrice'] as num).toInt(),
      acceptedPrice: (json['acceptedPrice'] as num?)?.toInt(),
      version: (json['version'] as num).toInt(),
      allowedActions: (json['allowedActions'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const <String>[],
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      acceptedAt: json['acceptedAt'] == null
          ? null
          : DateTime.parse(json['acceptedAt'] as String),
      completedAt: json['completedAt'] == null
          ? null
          : DateTime.parse(json['completedAt'] as String),
      settledAt: json['settledAt'] == null
          ? null
          : DateTime.parse(json['settledAt'] as String),
      canceledAt: json['canceledAt'] == null
          ? null
          : DateTime.parse(json['canceledAt'] as String),
    );

Map<String, dynamic> _$$OrderSummaryDtoImplToJson(
        _$OrderSummaryDtoImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'householdId': instance.householdId,
      'type': const OrderTypeConverter().toJson(instance.type),
      'status': const OrderStatusConverter().toJson(instance.status),
      'creatorId': instance.creatorId,
      'doerId': instance.doerId,
      'counterpartyId': instance.counterpartyId,
      'templateId': instance.templateId,
      'title': instance.title,
      'description': instance.description,
      'currentPrice': instance.currentPrice,
      'acceptedPrice': instance.acceptedPrice,
      'version': instance.version,
      'allowedActions': instance.allowedActions,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
      'acceptedAt': instance.acceptedAt?.toIso8601String(),
      'completedAt': instance.completedAt?.toIso8601String(),
      'settledAt': instance.settledAt?.toIso8601String(),
      'canceledAt': instance.canceledAt?.toIso8601String(),
    };

_$OrderListResponseImpl _$$OrderListResponseImplFromJson(
        Map<String, dynamic> json) =>
    _$OrderListResponseImpl(
      orders: (json['orders'] as List<dynamic>)
          .map((e) => OrderSummaryDto.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$$OrderListResponseImplToJson(
        _$OrderListResponseImpl instance) =>
    <String, dynamic>{
      'orders': instance.orders,
    };

_$OrderMutationResponseImpl _$$OrderMutationResponseImplFromJson(
        Map<String, dynamic> json) =>
    _$OrderMutationResponseImpl(
      order: OrderDto.fromJson(json['order'] as Map<String, dynamic>),
      wallet: WalletDto.fromJson(json['wallet'] as Map<String, dynamic>),
      household:
          HouseholdDto.fromJson(json['household'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$$OrderMutationResponseImplToJson(
        _$OrderMutationResponseImpl instance) =>
    <String, dynamic>{
      'order': instance.order,
      'wallet': instance.wallet,
      'household': instance.household,
    };
