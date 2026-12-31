import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/dio_client.dart';
import 'household_models.dart';

class HouseholdRepository {
  HouseholdRepository(this._api);

  final ApiClient _api;

  Future<HouseholdResponse> create(String name) async {
    final json = await _api.postWrite('/api/households', {'name': name});
    return HouseholdResponse.fromJson(json);
  }

  Future<HouseholdResponse> join(String inviteCode) async {
    final json = await _api.postWrite(
      '/api/households/join',
      {'inviteCode': inviteCode},
    );
    return HouseholdResponse.fromJson(json);
  }
}

final householdRepositoryProvider = Provider<HouseholdRepository>(
  (ref) => HouseholdRepository(ref.watch(apiClientProvider)),
);