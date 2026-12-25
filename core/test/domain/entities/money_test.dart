import 'package:core/core.dart';
import 'package:test/test.dart';

void main() {
  Money usd(String amount) => Money.tryParse(amount, 'USD')!;

  test('multiplies and adds without rounding errors', () {
    expect(usd('0.10').times(3).amount, '0.30');
    expect((usd('0.10') + usd('0.20')).amount, '0.30');
    expect(usd('19.99').times(100).amount, '1999.00');
  });

  test('keeps amounts that a double cannot hold', () {
    expect(usd('90071992547409.93').times(1000).amount, '90071992547409930.00');
  });

  test('adds amounts with a different number of decimals', () {
    expect((usd('5') + usd('0.255')).amount, '5.255');
    expect((usd('1.5') + usd('1.25')).amount, '2.75');
  });

  test('shows the amount as it was given', () {
    for (final String amount in <String>['45.00', '7', '0.05', '1000.5']) {
      expect(usd(amount).amount, amount);
    }
  });

  test('does not guess at text that is not an amount', () {
    for (final String amount in <String>['', 'abc', '1,50', '1.', '.5', '-1']) {
      expect(Money.tryParse(amount, 'USD'), isNull, reason: amount);
    }
  });

  test('refuses to add two currencies', () {
    expect(
      () => usd('1.00') + Money.tryParse('1.00', 'EUR')!,
      throwsArgumentError,
    );
  });
}
