import 'package:test/test.dart';

import 'package:core/core.dart';

/// FR-007 / contracts/ws/asyncapi-ws.md payload table.
void main() {
  group('decodeHint', () {
    test('decodes every documented status value', () {
      const Map<String, OrderEvent> statuses = {
        'PAID': OrderEvent.paid,
        'SHIPPED': OrderEvent.shipped,
        'DELIVERED': OrderEvent.delivered,
        'RESERVATION_EXPIRED': OrderEvent.reservationExpired,
        'PAYMENT_FAILED': OrderEvent.paymentFailed,
        'USER_UPDATE': OrderEvent.userUpdate,
        'CANCELLED': OrderEvent.cancelled,
        'TEST_UPDATE': OrderEvent.testUpdate,
      };
      statuses.forEach((String wire, OrderEvent expected) {
        final OrderHint hint = decodeHint('{"orderId":"o1","status":"$wire"}');
        expect(hint.event, expected);
        expect(hint.orderId, 'o1');
      });
    });

    test('extracts reason for PAYMENT_FAILED pushes', () {
      final OrderHint hint = decodeHint(
        '{"orderId":"3f2a","status":"PAYMENT_FAILED","reason":"Reservation expired"}',
      );
      expect(hint.reason, 'Reservation expired');
    });

    test('rejects payloads missing orderId', () {
      expect(
        () => decodeHint('{"status":"PAID"}'),
        throwsA(isA<MalformedHintException>()),
      );
    });

    test('rejects unknown status values', () {
      expect(
        () => decodeHint('{"orderId":"1","status":"TELEPORTED"}'),
        throwsA(isA<MalformedHintException>()),
      );
    });

    test('rejects non-JSON bodies', () {
      expect(
        () => decodeHint('<xml/>'),
        throwsA(isA<MalformedHintException>()),
      );
    });
  });
}
