import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

class RecordedRequest {
  RecordedRequest({
    required this.method,
    required this.path,
    required this.query,
    required this.body,
    required this.idempotencyKey,
    required this.authorization,
  });

  final String method;
  final String path;
  final Map<String, dynamic> query;
  final Map<String, dynamic>? body;
  final String? idempotencyKey;
  final String? authorization;
}

class StubResponse {
  const StubResponse(this.status, this.body);

  factory StubResponse.ok(Object body) => StubResponse(200, body);

  factory StubResponse.error(
    int status,
    String code,
    String message, {
    Map<String, dynamic>? details,
  }) {
    return StubResponse(status, {
      'error': {
        'code': code,
        'message': message,
        'details': details,
      },
    });
  }

  final int status;
  final Object? body;
}

typedef RouteHandler = FutureOr<StubResponse> Function(RecordedRequest request);

class StubRouter {
  final Map<String, RouteHandler> _routes = {};

  void on(String method, String path, RouteHandler handler) {
    _routes['${method.toUpperCase()} $path'] = handler;
  }

  Future<StubResponse> handle(RecordedRequest request) async {
    final handler = _routes['${request.method.toUpperCase()} ${request.path}'];
    if (handler == null) {
      return StubResponse.error(
        404,
        'NOT_FOUND',
        '未配置桩路由: ${request.method} ${request.path}',
      );
    }
    return await handler(request);
  }
}

class FakeApi implements HttpClientAdapter {
  FakeApi(this._router);

  final StubRouter _router;
  final List<RecordedRequest> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    Map<String, dynamic>? body;
    if (requestStream != null) {
      final chunks = <int>[];
      await for (final chunk in requestStream) {
        chunks.addAll(chunk);
      }
      if (chunks.isNotEmpty) {
        final decoded = jsonDecode(utf8.decode(chunks));
        if (decoded is Map) {
          body = Map<String, dynamic>.from(decoded);
        }
      }
    }
    if (body == null && options.data is Map) {
      body = Map<String, dynamic>.from(options.data as Map);
    }

    final request = RecordedRequest(
      method: options.method,
      path: options.uri.path,
      query: Map<String, dynamic>.from(options.uri.queryParameters),
      body: body,
      idempotencyKey: _header(options, 'Idempotency-Key'),
      authorization: _header(options, 'Authorization'),
    );
    requests.add(request);
    final result = await _router.handle(request);
    return ResponseBody.fromString(
      jsonEncode(result.body ?? <String, dynamic>{}),
      result.status,
      headers: {
        Headers.contentTypeHeader: ['application/json; charset=utf-8'],
      },
    );
  }

  String? _header(RequestOptions options, String name) {
    final lower = name.toLowerCase();
    for (final entry in options.headers.entries) {
      if (entry.key.toLowerCase() == lower) {
        return entry.value?.toString();
      }
    }
    return null;
  }

  @override
  void close({bool force = false}) {}
}