// ignore_for_file: invalid_annotation_target

import 'package:freezed_annotation/freezed_annotation.dart';

import '../../auth/data/auth_models.dart';
import '../../household/data/household_models.dart';
import '../../notifications/data/notification_models.dart';
import '../../orders/data/order_models.dart';
import '../../rules/data/rule_models.dart';
import '../../templates/data/template_models.dart';
import '../../wallet/data/wallet_models.dart';

part 'sync_models.freezed.dart';
part 'sync_models.g.dart';

@freezed
class SyncSnapshot with _$SyncSnapshot {
  const factory SyncSnapshot({
    required DateTime serverTimeUtc,
    required UserDto user,
    HouseholdDto? household,
    WalletDto? wallet,
    @Default(<TaskTemplate>[]) List<TaskTemplate> templates,
    @Default(<OrderSummaryDto>[]) List<OrderSummaryDto> orders,
    @Default(<RuleSummaryDto>[]) List<RuleSummaryDto> rules,
    required NotificationListResponse notifications,
  }) = _SyncSnapshot;

  factory SyncSnapshot.fromJson(Map<String, dynamic> json) => _$SyncSnapshotFromJson(json);
}