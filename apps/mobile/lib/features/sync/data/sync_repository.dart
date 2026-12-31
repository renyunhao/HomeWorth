import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/dio_client.dart';
import 'sync_models.dart';

class SyncRepository {
  SyncRepository(this._api);

  final ApiClient _api;

  Future<SyncSnapshot> fetchSync() async {
    final json = await _api.getJson('/api/sync');
    return SyncSnapshot.fromJson(json);
  }
}

final syncRepositoryProvider = Provider<SyncRepository>(
  (ref) => SyncRepository(ref.watch(apiClientProvider)),
);