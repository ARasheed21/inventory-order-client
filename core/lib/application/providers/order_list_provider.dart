import 'dart:async';

import 'package:fpdart/fpdart.dart' hide Order;
import 'package:meta/meta.dart';
import 'package:riverpod/riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/entities/order.dart';
import '../../domain/failures.dart';
import '../../domain/repositories/order_feed.dart';
import '../../domain/repositories/order_repository.dart';
import '../async_state.dart';
import 'auth_provider.dart';
import 'order_provider.dart';

part 'order_list_provider.g.dart';

/// Tells whoever shows orders that one was placed or has changed.
void refreshOrders(Ref ref) {
  if (ref.exists(unpaidOrderProvider)) {
    unawaited(ref.read(unpaidOrderProvider.notifier).refresh());
  }
  if (ref.exists(orderListNotifierProvider)) {
    unawaited(ref.read(orderListNotifierProvider.notifier).refresh());
  }
}

/// The orders loaded so far, newest first.
@immutable
final class OrderList {
  const OrderList({
    required this.orders,
    required this.more,
    this.outdated = false,
  });

  final List<Order> orders;

  /// Whether there are more orders to load. Loading while the next page is on
  /// its way, and an error when it failed.
  final AsyncState<bool> more;

  /// Whether loading the current state failed.
  final bool outdated;
}

/// The customer's orders, page by page (PRD stories 28 to 30). What it shows
/// always comes from the server: live messages only make it ask again.
@riverpod
class OrderListNotifier extends _$OrderListNotifier {
  /// How many of the newest orders are followed live, if not finished.
  static const int _followed = OrderRepository.pageSize;

  /// Stands for the current login. `null` when nobody is logged in. An answer
  /// that arrives after it changed is dropped.
  Object? _login;
  Future<void>? _refreshing;

  /// Whether something may have changed since the running refresh began.
  bool _again = false;

  /// The running load of the next page; only its answer counts.
  Object? _next;
  int _nextPage = 0;

  /// The live messages by order.
  final Map<String, StreamSubscription<OrderSignal>> _messages =
      <String, StreamSubscription<OrderSignal>>{};

  @override
  AsyncState<OrderList> build() {
    final String? user = ref.watch(currentUserProvider);
    ref.onDispose(() {
      _login = _refreshing = _next = null;
      _follow(const <Order>[]);
    });
    final Object? login = _login = user == null ? null : Object();
    if (login != null) {
      scheduleMicrotask(() {
        if (identical(_login, login)) unawaited(refresh());
      });
    }
    return const AsyncState<OrderList>.loading();
  }

  /// Loads as many orders again as are shown. They stay on screen until the
  /// answer arrives, also when it is a failure. During a refresh this starts
  /// another one after it, as the change may have come too late for the first.
  Future<void> refresh() {
    if (_login == null) return Future<void>.value();
    if (_refreshing case final Future<void> running) {
      _again = true;
      return running;
    }
    return _refreshing = _refresh();
  }

  Future<void> _refresh() async {
    final Object? login = _login;
    do {
      _again = false;
      await _reload(login);
      if (!identical(_login, login)) return;
    } while (_again);
    _refreshing = null;
  }

  Future<void> _reload(Object? login) async {
    // It would add to a list that is replaced.
    _next = null;
    final OrderList? shown = state.dataOrNull;
    if (shown == null) state = const AsyncState<OrderList>.loading();
    final OrderRepository repository = ref.read(orderRepositoryProvider);
    List<Order> orders = const <Order>[];
    int page = 0;
    bool hasMore;
    do {
      final Either<Failure, OrderPage> result = await repository.list(
        page: page,
      );
      if (!identical(_login, login)) return;
      switch (result) {
        case Left<Failure, OrderPage>(value: final Failure failure):
          return _failed(failure, shown);
        case Right<Failure, OrderPage>(value: final OrderPage answer):
          orders = _join(orders, answer.orders);
          hasMore = answer.hasMore;
          page++;
      }
    } while (hasMore && orders.length < (shown?.orders.length ?? 0));
    _nextPage = page;
    _show(orders, AsyncState<bool>.data(hasMore));
    _follow(orders);
  }

  void _failed(Failure failure, OrderList? shown) {
    if (shown == null) {
      state = AsyncState<OrderList>.error(failure);
    } else {
      _show(
        shown.orders,
        // The next page was given up for this refresh.
        shown.more.isLoading ? const AsyncState<bool>.data(true) : shown.more,
        outdated: true,
      );
    }
  }

  /// Adds the next page, if there is one and it is not loading already.
  Future<void> loadMore() async {
    while (_refreshing != null) {
      await _refreshing;
    }
    final OrderList? shown = state.dataOrNull;
    if (_login == null ||
        shown == null ||
        shown.more.isLoading ||
        shown.more.dataOrNull == false) {
      return;
    }
    final Object load = _next = Object();
    _show(
      shown.orders,
      const AsyncState<bool>.loading(),
      outdated: shown.outdated,
    );
    final Either<Failure, OrderPage> result = await ref
        .read(orderRepositoryProvider)
        .list(page: _nextPage);
    if (!identical(_next, load)) return;
    result.fold(
      (Failure failure) => _show(
        shown.orders,
        AsyncState<bool>.error(failure),
        outdated: shown.outdated,
      ),
      (OrderPage page) {
        _nextPage++;
        _show(
          _join(shown.orders, page.orders),
          AsyncState<bool>.data(page.hasMore),
          outdated: shown.outdated,
        );
      },
    );
  }

  /// A new order pushes others to the next page, where they come again.
  static List<Order> _join(List<Order> orders, List<Order> next) {
    final Set<String> ids = <String>{for (final Order o in orders) o.id};
    return List<Order>.unmodifiable(<Order>[
      ...orders,
      for (final Order o in next)
        if (ids.add(o.id)) o,
    ]);
  }

  /// Listens to the unfinished ones of the newest [orders] and to no others.
  void _follow(List<Order> orders) {
    final Set<String> wanted = <String>{
      for (final Order order in orders.take(_followed))
        if (!order.isFinished) order.id,
    };
    final OrderFeed? feed = wanted.isEmpty ? null : ref.read(orderFeedProvider);
    for (final String id in wanted) {
      _messages[id] ??= feed!
          .watch(orderId: id)
          .listen((_) => unawaited(refresh()));
    }
    // After the new ones, so that the connection stays open.
    _messages.removeWhere((String id, StreamSubscription<OrderSignal> old) {
      if (wanted.contains(id)) return false;
      unawaited(old.cancel());
      return true;
    });
  }

  void _show(
    List<Order> orders,
    AsyncState<bool> more, {
    bool outdated = false,
  }) => state = AsyncState<OrderList>.data(
    OrderList(orders: orders, more: more, outdated: outdated),
  );
}
