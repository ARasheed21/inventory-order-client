import 'dart:convert';

import '../../domain/entities/address.dart';
import '../../domain/entities/money.dart';
import '../../domain/entities/order.dart';

/// Writes an order as text for the database.
String encodeOrder(Order order) => jsonEncode(<String, Object?>{
  'id': order.id,
  'status': order.status.name,
  'lines': <Object?>[
    for (final OrderLine line in order.lines)
      <String, Object?>{
        'productId': line.productId,
        'name': line.name,
        'quantity': line.quantity,
        'unitPrice': _encodeMoney(line.unitPrice),
      },
  ],
  'total': _encodeMoney(order.total),
  'address': switch (order.address) {
    final Address address => <String, Object?>{
      'recipientName': address.recipientName,
      'phone': address.phone,
      'street': address.street,
      'city': address.city,
      'state': address.state,
      'postalCode': address.postalCode,
      'country': address.country,
    },
    null => null,
  },
  'secondsToPay': order.secondsToPay,
  'placedAt': order.placedAt?.toUtc().toIso8601String(),
});

/// Reads what [encodeOrder] wrote; `null` for anything else.
Order? decodeOrder(String text) {
  try {
    if (jsonDecode(text) case {
      'id': final String id,
      'status': final String status,
      'lines': final List<dynamic> lines,
      'total': final Object? total,
      'address': final Object? address,
      'secondsToPay': final int secondsToPay,
      'placedAt': final String? placedAt,
    }) {
      return Order(
        id: id,
        status: OrderStatus.values.byName(status),
        lines: lines.map(_decodeLine).toList(),
        total: _decodeMoney(total),
        address: _decodeAddress(address),
        secondsToPay: secondsToPay,
        placedAt: placedAt == null ? null : DateTime.parse(placedAt),
      );
    }
  } on FormatException {
    return null;
  } on ArgumentError {
    return null;
  }
  return null;
}

Object? _encodeMoney(Money? money) => money == null
    ? null
    : <String, String>{'amount': money.amount, 'currency': money.currency};

Money? _decodeMoney(Object? json) => switch (json) {
  {'amount': final String amount, 'currency': final String currency} =>
    Money.tryParse(amount, currency),
  _ => null,
};

OrderLine _decodeLine(Object? json) => switch (json) {
  {
    'productId': final String productId,
    'name': final String name,
    'quantity': final int quantity,
    'unitPrice': final Object? unitPrice,
  } =>
    OrderLine(
      productId: productId,
      name: name,
      quantity: quantity,
      unitPrice: _decodeMoney(unitPrice),
    ),
  _ => throw const FormatException('Not an order line'),
};

Address? _decodeAddress(Object? json) => switch (json) {
  {
    'street': final String street,
    'city': final String city,
    'state': final String? state,
    'postalCode': final String? postalCode,
    'country': final String country,
  } =>
    Address(
      // Orders saved by older versions of the app have neither.
      recipientName: switch (json['recipientName']) {
        final String name => name,
        _ => null,
      },
      phone: switch (json['phone']) {
        final String phone => phone,
        _ => null,
      },
      street: street,
      city: city,
      state: state,
      postalCode: postalCode,
      country: country,
    ),
  _ => null,
};
