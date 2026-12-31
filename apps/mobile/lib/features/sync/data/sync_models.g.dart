// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sync_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$SyncSnapshotImpl _$$SyncSnapshotImplFromJson(Map<String, dynamic> json) =>
    _$SyncSnapshotImpl(
      serverTimeUtc: DateTime.parse(json['serverTimeUtc'] as String),
      user: UserDto.fromJson(json['user'] as Map<String, dynamic>),
      household: json['household'] == null
          ? null
          : HouseholdDto.fromJson(json['household'] as Map<String, dynamic>),
      wallet: json['wallet'] == null
          ? null
          : WalletDto.fromJson(json['wallet'] as Map<String, dynamic>),
      templates: (json['templates'] as List<dynamic>?)
              ?.map((e) => TaskTemplate.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <TaskTemplate>[],
      orders: (json['orders'] as List<dynamic>?)
              ?.map((e) => OrderSummaryDto.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <OrderSummaryDto>[],
      rules: (json['rules'] as List<dynamic>?)
              ?.map((e) => RuleSummaryDto.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <RuleSummaryDto>[],
      notifications: NotificationListResponse.fromJson(
          json['notifications'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$$SyncSnapshotImplToJson(_$SyncSnapshotImpl instance) =>
    <String, dynamic>{
      'serverTimeUtc': instance.serverTimeUtc.toIso8601String(),
      'user': instance.user,
      'household': instance.household,
      'wallet': instance.wallet,
      'templates': instance.templates,
      'orders': instance.orders,
      'rules': instance.rules,
      'notifications': instance.notifications,
    };
