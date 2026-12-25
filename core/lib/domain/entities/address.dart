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
    this.state,
    this.postalCode,
  });

  final String street;
  final String city;
  final String? state;
  final String? postalCode;

  /// Two capital letters, such as `EG`.
  final String country;

  static const int _maxLength = 255;

  /// Tidies up what the customer typed and checks it with the rules of the
  /// contract. The failure names each wrong field like the server does.
  static Either<ValidationFailure, Address> validate({
    required String street,
    required String city,
    required String country,
    String state = '',
    String postalCode = '',
  }) {
    final Map<String, String> fields = <String, String>{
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
    if (value.isEmpty && (field == 'street' || field == 'city')) {
      return AppStrings.checkout.required;
    }
    return value.length > _maxLength ? AppStrings.checkout.tooLong : null;
  }

  static String _tidy(String text) =>
      text.replaceAll(RegExp(r'[\x00-\x1F\x7F]'), '').trim();
}
