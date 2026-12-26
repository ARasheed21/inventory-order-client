import 'dart:async';

import 'package:core/core.dart';
import 'package:test/test.dart';

import '../../support/fake_time.dart';
import '../../support/saved.dart';

/// Keeps products in memory; each call waits until the test lets it go.
final class _SlowStore implements SavedDataStore {
  final List<String> calls = <String>[];
  Completer<void> gate = Completer<void>()..complete();
  Object? error;
  List<Product> stored = <Product>[];

  Future<T> _do<T>(String call, T Function() result) async {
    calls.add(call);
    await gate.future;
    if (error case final Object error) throw error;
    return result();
  }

  @override
  Future<List<Product>> products(String owner) =>
      _do('products $owner', () => stored);
  @override
  Future<void> saveProducts(String owner, List<Product> products) =>
      _do('save $owner', () => stored = products);
  @override
  Future<void> forgetProduct(String owner, String id) =>
      _do('forget $owner $id', () {});
  @override
  Future<List<Order>> orders(String owner) =>
      _do('orders $owner', () => <Order>[]);
  @override
  Future<void> saveOrders(String owner, List<Order> orders) =>
      _do('saveOrders $owner', () {});
  @override
  Future<void> forgetOrder(String owner, String id) =>
      _do('forgetOrder $owner $id', () {});
  @override
  Future<void> clear() => _do('clear', () => stored = <Product>[]);
}

final class _Reports implements Reporter {
  final List<Object> errors = <Object>[];

  @override
  void log(
    AppLogLevel level,
    String event, {
    Map<String, Object?> context = const {},
  }) {}

  @override
  void recordError(
    Object error, {
    StackTrace? stackTrace,
    Map<String, Object?> context = const {},
  }) => errors.add(error);
}

void main() {
  late _SlowStore store;
  late _Reports reports;
  late SavedData saved;
  String? owner;

  setUp(() {
    store = _SlowStore();
    reports = _Reports();
    owner = 'alice';
    saved = SavedData(store, owner: () => owner, reporter: reports);
  });

  test('works for whoever is logged in', () async {
    await saved.saveProducts(<Product>[lamp()]);
    expect(await saved.products(), <Product>[lamp()]);
    await saved.forgetProduct('p-1');
    await saved.saveOrders(<Order>[]);
    await saved.orders();
    await saved.forgetOrder('o-1');

    expect(store.calls, <String>[
      'save alice',
      'products alice',
      'forget alice p-1',
      'saveOrders alice',
      'orders alice',
      'forgetOrder alice o-1',
    ]);
  });

  test('keeps nothing while nobody is logged in', () async {
    owner = null;
    await saved.saveProducts(<Product>[lamp()]);

    expect(await saved.products(), isEmpty);
    expect(store.calls, isEmpty);
  });

  test('a save that is still running is finished before a clear', () async {
    store.gate = Completer<void>();
    final Future<void> save = saved.saveProducts(<Product>[lamp()]);
    owner = null;
    final Future<void> clear = saved.clear();
    await pumpEventQueue();
    expect(store.calls, <String>['save alice']);

    store.gate.complete();
    await Future.wait(<Future<void>>[save, clear]);
    expect(store.calls, <String>['save alice', 'clear']);
    expect(store.stored, isEmpty);
  });

  test('what was read for one customer is not given to the next', () async {
    store
      ..stored = <Product>[lamp()]
      ..gate = Completer<void>();
    final Future<List<Product>> products = saved.products();
    await pumpEventQueue();
    owner = 'bob';
    store.gate.complete();

    expect(await products, isEmpty);
  });

  test('a broken store is empty, and reported once', () async {
    store.error = StateError('disk full');
    await saved.saveProducts(<Product>[lamp()]);
    expect(await saved.products(), isEmpty);
    expect(await saved.orders(), isEmpty);
    await saved.clear();
    expect(reports.errors, hasLength(1));

    // It may work again, for example after space was made.
    store.error = null;
    await saved.saveProducts(<Product>[lamp()]);
    expect(await saved.products(), <Product>[lamp()]);
  });

  test('nobody waits for a store that never answers', () {
    withFakeTime((FakeTime time) {
      saved = SavedData(store, owner: () => owner, reporter: reports);
      store.gate = Completer<void>();
      List<Order>? orders;
      bool cleared = false;
      unawaited(saved.orders().then((List<Order> found) => orders = found));
      unawaited(saved.clear().then((_) => cleared = true));
      time.elapse(const Duration(seconds: 2));
      expect(orders, isNull, reason: 'it may only be slow');

      time.elapse(const Duration(seconds: 1));
      expect(orders, isEmpty);
      expect(cleared, isTrue);
      expect(reports.errors, hasLength(1));

      // Nothing overtakes the call that is stuck.
      expect(store.calls, <String>['orders alice']);
      store.gate.complete();
      time.flushMicrotasks();
      expect(store.calls, <String>['orders alice', 'clear']);
    });
  });

  test('without a store nothing is saved', () async {
    saved = SavedData(const NoSavedData(), owner: () => 'alice');
    await saved.saveProducts(<Product>[lamp()]);
    await saved.saveOrders(<Order>[]);
    await saved.forgetProduct('p-1');
    await saved.forgetOrder('o-1');
    await saved.clear();

    expect(await saved.products(), isEmpty);
    expect(await saved.orders(), isEmpty);
  });
}
