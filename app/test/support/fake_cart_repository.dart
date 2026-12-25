import 'dart:async';

import 'package:core/core.dart';
import 'package:fpdart/fpdart.dart';

/// A cart in memory that behaves like the server's. The item of product
/// `p-1` is `i-1`.
final class FakeCartRepository implements CartRepository {
  /// Units by product number.
  final Map<int, int> units = <int, int>{};

  /// While set, every request is refused with this.
  Failure? refusal;

  /// While set, only changes are refused.
  Failure? changeRefusal;

  /// While set, changes wait for it.
  Completer<void>? gate;

  int loads = 0;

  static int _number(String id) => int.parse(id.substring(2));

  CartItem _item(int n) =>
      CartItem(id: 'i-$n', productId: 'p-$n', quantity: units[n]!);

  Future<Either<Failure, T>> _change<T>(T Function() act) async {
    await gate?.future;
    final Failure? failure = refusal ?? changeRefusal;
    return failure == null ? Right(act()) : Left(failure);
  }

  @override
  Future<Either<Failure, List<CartItem>>> items() async {
    loads++;
    final Failure? failure = refusal;
    return failure == null
        ? Right(units.keys.map(_item).toList())
        : Left(failure);
  }

  @override
  Future<Either<Failure, CartItem>> add(String productId, int quantity) =>
      _change(() {
        final int n = _number(productId);
        units[n] = (units[n] ?? 0) + quantity;
        return _item(n);
      });

  @override
  Future<Either<Failure, CartItem>> setQuantity(String itemId, int quantity) =>
      _change(() {
        units[_number(itemId)] = quantity;
        return _item(_number(itemId));
      });

  @override
  Future<Either<Failure, void>> remove(String itemId) =>
      _change(() => units.remove(_number(itemId)));
}
