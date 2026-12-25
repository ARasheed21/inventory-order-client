import 'package:core/core.dart';
import 'package:test/test.dart';

void main() {
  Map<String, String> errors({
    String street = 'Tahrir Street 1',
    String city = 'Cairo',
    String state = '',
    String postalCode = '',
    String country = 'EG',
  }) => Address.validate(
    street: street,
    city: city,
    state: state,
    postalCode: postalCode,
    country: country,
  ).fold((ValidationFailure f) => f.fields, (_) => const <String, String>{});

  test('is tidied up', () {
    final Address address = Address.validate(
      street: '  Tahrir Street 1 ',
      city: 'Cai\u0007ro',
      state: '  ',
      postalCode: ' 11511',
      country: 'eg ',
    ).getOrElse((ValidationFailure f) => fail('${f.fields}'));

    expect(address.street, 'Tahrir Street 1');
    expect(address.city, 'Cairo');
    expect(address.state, isNull);
    expect(address.postalCode, '11511');
    expect(address.country, 'EG');
  });

  test('needs a street, a city and a country', () {
    expect(errors(street: ' ', city: '', country: '').keys, <String>[
      'street',
      'city',
      'country',
    ]);
    expect(errors(), isEmpty);
  });

  test('takes a country code only', () {
    for (final String country in <String>['Egypt', 'E', 'E1', 'EGY', 'ÄG']) {
      expect(errors(country: country).keys, <String>['country']);
    }
  });

  test('has fields of at most 255 characters', () {
    final String long = 'x' * 256;
    expect(
      errors(street: long, city: long, state: long, postalCode: long).keys,
      <String>['street', 'city', 'state', 'postalCode'],
    );
    expect(errors(street: 'x' * 255), isEmpty);
  });
}
