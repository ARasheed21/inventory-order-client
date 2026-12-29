import 'package:core/core.dart';
import 'package:test/test.dart';

void main() {
  Map<String, String> errors({
    String recipientName = 'Mona Ali',
    String phone = '01001234567',
    String street = 'Tahrir Street 1',
    String city = 'Cairo',
    String state = '',
    String postalCode = '',
    String country = 'EG',
  }) => Address.validate(
    recipientName: recipientName,
    phone: phone,
    street: street,
    city: city,
    state: state,
    postalCode: postalCode,
    country: country,
  ).fold((ValidationFailure f) => f.fields, (_) => const <String, String>{});

  test('is tidied up', () {
    final Address address = Address.validate(
      recipientName: ' Mona Ali ',
      phone: ' +20 (100) 123-4567',
      street: '  Tahrir Street 1 ',
      city: 'Cai\u0007ro',
      state: '  ',
      postalCode: ' 11511',
      country: 'eg ',
    ).getOrElse((ValidationFailure f) => fail('${f.fields}'));

    expect(address.recipientName, 'Mona Ali');
    expect(address.phone, '+201001234567');
    expect(address.street, 'Tahrir Street 1');
    expect(address.city, 'Cairo');
    expect(address.state, isNull);
    expect(address.postalCode, '11511');
    expect(address.country, 'EG');
  });

  test('needs a name, a phone number, a street, a city and a country', () {
    expect(
      errors(
        recipientName: ' ',
        phone: ' ',
        street: ' ',
        city: '',
        country: '',
      ).keys,
      <String>['recipientName', 'phone', 'street', 'city', 'country'],
    );
    expect(errors(), isEmpty);
  });

  test('takes a phone number of 8 to 15 digits', () {
    for (final String wrong in <String>[
      '1234567',
      '1234567890123456',
      '0100x123456',
      '0100+1234567',
      '++20100123456',
    ]) {
      expect(errors(phone: wrong), <String, String>{
        'phone': AppStrings.checkout.phoneInvalid,
      }, reason: wrong);
    }
    for (final String right in <String>[
      '12345678',
      '+123456789012345',
      '0100.123.4567',
    ]) {
      expect(errors(phone: right), isEmpty, reason: right);
    }
  });

  test('takes Arabic digits', () {
    for (final String typed in <String>[
      '\u0660\u0661\u0660\u0660 \u0661\u0662\u0663\u0664\u0665\u0666\u0667',
      '\u200E\u06F0\u06F1\u06F0\u06F0\u06F1\u06F2\u06F3\u06F4\u06F5\u06F6\u06F7',
    ]) {
      expect(
        Address.validate(
          recipientName: 'Mona Ali',
          phone: typed,
          street: 'Tahrir 1',
          city: 'Cairo',
          country: 'EG',
        ).toNullable()?.phone,
        '01001234567',
      );
    }
  });

  test('takes a name of at most 100 characters', () {
    expect(errors(recipientName: 'x' * 100), isEmpty);
    expect(errors(recipientName: 'x' * 101), <String, String>{
      'recipientName': AppStrings.checkout.nameTooLong,
    });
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
