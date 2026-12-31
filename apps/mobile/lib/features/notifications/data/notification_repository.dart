import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/dio_client.dart';
import 'notification_models.dart';

class NotificationRepository {
  NotificationRepository(this._api);

  final ApiClient _api;

  Future<NotificationListResponse> list() async {
    final json = await _api.getJson('/api/notifications');
    return NotificationListResponse.fromJson(json);
  }

  Future<NotificationReadResponse> markRead(String id) async {
    final json = await _api.postJson('/api/notifications/$id/read');
    return NotificationReadResponse.fromJson(json);
  }
}

final notificationRepositoryProvider = Provider<NotificationRepository>(
  (ref) => NotificationRepository(ref.watch(apiClientProvider)),
);