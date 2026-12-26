import 'dart:async';

import 'package:fpdart/fpdart.dart' hide Order;
import 'package:riverpod/riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../constants/strings.dart';
import '../../domain/entities/address.dart';
import '../../domain/entities/cart.dart';
import '../../domain/entities/order.dart';
import '../../domain/entities/product.dart';
import '../../domain/failures.dart';
import '../../domain/repositories/cart_repository.dart';
import '../../domain/repositories/order_repository.dart';
import '../../domain/repositories/product_repository.dart';
import '../async_state.dart';
import '../injection.dart';
import '../shop_event.dart';
import 'analytics_provider.dart';
import 'auth_provider.dart';
import 'catalog_provider.dart';
import 'order_list_provider.dart';
import 'order_sources.dart';

part 'cart_provider.g.dart';

/// The repository registered by `configureCore`; tests override it.
@Riverpod(keepAlive: true)
CartRepository cartRepository(Ref ref) => getIt<CartRepository>();

/// The cart of the logged-in customer (PRD stories 15 to 20).
///
/// Changed quantities show at once. For that the notifier keeps two things:
/// what the server last confirmed, and what the customer wants instead. The
/// state is both combined, so going back means forgetting the wish.
///
/// Requests run one after the other, so that an answer always describes the
/// cart after every request before it.
@Riverpod(keepAlive: true)
class CartNotifier extends _$CartNotifier {
  /// Stands for the current login. An answer that arrives after it changed
  /// belongs to another customer and is dropped.
  Object? _login;
  Future<void> _lastRequest = Future<void>.value();
  Future<Failure?>? _refreshing;

  /// `null` until the cart was loaded once.
  List<CartLine>? _confirmed;
  bool _outdated = false;

  /// Quantities by item id that the server has not confirmed yet; 0 removes.
  final Map<String, int> _wanted = <String, int>{};

  /// The last add whose outcome is unknown, because the cart could not be
  /// read afterwards either: the units added, and those in the cart if it
  /// arrived. Forgotten as soon as the cart loads.
  ({String productId, int quantity, int units})? _unknownAdd;

  @override
  AsyncState<Cart> build() {
    final String? user = ref.watch(currentUserProvider);
    _login = Object();
    ref.onDispose(() => _login = null);
    _lastRequest = Future<void>.value();
    _refreshing = null;
    _confirmed = null;
    _outdated = false;
    _wanted.clear();
    _unknownAdd = null;
    // Starts after this method returns, like everything in the queue.
    if (user != null) unawaited(refresh());
    return const AsyncState<Cart>.loading();
  }

  /// Loads the cart and its products again. What is on screen stays there
  /// until the answer arrives, also when it is a failure, which is returned.
  Future<Failure?> refresh() =>
      _refreshing ??= _enqueue((bool Function() isCurrent) async {
        final Failure? failure = await _load(isCurrent);
        if (isCurrent()) _refreshing = null;
        return failure;
      });

  /// Adds units of [product] to those in the cart, up to the available ones.
  Future<Failure?> add(Product product, int quantity) =>
      _enqueue((bool Function() isCurrent) async {
        if (_confirmed == null || _outdated) {
          final ({String productId, int quantity, int units})? earlier =
              _unknownAdd;
          final Failure? failure = await _load(isCurrent);
          if (!isCurrent() || failure != null) return failure;
          if (earlier != null &&
              earlier.productId == product.id &&
              earlier.units == _confirmedUnits(product.id)) {
            // The earlier one did arrive. The same again is that one tried
            // again; for anything else the customer has to see it first.
            if (earlier.quantity != quantity) return const ConflictFailure();
            return _added(product, quantity);
          }
        }
        final int wanted = _confirmedUnits(product.id) + quantity;
        if (wanted > product.available) return _limit(product.available);
        final Either<Failure, CartItem> result = await ref
            .read(cartRepositoryProvider)
            .add(product.id, quantity);
        if (!isCurrent()) return null;
        return result.fold(
          (Failure failure) async {
            final Failure? unread = await _load(isCurrent);
            if (!isCurrent()) return null;
            if (unread != null) {
              _unknownAdd = (
                productId: product.id,
                quantity: quantity,
                units: wanted,
              );
              return failure;
            }
            return _confirmedUnits(product.id) == wanted
                ? _added(product, quantity)
                : failure;
          },
          (CartItem item) {
            _confirm(CartLine(item: item, product: product));
            _show();
            return _added(product, quantity);
          },
        );
      });

  /// Counts what the server has confirmed. No failure, for [add].
  Failure? _added(Product product, int quantity) {
    ref.read(analyticsProvider).track(AddedToCart(product, quantity));
    return null;
  }

  /// Changes how many units of one item the customer wants, at least 1.
  Future<Failure?> setQuantity(String itemId, int quantity) {
    assert(quantity >= 1, 'remove() takes an item out of the cart');
    final CartLine? line = state.dataOrNull?.lines
        .where((CartLine line) => line.id == itemId)
        .firstOrNull;
    if (line == null) return Future<Failure?>.value();
    if (quantity > line.quantity && quantity > line.available) {
      return Future<Failure?>.value(_limit(line.available));
    }
    return _want(itemId, quantity);
  }

  Future<Failure?> remove(String itemId) => _want(itemId, 0);

  Future<Failure?> _want(String itemId, int quantity) {
    if (_confirmed == null) return Future<Failure?>.value();
    _wanted[itemId] = quantity;
    _show();
    return _enqueue((bool Function() isCurrent) => _send(itemId, isCurrent));
  }

  /// Sends the quantity wanted by now. Taps that were waiting behind it find
  /// nothing left to do.
  Future<Failure?> _send(String itemId, bool Function() isCurrent) async {
    final int? quantity = _wanted[itemId];
    if (quantity == null) return null;
    if (quantity == _confirmedQuantity(itemId)) {
      _wanted.remove(itemId);
      return null;
    }
    final CartRepository repository = ref.read(cartRepositoryProvider);
    final Either<Failure, CartItem?> result = quantity == 0
        ? (await repository.remove(itemId)).map((_) => null)
        : await repository.setQuantity(itemId, quantity);
    if (!isCurrent()) return null;
    final Failure? failure = result.getLeft().toNullable();
    if (failure == null) {
      final CartItem? item = result.toNullable();
      if (item == null) {
        _confirmed!.removeWhere((CartLine line) => line.id == itemId);
      } else {
        _confirm(CartLine(item: item, product: _line(itemId)?.product));
      }
    } else {
      // The change may have been made although its reply was lost.
      await _load(isCurrent);
      if (!isCurrent()) return null;
    }
    final bool done = failure == null || _confirmedQuantity(itemId) == quantity;
    // A failure also drops larger or smaller quantities chosen since, but not
    // a removal, which can still succeed.
    if (_wanted[itemId] == quantity || (!done && _wanted[itemId] != 0)) {
      _wanted.remove(itemId);
    }
    _show();
    return done ? null : failure;
  }

  /// Orders what the customer sees in the cart, once every change before it
  /// has arrived. Trying again after a failure never orders twice.
  Future<Either<Failure, Order>> checkOut(Address address) {
    const Either<Failure, Order> dropped = Left<Failure, Order>(
      AuthenticationFailure(),
    );
    final Map<String, int> seen =
        state.dataOrNull?.units ?? const <String, int>{};
    return _enqueueOr(dropped, (bool Function() isCurrent) async {
      if (_whyNot(seen) case final Failure failure) return Left(failure);
      final OrderRepository orders = ref.read(orderRepositoryProvider);
      final Either<Failure, Order> result = await orders.checkOut(address);
      if (!isCurrent()) return dropped;
      if (result case Left<Failure, Order>(value: final Failure failure)) {
        return _afterFailedCheckout(failure, seen, isCurrent, dropped);
      }
      return result.map(_ordered);
    });
  }

  /// The order may have been made although its reply was lost. The server
  /// empties the cart with it, so the cart tells.
  Future<Either<Failure, Order>> _afterFailedCheckout(
    Failure failure,
    Map<String, int> seen,
    bool Function() isCurrent,
    Either<Failure, Order> dropped,
  ) async {
    final Either<Failure, List<CartItem>> items = await ref
        .read(cartRepositoryProvider)
        .items();
    if (!isCurrent()) return dropped;
    // The cart stays on screen, so that trying again comes back here.
    if (items.isLeft()) return Left(failure);
    if (items.getOrElse((_) => const <CartItem>[]).isEmpty) {
      final Either<Failure, Order?> newest = await ref
          .read(orderRepositoryProvider)
          .newestUnpaid();
      if (!isCurrent()) return dropped;
      if (newest.isLeft()) return Left(failure);
      final Order? order = newest.toNullable();
      if (order != null && _sameUnits(order.units, seen)) {
        return Right(_ordered(order));
      }
    }
    final Failure? unread = await _load(isCurrent);
    if (!isCurrent()) return dropped;
    final Failure? reason = unread == null ? _whyNot(seen) : null;
    // The server's own words name products by their ids.
    final bool isAboutProducts =
        failure is ConflictFailure ||
        (failure is ValidationFailure && unread != null);
    return Left(
      reason ?? (isAboutProducts ? const ConflictFailure() : failure),
    );
  }

  /// Why the confirmed cart cannot be ordered as the customer has [seen] it.
  Failure? _whyNot(Map<String, int> seen) {
    final Cart cart = Cart(lines: _confirmed ?? const <CartLine>[]);
    return switch (cart.obstacle) {
      null when _sameUnits(cart.units, seen) => null,
      final CheckoutObstacle obstacle when obstacle != CheckoutObstacle.empty =>
        ConflictFailure(message: AppStrings.checkout.reason(obstacle)),
      null => ConflictFailure(message: AppStrings.checkout.cartChanged),
      _ => ConflictFailure(message: AppStrings.checkout.cartEmptied),
    };
  }

  static bool _sameUnits(Map<String, int> a, Map<String, int> b) =>
      a.length == b.length &&
      a.entries.every((MapEntry<String, int> e) => b[e.key] == e.value);

  /// The server has made [order] of the cart.
  Order _ordered(Order order) {
    ref.read(analyticsProvider).track(OrderPlaced(order));
    _confirmed = <CartLine>[];
    _outdated = false;
    _wanted.clear();
    _unknownAdd = null;
    _show();
    refreshOrders(ref);
    return order;
  }

  /// Runs [request] after all earlier ones, unless the login changed. After
  /// each wait it asks `isCurrent` whether its answer still counts.
  Future<Failure?> _enqueue(
    Future<Failure?> Function(bool Function() isCurrent) request,
  ) => _enqueueOr(null, request);

  /// Like [_enqueue], with the answer for a login that changed.
  Future<T> _enqueueOr<T>(
    T dropped,
    Future<T> Function(bool Function() isCurrent) request,
  ) {
    final Object? login = _login;
    bool isCurrent() => login != null && identical(_login, login);
    final Future<T> result = _lastRequest.then(
      (_) => isCurrent() ? request(isCurrent) : dropped,
    );
    _lastRequest = result.then<void>((_) {}, onError: (_) {});
    return result;
  }

  Future<Failure?> _load(bool Function() isCurrent) async {
    if (_confirmed == null) state = const AsyncState<Cart>.loading();
    final Either<Failure, Cart> result = await _fetch(
      ref.read(cartRepositoryProvider),
      ref.read(productRepositoryProvider),
    );
    if (!isCurrent()) return null;
    return result.fold(
      (Failure failure) {
        if (_confirmed == null) {
          state = AsyncState<Cart>.error(failure);
        } else {
          _outdated = true;
          _show();
        }
        return failure;
      },
      (Cart cart) {
        _confirmed = cart.lines.toList();
        _outdated = cart.outdated;
        _unknownAdd = null;
        _wanted.removeWhere((String id, _) => _line(id) == null);
        _show();
        return null;
      },
    );
  }

  /// The cart with its products. One that does not load is shown as last
  /// seen; only when nothing is known about it, the whole cart fails.
  static Future<Either<Failure, Cart>> _fetch(
    CartRepository carts,
    ProductRepository products,
  ) async {
    final Either<Failure, List<CartItem>> items = await carts.items();
    if (items case Left<Failure, List<CartItem>>(value: final Failure f)) {
      return Left(f);
    }
    final List<CartItem> all = items.getOrElse((_) => <CartItem>[]);
    final List<Either<Failure, Product>> answers = await Future.wait(
      all.map((CartItem item) => products.fetch(item.productId)),
    );
    bool outdated = false;
    final List<CartLine> lines = <CartLine>[];
    for (final (int i, CartItem item) in all.indexed) {
      final Failure? failure = answers[i].getLeft().toNullable();
      Product? product = answers[i].toNullable();
      if (failure != null && failure is! NotFoundFailure) {
        product = products.known(item.productId);
        if (product == null) return Left(failure);
        outdated = true;
      }
      lines.add(CartLine(item: item, product: product));
    }
    return Right(Cart(lines: lines, outdated: outdated));
  }

  CartLine? _line(String itemId) =>
      _confirmed?.where((CartLine line) => line.id == itemId).firstOrNull;

  int _confirmedQuantity(String itemId) => _line(itemId)?.quantity ?? 0;

  int _confirmedUnits(String productId) =>
      Cart(lines: _confirmed!).quantityOf(productId);

  void _confirm(CartLine line) => _confirmed!
    ..removeWhere((CartLine old) => old.id == line.id)
    ..add(line);

  void _show() {
    final List<CartLine> lines = <CartLine>[
      for (final CartLine line in _confirmed!)
        if (_wanted[line.id] ?? line.quantity case final int quantity
            when quantity > 0)
          line.withQuantity(quantity),
    ]..sort(_byName);
    state = AsyncState<Cart>.data(Cart(lines: lines, outdated: _outdated));
  }

  /// Products that are gone come last.
  static int _byName(CartLine a, CartLine b) {
    final String? nameA = a.product?.name.toLowerCase();
    final String? nameB = b.product?.name.toLowerCase();
    if (nameA == nameB) return a.id.compareTo(b.id);
    if (nameA == null) return 1;
    return nameB == null ? -1 : nameA.compareTo(nameB);
  }

  static Failure _limit(int available) =>
      ConflictFailure(message: AppStrings.cart.limit(available));
}
