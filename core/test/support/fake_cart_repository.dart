import 'dart:async';

import 'package:core/core.dart';
import 'package:fpdart/fpdart.dart';

/// A cart in memory that behaves like the server's.
final class FakeCartRepository implements CartRepository {
  /// Item ids are `i-` and the number of the product.
  List<CartItem> stored = <CartItem>[];

  /// Every request, such as `set i-1 3`.
  final List<String> calls = <String>[];

  /// While set, requests are refused with this and change nothing.
  Failure? refusal;

  /// While set, only changes are refused.
  Failure? changeRefusal;

  /// While set, changes are made, but their reply does not arrive.
  bool losesReplies = false;

  /// Like [losesReplies], and the connection is gone after the change.
  bool losesConnection = false;

  Completer<void>? _gate;

  /// Requests from now on wait until [release].
  void hold() => _gate = Completer<void>();

  Future<void> release() async {
    _gate?.complete();
    _gate = null;
    await Future<void>.delayed(Duration.zero);
  }

  void put(int n, int quantity) {
    final CartItem item = CartItem(
      id: 'i-$n',
      productId: 'p-$n',
      quantity: quantity,
    );
    stored = <CartItem>[
      for (final CartItem i in stored)
        if (i.id != item.id) i,
      item,
    ];
  }

  Future<Either<Failure, T>> _answer<T>(String call, T Function() act) async {
    calls.add(call);
    await _gate?.future;
    if (refusal case final Failure failure) return Left(failure);
    final bool isChange = call != 'list';
    if (changeRefusal case final Failure failure when isChange) {
      return Left(failure);
    }
    final T value = act();
    if (losesConnection && isChange) refusal = const NetworkFailure();
    return (losesReplies || losesConnection) && isChange
        ? const Left(NetworkFailure())
        : Right(value);
  }

  CartItem _find(String id) => stored.firstWhere((CartItem i) => i.id == id);

  @override
  Future<Either<Failure, List<CartItem>>> items() =>
      _answer('list', () => List<CartItem>.of(stored));

  @override
  Future<Either<Failure, CartItem>> add(String productId, int quantity) =>
      _answer('add $productId $quantity', () {
        final int n = int.parse(productId.substring(2));
        final int before = stored
            .where((CartItem i) => i.productId == productId)
            .fold(0, (int sum, CartItem i) => sum + i.quantity);
        put(n, before + quantity);
        return _find('i-$n');
      });

  @override
  Future<Either<Failure, CartItem>> setQuantity(String itemId, int quantity) =>
      _answer('set $itemId $quantity', () {
        put(int.parse(itemId.substring(2)), quantity);
        return _find(itemId);
      });

  @override
  Future<Either<Failure, void>> remove(String itemId) => _answer(
    'remove $itemId',
    () => stored = <CartItem>[
      for (final CartItem i in stored)
        if (i.id != itemId) i,
    ],
  );
}
