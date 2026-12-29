import 'package:fpdart/fpdart.dart';
import 'package:meta/meta.dart';

import '../../constants/strings.dart';
import '../failures.dart';

/// Where an order is delivered.
@immutable
final class Address {
  const Address({
    required this.street,
    required this.city,
    required this.country,
    this.recipientName,
    this.phone,
    this.state,
    this.postalCode,
  });

  /// Who receives the order. Older orders have neither name nor phone.
  final String? recipientName;

  /// Digits only, with an optional + in front.
  final String? phone;
  final String street;
  final String city;
  final String? state;
  final String? postalCode;

  /// Two capital letters, such as `EG`.
  final String country;

  static const int _maxLength = 255;
  static const int _maxNameLength = 100;

  /// Tidies up what the customer typed and checks it with the rules of the
  /// contract. The failure names each wrong field like the server does.
  static Either<ValidationFailure, Address> validate({
    required String recipientName,
    required String phone,
    required String street,
    required String city,
    required String country,
    String state = '',
    String postalCode = '',
  }) {
    final Map<String, String> fields = <String, String>{
      'recipientName': _tidy(recipientName),
      'phone': _tidyPhone(phone),
      'street': _tidy(street),
      'city': _tidy(city),
      'state': _tidy(state),
      'postalCode': _tidy(postalCode),
      'country': _tidy(country).toUpperCase(),
    };
    final Map<String, String> errors = <String, String>{
      for (final MapEntry<String, String>(:String key, :String value)
          in fields.entries)
        if (_error(key, value) case final String error) key: error,
    };
    if (errors.isNotEmpty) return Left(ValidationFailure(fields: errors));
    String? optional(String name) =>
        fields[name]!.isEmpty ? null : fields[name];
    return Right(
      Address(
        recipientName: fields['recipientName'],
        phone: fields['phone'],
        street: fields['street']!,
        city: fields['city']!,
        state: optional('state'),
        postalCode: optional('postalCode'),
        country: fields['country']!,
      ),
    );
  }

  static String? _error(String field, String value) {
    if (field == 'country') {
      return RegExp(r'^[A-Z]{2}$').hasMatch(value)
          ? null
          : AppStrings.checkout.countryInvalid;
    }
    if (value.isEmpty && field != 'state' && field != 'postalCode') {
      return AppStrings.checkout.required;
    }
    if (field == 'phone') {
      return RegExp(r'^\+?[0-9]{8,15}$').hasMatch(value)
          ? null
          : AppStrings.checkout.phoneInvalid;
    }
    if (field == 'recipientName') {
      return value.length > _maxNameLength
          ? AppStrings.checkout.nameTooLong
          : null;
    }
    return value.length > _maxLength ? AppStrings.checkout.tooLong : null;
  }

  /// Takes a number the way people write it: with spaces, hyphens, dots and
  /// brackets, and with Arabic digits.
  static String _tidyPhone(String text) => _tidy(text)
      // Also the invisible marks that come along when a number is copied.
      .replaceAll(
        RegExp(r'[\s().\-\u2010-\u2015\u200E\u200F\u202A-\u202E]'),
        '',
      )
      .replaceAllMapped(
        RegExp('[\u0660-\u0669\u06F0-\u06F9]'),
        // The last four bits of both kinds of Arabic digits are their value.
        (Match digit) => '${digit[0]!.codeUnitAt(0) & 0xF}',
      );

  static String _tidy(String text) =>
      text.replaceAll(RegExp(r'[\x00-\x1F\x7F]'), '').trim();
}
