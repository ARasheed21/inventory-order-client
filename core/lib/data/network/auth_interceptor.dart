import 'dart:async';

import 'package:dio/dio.dart';

/// Signs requests with the access token and, after a 401, renews the token
/// and repeats the request once.
///
/// Renewals are shared by the caller of [AuthInterceptor.new]: requests that
/// expire together, also on different [Dio] instances, wait for one refresh.
/// A plain [Interceptor] on purpose: a `QueuedInterceptor` would wait for
/// itself when the refresh or the repeated request fails on the same [Dio].
final class AuthInterceptor extends Interceptor {
  AuthInterceptor({
    required Dio dio,
    required String? Function() getAccessToken,
    required Future<String?> Function() renewAccessToken,
  }) : _dio = dio,
       _getAccessToken = getAccessToken,
       _renewAccessToken = renewAccessToken;

  final Dio _dio;
  final String? Function() _getAccessToken;
  final Future<String?> Function() _renewAccessToken;

  static const String _header = 'Authorization';
  static const String _repeated = 'auth.repeated';

  /// Operations the contract marks with `security: []`.
  static const Set<String> _publicPaths = <String>{
    '/auth/login',
    '/auth/register',
    '/auth/refresh',
    '/auth/logout',
  };

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final String? token = _getAccessToken();
    if (token != null &&
        !_publicPaths.contains(options.path) &&
        !options.headers.containsKey(_header)) {
      options.headers[_header] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final RequestOptions request = err.requestOptions;
    if (err.response?.statusCode != 401 ||
        _publicPaths.contains(request.path) ||
        request.extra[_repeated] == true) {
      return handler.next(err);
    }
    try {
      final String? current = _getAccessToken();
      // Another request may have renewed the token while this one was away.
      final bool alreadyRenewed =
          current != null && request.headers[_header] != 'Bearer $current';
      final String? token = alreadyRenewed
          ? current
          : await _renewAccessToken();
      if (token == null) return handler.next(err);
      request.extra[_repeated] = true;
      request.headers[_header] = 'Bearer $token';
      handler.resolve(await _dio.fetch<dynamic>(request));
    } on DioException catch (e) {
      handler.next(e);
    }
  }
}
