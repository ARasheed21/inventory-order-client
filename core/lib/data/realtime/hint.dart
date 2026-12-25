import 'dart:convert';

import '../../domain/failures.dart';
import '../../domain/repositories/order_feed.dart';

/// Thrown/returned when a payload does not satisfy the AsyncAPI contract.
final class MalformedHintException implements Exception {
  const MalformedHintException(this.detail);

  final String detail;

  @override
  String toString() => 'MalformedHintException: $detail';
}

/// Decodes STOMP message bodies into [OrderHint]s.
OrderHint decodeHint(String body) {
  dynamic decoded;
  try {
    decoded = jsonDecode(body);
  } on FormatException catch (e) {
    throw MalformedHintException('payload is not valid JSON: ${e.message}');
  }
  if (decoded is! Map<String, dynamic>) {
    throw const MalformedHintException('payload is not a JSON object');
  }
  final Object? orderId = decoded['orderId'];
  if (orderId is! String || orderId.isEmpty) {
    throw const MalformedHintException('missing required field "orderId"');
  }
  final Object? status = decoded['status'];
  if (status is! String) {
    throw const MalformedHintException('missing required field "status"');
  }
  final OrderEvent? parsed = OrderEvent.values
      .where((OrderEvent event) => event.wireName == status)
      .firstOrNull;
  if (parsed == null) {
    throw MalformedHintException('unknown status "$status"');
  }
  final Object? reason = decoded['reason'];
  return OrderHint(
    orderId: orderId,
    event: parsed,
    reason: reason is String ? reason : null,
  );
}

/// Failure taxonomy helper so realtime consumers surface friendly errors.
Failure describeMalformation(MalformedHintException e) =>
    UnknownFailure(message: 'Ignored malformed notification (${e.detail}).');
