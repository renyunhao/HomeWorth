import 'package:dio/dio.dart';

import '../utils/ids.dart';
import 'app_failure.dart';

Map<String, dynamic> decodeJsonMap(dynamic data) {
  if (data is Map<String, dynamic>) {
    return data;
  }
  if (data is Map) {
    return Map<String, dynamic>.from(data);
  }
  throw const UnknownFailure(message: '服务端返回了无法识别的数据格式');
}

class ApiClient {
  ApiClient(this._dio);

  final Dio _dio;

  Future<Map<String, dynamic>> getJson(
    String path, {
    Map<String, dynamic>? query,
  }) {
    return runApi(() async {
      final response = await _dio.get<dynamic>(path, queryParameters: query);
      return decodeJsonMap(response.data);
    });
  }

  /// 不需要幂等键的普通 POST（如短信验证码、标记已读、创建令牌）。
  Future<Map<String, dynamic>> postJson(String path, [Object? body]) {
    return runApi(() async {
      final response = await _dio.post<dynamic>(path, data: body);
      return decodeJsonMap(response.data);
    });
  }

  Future<Map<String, dynamic>> deleteJson(String path) {
    return runApi(() async {
      final response = await _dio.delete<dynamic>(path);
      return decodeJsonMap(response.data);
    });
  }

  Future<Map<String, dynamic>> postWrite(String path, [Object? body]) {
    final key = newIdempotencyKey();
    return _sendWrite(
      () => _dio.post<dynamic>(
        path,
        data: body,
        options: Options(headers: {'Idempotency-Key': key}),
      ),
    );
  }

  Future<Map<String, dynamic>> patchWrite(String path, [Object? body]) {
    final key = newIdempotencyKey();
    return _sendWrite(
      () => _dio.patch<dynamic>(
        path,
        data: body,
        options: Options(headers: {'Idempotency-Key': key}),
      ),
    );
  }

  Future<Map<String, dynamic>> deleteWrite(String path) {
    final key = newIdempotencyKey();
    return _sendWrite(
      () => _dio.delete<dynamic>(
        path,
        options: Options(headers: {'Idempotency-Key': key}),
      ),
    );
  }

  /// 网络超时/断连时用同一个 Idempotency-Key 重试一次，避免重复扣款；
  /// 业务失败不重试，直接抛出。
  Future<Map<String, dynamic>> _sendWrite(
    Future<Response<dynamic>> Function() send,
  ) async {
    for (var attempt = 0; ; attempt++) {
      try {
        final response = await send();
        return decodeJsonMap(response.data);
      } on DioException catch (error) {
        if (attempt == 0 && isRetryableNetworkError(error)) {
          continue;
        }
        throw mapDioException(error);
      }
    }
  }
}