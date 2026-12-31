// ignore_for_file: invalid_annotation_target

import 'package:freezed_annotation/freezed_annotation.dart';

import '../../household/data/household_models.dart';
import '../../wallet/data/wallet_models.dart';

part 'rule_models.freezed.dart';
part 'rule_models.g.dart';

abstract final class RuleAllowedActions {
  static const String trigger = 'trigger';
  static const String counterOffer = 'counter_offer';
  static const String acceptOffer = 'accept_offer';
  static const String declineOffer = 'decline_offer';
  static const String learn = 'learn';
  static const String pay = 'pay';
  static const String edit = 'edit';
  static const String deactivate = 'deactivate';
}

abstract final class RuleViolationStatuses {
  static const String pending = 'PENDING';
  static const String waived = 'WAIVED';
  static const String deducted = 'DEDUCTED';
}

abstract final class RuleOfferStatuses {
  static const String pending = 'PENDING';
  static const String accepted = 'ACCEPTED';
  static const String declined = 'DECLINED';
  static const String canceled = 'CANCELED';
}

@freezed
class RuleOfferDto with _$RuleOfferDto {
  const factory RuleOfferDto({
    required String id,
    required String ruleId,
    required int roundNo,
    required String proposerId,
    required int amount,
    required String reason,
    required String status,
    required DateTime createdAt,
    DateTime? resolvedAt,
  }) = _RuleOfferDto;

  factory RuleOfferDto.fromJson(Map<String, dynamic> json) => _$RuleOfferDtoFromJson(json);
}

@freezed
class RuleViolationDto with _$RuleViolationDto {
  const factory RuleViolationDto({
    required String id,
    required String ruleId,
    required int sequenceNo,
    required int penaltyPrice,
    required String status,
    required bool isWaivable,
    required int version,
    @Default(<String>[]) List<String> allowedActions,
    required DateTime createdAt,
    DateTime? resolvedAt,
  }) = _RuleViolationDto;

  factory RuleViolationDto.fromJson(Map<String, dynamic> json) => _$RuleViolationDtoFromJson(json);
}

@freezed
class RuleDto with _$RuleDto {
  const factory RuleDto({
    required String id,
    required String householdId,
    required String authorId,
    required String targetId,
    required String title,
    required String description,
    required int penaltyPrice,
    required int violationCount,
    required int waivableRemaining,
    required int waivableLimit,
    required int version,
    required bool isActive,
    @Default(<String>[]) List<String> allowedActions,
    @Default(<RuleOfferDto>[]) List<RuleOfferDto> offers,
    @Default(<RuleViolationDto>[]) List<RuleViolationDto> violations,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _RuleDto;

  factory RuleDto.fromJson(Map<String, dynamic> json) => _$RuleDtoFromJson(json);
}

@freezed
class RuleSummaryDto with _$RuleSummaryDto {
  const factory RuleSummaryDto({
    required String id,
    required String householdId,
    required String authorId,
    required String targetId,
    required String title,
    required String description,
    required int penaltyPrice,
    required int violationCount,
    required int waivableRemaining,
    required int waivableLimit,
    required int version,
    required bool isActive,
    @Default(<String>[]) List<String> allowedActions,
    String? pendingOfferId,
    int? pendingOfferAmount,
    String? pendingViolationId,
    int? pendingViolationSequence,
    int? pendingViolationPrice,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _RuleSummaryDto;

  factory RuleSummaryDto.fromJson(Map<String, dynamic> json) => _$RuleSummaryDtoFromJson(json);
}

@freezed
class RuleListResponse with _$RuleListResponse {
  const factory RuleListResponse({
    required List<RuleSummaryDto> rules,
  }) = _RuleListResponse;

  factory RuleListResponse.fromJson(Map<String, dynamic> json) => _$RuleListResponseFromJson(json);
}

@freezed
class RuleMutationResponse with _$RuleMutationResponse {
  const factory RuleMutationResponse({
    required RuleDto rule,
    required WalletDto wallet,
    required HouseholdDto household,
  }) = _RuleMutationResponse;

  factory RuleMutationResponse.fromJson(Map<String, dynamic> json) => _$RuleMutationResponseFromJson(json);
}

extension RuleDtoX on RuleDto {
  bool can(String action) => allowedActions.contains(action);

  RuleOfferDto? get pendingOffer {
    for (final offer in offers) {
      if (offer.status == RuleOfferStatuses.pending) {
        return offer;
      }
    }
    return null;
  }

  RuleViolationDto? get pendingViolation {
    for (final violation in violations) {
      if (violation.status == RuleViolationStatuses.pending) {
        return violation;
      }
    }
    return null;
  }

  RuleSummaryDto toSummary() {
    final offer = pendingOffer;
    final violation = pendingViolation;
    return RuleSummaryDto(
      id: id,
      householdId: householdId,
      authorId: authorId,
      targetId: targetId,
      title: title,
      description: description,
      penaltyPrice: penaltyPrice,
      violationCount: violationCount,
      waivableRemaining: waivableRemaining,
      waivableLimit: waivableLimit,
      version: version,
      isActive: isActive,
      allowedActions: allowedActions,
      pendingOfferId: offer?.id,
      pendingOfferAmount: offer?.amount,
      pendingViolationId: violation?.id,
      pendingViolationSequence: violation?.sequenceNo,
      pendingViolationPrice: violation?.penaltyPrice,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}

extension RuleSummaryDtoX on RuleSummaryDto {
  bool can(String action) => allowedActions.contains(action);
}

extension RuleViolationDtoX on RuleViolationDto {
  bool can(String action) => allowedActions.contains(action);

  bool get isPending => status == RuleViolationStatuses.pending;
  bool get isWaived => status == RuleViolationStatuses.waived;
  bool get isDeducted => status == RuleViolationStatuses.deducted;
}

extension RuleOfferDtoX on RuleOfferDto {
  bool get isPending => status == RuleOfferStatuses.pending;
}
