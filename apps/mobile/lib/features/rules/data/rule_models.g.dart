// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'rule_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$RuleOfferDtoImpl _$$RuleOfferDtoImplFromJson(Map<String, dynamic> json) =>
    _$RuleOfferDtoImpl(
      id: json['id'] as String,
      ruleId: json['ruleId'] as String,
      roundNo: (json['roundNo'] as num).toInt(),
      proposerId: json['proposerId'] as String,
      amount: (json['amount'] as num).toInt(),
      reason: json['reason'] as String,
      status: json['status'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      resolvedAt: json['resolvedAt'] == null
          ? null
          : DateTime.parse(json['resolvedAt'] as String),
    );

Map<String, dynamic> _$$RuleOfferDtoImplToJson(_$RuleOfferDtoImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'ruleId': instance.ruleId,
      'roundNo': instance.roundNo,
      'proposerId': instance.proposerId,
      'amount': instance.amount,
      'reason': instance.reason,
      'status': instance.status,
      'createdAt': instance.createdAt.toIso8601String(),
      'resolvedAt': instance.resolvedAt?.toIso8601String(),
    };

_$RuleViolationDtoImpl _$$RuleViolationDtoImplFromJson(
        Map<String, dynamic> json) =>
    _$RuleViolationDtoImpl(
      id: json['id'] as String,
      ruleId: json['ruleId'] as String,
      sequenceNo: (json['sequenceNo'] as num).toInt(),
      penaltyPrice: (json['penaltyPrice'] as num).toInt(),
      status: json['status'] as String,
      isWaivable: json['isWaivable'] as bool,
      version: (json['version'] as num).toInt(),
      allowedActions: (json['allowedActions'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const <String>[],
      createdAt: DateTime.parse(json['createdAt'] as String),
      resolvedAt: json['resolvedAt'] == null
          ? null
          : DateTime.parse(json['resolvedAt'] as String),
    );

Map<String, dynamic> _$$RuleViolationDtoImplToJson(
        _$RuleViolationDtoImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'ruleId': instance.ruleId,
      'sequenceNo': instance.sequenceNo,
      'penaltyPrice': instance.penaltyPrice,
      'status': instance.status,
      'isWaivable': instance.isWaivable,
      'version': instance.version,
      'allowedActions': instance.allowedActions,
      'createdAt': instance.createdAt.toIso8601String(),
      'resolvedAt': instance.resolvedAt?.toIso8601String(),
    };

_$RuleDtoImpl _$$RuleDtoImplFromJson(Map<String, dynamic> json) =>
    _$RuleDtoImpl(
      id: json['id'] as String,
      householdId: json['householdId'] as String,
      authorId: json['authorId'] as String,
      targetId: json['targetId'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      penaltyPrice: (json['penaltyPrice'] as num).toInt(),
      violationCount: (json['violationCount'] as num).toInt(),
      waivableRemaining: (json['waivableRemaining'] as num).toInt(),
      waivableLimit: (json['waivableLimit'] as num).toInt(),
      version: (json['version'] as num).toInt(),
      isActive: json['isActive'] as bool,
      allowedActions: (json['allowedActions'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const <String>[],
      offers: (json['offers'] as List<dynamic>?)
              ?.map((e) => RuleOfferDto.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <RuleOfferDto>[],
      violations: (json['violations'] as List<dynamic>?)
              ?.map((e) => RuleViolationDto.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <RuleViolationDto>[],
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );

Map<String, dynamic> _$$RuleDtoImplToJson(_$RuleDtoImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'householdId': instance.householdId,
      'authorId': instance.authorId,
      'targetId': instance.targetId,
      'title': instance.title,
      'description': instance.description,
      'penaltyPrice': instance.penaltyPrice,
      'violationCount': instance.violationCount,
      'waivableRemaining': instance.waivableRemaining,
      'waivableLimit': instance.waivableLimit,
      'version': instance.version,
      'isActive': instance.isActive,
      'allowedActions': instance.allowedActions,
      'offers': instance.offers,
      'violations': instance.violations,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
    };

_$RuleSummaryDtoImpl _$$RuleSummaryDtoImplFromJson(Map<String, dynamic> json) =>
    _$RuleSummaryDtoImpl(
      id: json['id'] as String,
      householdId: json['householdId'] as String,
      authorId: json['authorId'] as String,
      targetId: json['targetId'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      penaltyPrice: (json['penaltyPrice'] as num).toInt(),
      violationCount: (json['violationCount'] as num).toInt(),
      waivableRemaining: (json['waivableRemaining'] as num).toInt(),
      waivableLimit: (json['waivableLimit'] as num).toInt(),
      version: (json['version'] as num).toInt(),
      isActive: json['isActive'] as bool,
      allowedActions: (json['allowedActions'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const <String>[],
      pendingOfferId: json['pendingOfferId'] as String?,
      pendingOfferAmount: (json['pendingOfferAmount'] as num?)?.toInt(),
      pendingViolationId: json['pendingViolationId'] as String?,
      pendingViolationSequence:
          (json['pendingViolationSequence'] as num?)?.toInt(),
      pendingViolationPrice: (json['pendingViolationPrice'] as num?)?.toInt(),
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );

Map<String, dynamic> _$$RuleSummaryDtoImplToJson(
        _$RuleSummaryDtoImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'householdId': instance.householdId,
      'authorId': instance.authorId,
      'targetId': instance.targetId,
      'title': instance.title,
      'description': instance.description,
      'penaltyPrice': instance.penaltyPrice,
      'violationCount': instance.violationCount,
      'waivableRemaining': instance.waivableRemaining,
      'waivableLimit': instance.waivableLimit,
      'version': instance.version,
      'isActive': instance.isActive,
      'allowedActions': instance.allowedActions,
      'pendingOfferId': instance.pendingOfferId,
      'pendingOfferAmount': instance.pendingOfferAmount,
      'pendingViolationId': instance.pendingViolationId,
      'pendingViolationSequence': instance.pendingViolationSequence,
      'pendingViolationPrice': instance.pendingViolationPrice,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
    };

_$RuleListResponseImpl _$$RuleListResponseImplFromJson(
        Map<String, dynamic> json) =>
    _$RuleListResponseImpl(
      rules: (json['rules'] as List<dynamic>)
          .map((e) => RuleSummaryDto.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$$RuleListResponseImplToJson(
        _$RuleListResponseImpl instance) =>
    <String, dynamic>{
      'rules': instance.rules,
    };

_$RuleMutationResponseImpl _$$RuleMutationResponseImplFromJson(
        Map<String, dynamic> json) =>
    _$RuleMutationResponseImpl(
      rule: RuleDto.fromJson(json['rule'] as Map<String, dynamic>),
      wallet: WalletDto.fromJson(json['wallet'] as Map<String, dynamic>),
      household:
          HouseholdDto.fromJson(json['household'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$$RuleMutationResponseImplToJson(
        _$RuleMutationResponseImpl instance) =>
    <String, dynamic>{
      'rule': instance.rule,
      'wallet': instance.wallet,
      'household': instance.household,
    };
