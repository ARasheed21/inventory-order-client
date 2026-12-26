import 'package:core/domain/entities/order_message.dart';
import 'package:test/test.dart';

void main() {
  test('names the order, whatever the type is', () {
    for (final String type in <String>['ORDER_SHIPPED', 'SOMETHING_NEW']) {
      expect(
        OrderMessage.tryParse(<String, String>{
          'type': type,
          'orderId': 'o-1',
        })?.orderId,
        'o-1',
      );
    }
  });

  test('is nothing without a usable order', () {
    for (final Map<String, String> data in <Map<String, String>>[
      const <String, String>{},
      const <String, String>{'orderId': ' '},
      <String, String>{'orderId': 'x' * 256},
    ]) {
      expect(OrderMessage.tryParse(data), isNull, reason: '$data');
    }
  });
}
