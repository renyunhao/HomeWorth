import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/dio_client.dart';
import 'rule_models.dart';

class RuleRepository {
  RuleRepository(this._api);

  final ApiClient _api;

  Future<RuleListResponse> list() async {
    final json = await _api.getJson('/api/rules');
    return RuleListResponse.fromJson(json);
  }

  Future<RuleDto> getRule(String id) async {
    final json = await _api.getJson('/api/rules/$id');
    return RuleDto.fromJson(json);
  }

  Future<RuleMutationResponse> createRule({
    required String targetId,
    required String title,
    required String description,
    required int penaltyPrice,
  }) async {
    final json = await _api.postWrite('/api/rules', {
      'targetId': targetId,
      'title': title,
      'description': description,
      'penaltyPrice': penaltyPrice,
    });
    return RuleMutationResponse.fromJson(json);
  }

  Future<RuleMutationResponse> updateRule(
    String id, {
    required int expectedVersion,
    String? title,
    String? description,
    int? penaltyPrice,
  }) async {
    final json = await _api.patchWrite('/api/rules/$id', {
      'expectedVersion': expectedVersion,
      if (title != null) 'title': title,
      if (description != null) 'description': description,
      if (penaltyPrice != null) 'penaltyPrice': penaltyPrice,
    });
    return RuleMutationResponse.fromJson(json);
  }

  Future<RuleMutationResponse> deactivateRule(String id) async {
    final json = await _api.deleteWrite('/api/rules/$id');
    return RuleMutationResponse.fromJson(json);
  }

  Future<RuleMutationResponse> triggerViolation(
    String ruleId,
    int expectedVersion,
  ) async {
    final json = await _api.postWrite('/api/rules/$ruleId/violations', {
      'expectedVersion': expectedVersion,
    });
    return RuleMutationResponse.fromJson(json);
  }

  Future<RuleMutationResponse> submitOffer({
    required String ruleId,
    required int amount,
    required String reason,
    required int expectedVersion,
  }) async {
    final json = await _api.postWrite('/api/rules/$ruleId/offers', {
      'amount': amount,
      'reason': reason,
      'expectedVersion': expectedVersion,
    });
    return RuleMutationResponse.fromJson(json);
  }

  Future<RuleMutationResponse> resolveOffer({
    required String offerId,
    required bool accept,
    required int expectedVersion,
  }) async {
    final action = accept ? 'accept' : 'decline';
    final json = await _api.postWrite('/api/rule-offers/$offerId/$action', {
      'expectedVersion': expectedVersion,
    });
    return RuleMutationResponse.fromJson(json);
  }

  Future<RuleMutationResponse> learnViolation(
    String violationId,
    int expectedVersion,
  ) async {
    final json = await _api.postWrite('/api/rule-violations/$violationId/learn', {
      'expectedVersion': expectedVersion,
    });
    return RuleMutationResponse.fromJson(json);
  }

  Future<RuleMutationResponse> payViolation(
    String violationId,
    int expectedVersion,
  ) async {
    final json = await _api.postWrite('/api/rule-violations/$violationId/pay', {
      'expectedVersion': expectedVersion,
    });
    return RuleMutationResponse.fromJson(json);
  }
}

final ruleRepositoryProvider = Provider<RuleRepository>(
  (ref) => RuleRepository(ref.watch(apiClientProvider)),
);
