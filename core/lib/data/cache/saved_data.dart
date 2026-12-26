import 'dart:async';

import '../../domain/entities/order.dart';
import '../../domain/entities/product.dart';
import '../../infrastructure/observability/reporter.dart';

/// Keeps products and orders on the phone, apart for each owner, which is the
/// id of a customer.
abstract interface class SavedDataStore {
  /// By name.
  Future<List<Product>> products(String owner);

  /// Adds [products], or replaces their older state.
  Future<void> saveProducts(String owner, List<Product> products);

  Future<void> forgetProduct(String owner, String id);

  /// Newest first.
  Future<List<Order>> orders(String owner);

  /// Adds [orders], or replaces their older state.
  Future<void> saveOrders(String owner, List<Order> orders);

  Future<void> forgetOrder(String owner, String id);

  /// Deletes the data of every owner.
  Future<void> clear();
}

/// For clients that keep nothing on the device, such as the web.
final class NoSavedData implements SavedDataStore {
  const NoSavedData();

  @override
  Future<List<Product>> products(String owner) async => const <Product>[];

  @override
  Future<void> saveProducts(String owner, List<Product> products) async {}

  @override
  Future<void> forgetProduct(String owner, String id) async {}

  @override
  Future<List<Order>> orders(String owner) async => const <Order>[];

  @override
  Future<void> saveOrders(String owner, List<Order> orders) async {}

  @override
  Future<void> forgetOrder(String owner, String id) async {}

  @override
  Future<void> clear() async {}
}

/// The saved data of whoever is logged in.
///
/// It is an extra: when the store fails, nothing is saved or found, and the
/// app goes on. Calls run one after the other, so that nothing is written
/// after a [clear] that was asked for later. Nobody waits long for a store that
/// does not answer.
final class SavedData {
  SavedData(
    SavedDataStore store, {
    required String? Function() owner,
    Reporter reporter = const ConsoleReporter(),
  }) : _store = store,
       _owner = owner,
       _reporter = reporter;

  static const Duration _patience = Duration(seconds: 3);

  final SavedDataStore _store;
  final String? Function() _owner;
  final Reporter _reporter;

  Future<void> _last = Future<void>.value();
  bool _reported = false;

  Future<List<Product>> products() => _read(_store.products);

  Future<void> saveProducts(List<Product> products) =>
      _write((String owner) => _store.saveProducts(owner, products));

  Future<void> forgetProduct(String id) =>
      _write((String owner) => _store.forgetProduct(owner, id));

  Future<List<Order>> orders() => _read(_store.orders);

  Future<void> saveOrders(List<Order> orders) =>
      _write((String owner) => _store.saveOrders(owner, orders));

  Future<void> forgetOrder(String id) =>
      _write((String owner) => _store.forgetOrder(owner, id));

  Future<void> clear() => _enqueue(_store.clear, orElse: null);

  Future<List<T>> _read<T>(Future<List<T>> Function(String owner) read) async {
    final String? owner = _owner();
    if (owner == null) return <T>[];
    final List<T> found = await _enqueue(() => read(owner), orElse: <T>[]);
    // Another customer may have logged in meanwhile.
    return _owner() == owner ? found : <T>[];
  }

  Future<void> _write(Future<void> Function(String owner) write) {
    final String? owner = _owner();
    return owner == null
        ? Future<void>.value()
        : _enqueue(() => write(owner), orElse: null);
  }

  Future<T> _enqueue<T>(Future<T> Function() call, {required T orElse}) {
    final Future<T> result = _last.then((_) async {
      try {
        return await call();
      } on Object catch (error, stackTrace) {
        _report(error, stackTrace);
        return orElse;
      }
    });
    // Not the timeout: the call may still write.
    _last = result;
    return result.timeout(
      _patience,
      onTimeout: () {
        _report(
          TimeoutException('The saved data does not answer', _patience),
          StackTrace.current,
        );
        return orElse;
      },
    );
  }

  /// The next calls most likely fail for the same reason.
  void _report(Object error, StackTrace stackTrace) {
    if (!_reported) _reporter.recordError(error, stackTrace: stackTrace);
    _reported = true;
  }
}
