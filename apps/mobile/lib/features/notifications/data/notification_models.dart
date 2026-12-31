// ignore_for_file: invalid_annotation_target

import 'package:freezed_annotation/freezed_annotation.dart';

part 'notification_models.freezed.dart';
part 'notification_models.g.dart';

abstract final class NotificationTypes {
  static const String orderCreated = 'ORDER_CREATED';
  static const String orderOffered = 'ORDER_OFFERED';
  static const String orderOfferAccepted = 'ORDER_OFFER_ACCEPTED';
  static const String orderOfferDeclined = 'ORDER_OFFER_DECLINED';
  static const String orderAccepted = 'ORDER_ACCEPTED';
  static const String orderCompleted = 'ORDER_COMPLETED';
  static const String orderConfirmed = 'ORDER_CONFIRMED';
  static const String orderCanceled = 'ORDER_CANCELED';
  static const String orderRejected = 'ORDER_REJECTED';
  static const String ruleCreated = 'RULE_CREATED';
  static const String ruleUpdated = 'RULE_UPDATED';
  static const String ruleOffered = 'RULE_OFFERED';
  static const String ruleOfferAccepted = 'RULE_OFFER_ACCEPTED';
  static const String ruleOfferDeclined = 'RULE_OFFER_DECLINED';
  static const String rulePenaltyWarning = 'RULE_PENALTY_WARNING';
  static const String rulePenaltyWaived = 'RULE_PENALTY_WAIVED';
  static const String rulePenaltyDeducted = 'RULE_PENALTY_DEDUCTED';
}

@freezed
class AppNotification with _$AppNotification {
  const factory AppNotification({
    required String id,
    required String type,
    required String title,
    required String body,
    @Default(<String, dynamic>{}) Map<String, dynamic> payload,
    DateTime? readAt,
    required DateTime createdAt,
  }) = _AppNotification;

  factory AppNotification.fromJson(Map<String, dynamic> json) => _$AppNotificationFromJson(json);
}

extension AppNotificationX on AppNotification {
  bool get isUnread => readAt == null;

  String? get orderId {
    final value = payload['orderId'];
    return value is String && value.isNotEmpty ? value : null;
  }

  String? get ruleId {
    final value = payload['ruleId'];
    return value is String && value.isNotEmpty ? value : null;
  }

  String? get violationId {
    final value = payload['violationId'];
    return value is String && value.isNotEmpty ? value : null;
  }
}

@freezed
class NotificationListResponse with _$NotificationListResponse {
  const factory NotificationListResponse({
    required List<AppNotification> items,
    required int unreadCount,
  }) = _NotificationListResponse;

  factory NotificationListResponse.fromJson(Map<String, dynamic> json) => _$NotificationListResponseFromJson(json);
}

@freezed
class NotificationReadResponse with _$NotificationReadResponse {
  const factory NotificationReadResponse({
    required AppNotification notification,
    required int unreadCount,
  }) = _NotificationReadResponse;

  factory NotificationReadResponse.fromJson(Map<String, dynamic> json) => _$NotificationReadResponseFromJson(json);
}