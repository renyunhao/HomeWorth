import 'package:dio/dio.dart';

/// 统一的失败模型：所有网络层与业务层错误最终都映射到这里，UI 只处理 AppFailure。
sealed class AppFailure implements Exception {
  const AppFailure(
    this.message, {
    this.code,
    this.details,
    this.statusCode,
  });

  final String message;
  final String? code;
  final Map<String, dynamic>? details;
  final int? statusCode;

  int? get availableBalance => (details?['availableBalance'] as num?)?.toInt();

  int? get requiredPrice => (details?['requiredPrice'] as num?)?.toInt();

  @override
  String toString() => 'AppFailure($code, $message)';
}

final class NetworkFailure extends AppFailure {
  const NetworkFailure({
    String message = '网络连接失败，请检查网络后重试',
  }) : super(message);
}

final class UnauthorizedFailure extends AppFailure {
  const UnauthorizedFailure({
    String message = '登录状态已失效，请重新登录',
    String? code = 'UNAUTHORIZED',
    Map<String, dynamic>? details,
    int? statusCode = 401,
  }) : super(message, code: code, details: details, statusCode: statusCode);
}

final class ConflictFailure extends AppFailure {
  const ConflictFailure({
    required String message,
    String? code,
    Map<String, dynamic>? details,
    int? statusCode = 409,
  }) : super(message, code: code, details: details, statusCode: statusCode);
}

final class BusinessFailure extends AppFailure {
  const BusinessFailure({
    required String message,
    String? code,
    Map<String, dynamic>? details,
    int? statusCode,
  }) : super(message, code: code, details: details, statusCode: statusCode);
}

final class UnknownFailure extends AppFailure {
  const UnknownFailure({
    String message = '请求失败，请稍后重试',
  }) : super(message);
}

bool isRetryableNetworkError(DioException error) {
  return switch (error.type) {
    DioExceptionType.connectionTimeout ||
    DioExceptionType.sendTimeout ||
    DioExceptionType.receiveTimeout ||
    DioExceptionType.connectionError =>
      true,
    _ => false,
  };
}

AppFailure mapDioException(DioException error) {
  final wrapped = error.error;
  if (wrapped is AppFailure) {
    return wrapped;
  }
  if (isRetryableNetworkError(error)) {
    return const NetworkFailure();
  }
  if (error.type == DioExceptionType.cancel) {
    return const UnknownFailure(message: '请求已取消');
  }

  final response = error.response;
  if (response == null) {
    return const UnknownFailure();
  }

  final status = response.statusCode ?? 0;
  String? code;
  String message = '请求失败，请稍后重试';
  Map<String, dynamic>? details;

  final data = response.data;
  if (data is Map) {
    final body = data['error'];
    if (body is Map) {
      final rawCode = body['code'];
      final rawMessage = body['message'];
      final rawDetails = body['details'];
      if (rawCode is String && rawCode.isNotEmpty) {
        code = rawCode;
      }
      if (rawMessage is String && rawMessage.isNotEmpty) {
        message = rawMessage;
      }
      if (rawDetails is Map) {
        details = Map<String, dynamic>.from(rawDetails);
      }
    }
  }

  if (status == 401) {
    return UnauthorizedFailure(
      message: message == '请求失败，请稍后重试' ? '登录状态已失效，请重新登录' : message,
      code: code ?? 'UNAUTHORIZED',
      details: details,
      statusCode: status,
    );
  }
  if (status == 409) {
    return ConflictFailure(
      message: message,
      code: code,
      details: details,
      statusCode: status,
    );
  }
  return BusinessFailure(
    message: message,
    code: code,
    details: details,
    statusCode: status,
  );
}

/// 执行一次请求并把 DioException 统一翻译成 AppFailure。
Future<T> runApi<T>(Future<T> Function() action) async {
  try {
    return await action();
  } on DioException catch (error) {
    throw mapDioException(error);
  }
}