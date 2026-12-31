import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/dio_client.dart';
import 'pat_models.dart';

class PatRepository {
  PatRepository(this._api);

  final ApiClient _api;

  Future<PatListResponse> list() async {
    final json = await _api.getJson('/api/personal-access-tokens');
    return PatListResponse.fromJson(json);
  }

  Future<PatCreateResponse> create(String name) async {
    final json = await _api.postJson(
      '/api/personal-access-tokens',
      {'name': name},
    );
    return PatCreateResponse.fromJson(json);
  }

  Future<void> revoke(String id) async {
    await _api.deleteJson('/api/personal-access-tokens/$id');
  }
}

final patRepositoryProvider = Provider<PatRepository>(
  (ref) => PatRepository(ref.watch(apiClientProvider)),
);

final patListProvider = FutureProvider.autoDispose<PatListResponse>(
  (ref) => ref.watch(patRepositoryProvider).list(),
);