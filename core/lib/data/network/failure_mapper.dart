import 'package:dio/dio.dart';

import '../../domain/failures.dart';

/// Maps transport-layer failures to the domain [Failure] taxonomy (FR-008,
/// Constitution IV). Raw exceptions never cross the repository boundary.
Failure mapDioError(Object error, {StackTrace? stackTrace}) {
  if (error is DioException) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.connectionError:
        return const NetworkFailure();
      case DioExceptionType.badResponse:
        return _mapResponse(error);
      case DioExceptionType.cancel:
        return const UnknownFailure(message: 'The request was cancelled.');
      case DioExceptionType.badCertificate:
        return const NetworkFailure(message: 'Secure connection failed.');
      case DioExceptionType.transformTimeout:
        return const NetworkFailure();
      case DioExceptionType.unknown:
        // With a response, the answer arrived but could not be read.
        return error.response == null
            ? const NetworkFailure()
            : const ServerFailure();
    }
  }
  return const UnknownFailure();
}

Failure _mapResponse(DioException error) {
  final int? status = error.response?.statusCode;
  if (status == 400) {
    return _mapValidation(error.response);
  }
  if (status == 401) {
    return const AuthenticationFailure();
  }
  if (status == 403) {
    return const AuthorizationFailure();
  }
  if (status == 404) {
    return const NotFoundFailure();
  }
  if (status == 409) {
    return ConflictFailure(message: _extractMessage(error.response));
  }
  if (status == 429) {
    return RateLimitedFailure(retryAfter: _parseRetryAfter(error.response));
  }
  if (status != null && status >= 500) {
    return const ServerFailure();
  }
  if (status != null && status >= 400) {
    return _mapValidation(error.response);
  }
  return const ServerFailure();
}

Duration? _parseRetryAfter(Response<dynamic>? response) {
  final Map<String, List<String>> headers = response?.headers.map ?? const {};
  String? raw;
  for (final entry in headers.entries) {
    if (entry.key.toLowerCase() == 'retry-after' && entry.value.isNotEmpty) {
      raw = entry.value.first;
      break;
    }
  }
  if (raw == null) return const Duration(seconds: 60);
  final String value = raw.trim();
  final int? seconds = int.tryParse(value);
  final Duration? wait = seconds != null
      ? Duration(seconds: seconds)
      : _parseHttpDate(value)?.difference(DateTime.now().toUtc());
  if (wait == null) return const Duration(seconds: 60);
  return wait.inSeconds < 1 ? const Duration(seconds: 1) : wait;
}

/// Reads the date form of HTTP headers, `Wed, 21 Oct 2026 07:28:00 GMT`.
/// `HttpDate` does this too, but lives in `dart:io`, which the web lacks.
DateTime? _parseHttpDate(String value) {
  const List<String> months = <String>[
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  final RegExpMatch? m = RegExp(
    r'^\w{3}, (\d{2}) (\w{3}) (\d{4}) (\d{2}):(\d{2}):(\d{2}) GMT$',
  ).firstMatch(value);
  final int month = months.indexOf(m?.group(2) ?? '') + 1;
  if (m == null || month == 0) return null;
  int part(int group) => int.parse(m.group(group)!);
  return DateTime.utc(part(3), month, part(1), part(4), part(5), part(6));
}

ValidationFailure _mapValidation(Response<dynamic>? response) {
  final dynamic data = response?.data;
  final dynamic errors = data is Map<String, dynamic>
      ? data['errors'] ?? data['fieldErrors']
      : null;
  return ValidationFailure(
    fields: errors is Map<String, dynamic>
        ? errors.map((String k, dynamic v) => MapEntry(k, v.toString()))
        : const <String, String>{},
    serverMessage: _extractMessage(response),
  );
}

String? _extractMessage(Response<dynamic>? response) {
  final dynamic data = response?.data;
  final dynamic message = data is Map<String, dynamic> ? data['message'] : null;
  return message is String && message.trim().isNotEmpty ? message : null;
}
