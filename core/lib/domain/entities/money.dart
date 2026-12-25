import 'package:meta/meta.dart';

/// An exact amount in one currency. Never a floating-point number, so that
/// totals come out to the cent.
@immutable
final class Money {
  const Money._(this._units, this._decimals, this.currency);

  /// Reads a decimal amount such as `45.00`; `null` when it is not one.
  static Money? tryParse(String amount, String currency) {
    final RegExpMatch? m = RegExp(r'^(\d+)(?:\.(\d+))?$').firstMatch(amount);
    if (m == null) return null;
    final String decimals = m.group(2) ?? '';
    return Money._(
      BigInt.parse('${m.group(1)}$decimals'),
      decimals.length,
      currency,
    );
  }

  /// Reads an amount that came as a number, which has lost its last zeros, and
  /// shows at least two decimals. `null` when it is not an amount.
  static Money? fromNumber(num amount, String currency) {
    final Money? exact = tryParse(
      '$amount'.replaceFirst(RegExp(r'\.0$'), ''),
      currency,
    );
    return exact == null || exact._decimals >= 2
        ? exact
        : Money._(exact._unitsWith(2), 2, currency);
  }

  /// The amount without its decimal point.
  final BigInt _units;
  final int _decimals;
  final String currency;

  /// The amount as text, with the decimals it was given.
  String get amount {
    if (_decimals == 0) return '$_units';
    final String digits = '$_units'.padLeft(_decimals + 1, '0');
    final int point = digits.length - _decimals;
    return '${digits.substring(0, point)}.${digits.substring(point)}';
  }

  Money times(int count) =>
      Money._(_units * BigInt.from(count), _decimals, currency);

  /// Throws an [ArgumentError] for another currency.
  Money operator +(Money other) {
    if (other.currency != currency) {
      throw ArgumentError.value(other.currency, 'currency', 'is not $currency');
    }
    final int decimals = _decimals > other._decimals
        ? _decimals
        : other._decimals;
    return Money._(
      _unitsWith(decimals) + other._unitsWith(decimals),
      decimals,
      currency,
    );
  }

  BigInt _unitsWith(int decimals) =>
      _units * BigInt.from(10).pow(decimals - _decimals);

  @override
  String toString() => 'Money($currency $amount)';
}
