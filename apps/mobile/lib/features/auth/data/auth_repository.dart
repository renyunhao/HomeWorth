import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/dio_client.dart';
import 'auth_models.dart';

class AuthRepository {
  AuthRepository(this._api);

  final ApiClient _api;

  Future<SmsSendResponse> sendSms(String phone) async {
    final json = await _api.postJson('/api/auth/sms/send', {'phone': phone});
    return SmsSendResponse.fromJson(json);
  }

  Future<AuthResponse> login({
    required String phone,
    required String code,
  }) async {
    final json = await _api.postJson(
      '/api/auth/login',
      {'phone': phone, 'code': code},
    );
    return AuthResponse.fromJson(json);
  }

  Future<AuthResponse> refresh(String refreshToken) async {
    final json = await _api.postJson(
      '/api/auth/refresh',
      {'refreshToken': refreshToken},
    );
    return AuthResponse.fromJson(json);
  }

  Future<void> logout(String refreshToken) async {
    await _api.postJson('/api/auth/logout', {'refreshToken': refreshToken});
  }
}

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(ref.watch(apiClientProvider)),
);