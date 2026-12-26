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
import 'order_sources.dart';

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

/// The newest order that can still be paid, or `null`. Leads back to an order
/// whose page was left, or whose reply was lost.
@riverpod
class UnpaidOrder extends _$UnpaidOrder {
  /// The running load; only its answer counts.
  Object? _running;

  @override
  AsyncState<Order?> build() {
    final String? user = ref.watch(currentUserProvider);
    ref.onDispose(() => _running = null);
    if (user != null) {
      final Object first = _running = Object();
      scheduleMicrotask(() {
        if (identical(_running, first)) unawaited(refresh());
      });
    }
    return const AsyncState<Order?>.loading();
  }

  Future<void> refresh() async {
    if (_running == null) return;
    final Object load = _running = Object();
    final Either<Failure, Order?> result = await ref
        .read(orderRepositoryProvider)
        .newestUnpaid();
    if (!identical(_running, load)) return;
    state = result.fold(
      AsyncState<Order?>.error,
      (Order? order) => AsyncState<Order?>.data(
        order != null && order.secondsToPay > 0 ? order : null,
      ),
    );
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

/// The customer's orders, page by page (PRD stories 28 to 30). Until the server
/// answers it shows the orders on the phone. Live messages only make it ask
/// the server again.
@riverpod
class OrderListNotifier extends _$OrderListNotifier {
  /// How many of the newest orders are followed live, if not finished.
  static const int _followed = OrderRepository.pageSize;

  /// Stands for the current login. `null` when nobody is logged in. An answer
  /// that arrives after it changed is dropped.
  Object? _login;
  Future<void>? _refreshing;

  /// Reads the orders on the phone and shows them.
  Future<void>? _fromPhone;

  /// Whether the server has not answered yet during this login, so that all
  /// that is shown comes from the phone.
  bool _isSaved = true;

  /// Whether something may have changed since the running refresh began.
  bool _again = false;

  /// The running load of the next page; only its answer counts.
  Object? _next;
  int _nextPage = 0;

  /// The live messages by order.
  final Map<String, StreamSubscription<OrderSignal>> _messages =
      <String, StreamSubscription<OrderSignal>>{};

  /// Tells when there is a connection, while a refresh has failed and
  /// no order is followed.
  StreamSubscription<OrderSignal>? _connection;

  /// Runs when messages have arrived, together for all that come at once.
  Timer? _hinted;

  /// The end of the time to pay, by order.
  final Map<String, Timer> _deadlines = <String, Timer>{};

  @override
  AsyncState<OrderList> build() {
    final String? user = ref.watch(currentUserProvider);
    ref.onDispose(() {
      _login = _refreshing = _fromPhone = _next = null;
      _follow(const <Order>[]);
      _forgetConnection();
      _hinted?.cancel();
      _hinted = null;
      _forgetDeadlines();
    });
    final Object? login = _login = user == null ? null : Object();
    if (login != null) {
      _isSaved = true;
      scheduleMicrotask(() {
        if (!identical(_login, login)) return;
        _fromPhone = _showFromPhone(login);
        unawaited(refresh());
      });
    }
    return const AsyncState<OrderList>.loading();
  }

  Future<void> _showFromPhone(Object login) async {
    final List<Order> saved = await ref.read(orderRepositoryProvider).saved();
    if (!identical(_login, login) || !_isSaved || saved.isEmpty) return;
    _show(List<Order>.unmodifiable(saved), const AsyncState<bool>.data(false));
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
    // The phone may have many pages, and only the first is on screen.
    final int wanted = _isSaved ? 0 : shown?.orders.length ?? 0;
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
          // The phone may be slower than the failure.
          await _fromPhone;
          if (!identical(_login, login)) return;
          return _failed(failure);
        case Right<Failure, OrderPage>(value: final OrderPage answer):
          orders = _join(orders, answer.orders);
          hasMore = answer.hasMore;
          page++;
      }
    } while (hasMore && orders.length < wanted);
    _isSaved = false;
    _nextPage = page;
    _show(orders, AsyncState<bool>.data(hasMore));
    _forgetDeadlines();
    _watchDeadlines(orders);
    _follow(orders);
    // After following the orders, so that the connection stays open.
    _forgetConnection();
  }

  void _failed(Failure failure) {
    final OrderList? shown = state.dataOrNull;
    if (shown == null) {
      state = AsyncState<OrderList>.error(failure);
    } else {
      _show(
        shown.orders,
        // The next page was given up for this refresh.
        shown.more.isLoading ? const AsyncState<bool>.data(true) : shown.more,
        outdated: true,
      );
      // Loads them as soon as there is a connection. Followed orders do too.
      if (_messages.isEmpty) {
        _connection ??= ref
            .read(orderFeedProvider)
            .watch()
            .listen((_) => _hint());
      }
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
    // The time to pay of an order may have ended in the meantime.
    final List<Order> orders = state.dataOrNull!.orders;
    result.fold(
      (Failure failure) => _show(
        orders,
        AsyncState<bool>.error(failure),
        outdated: shown.outdated,
      ),
      (OrderPage page) {
        _nextPage++;
        _show(
          _join(orders, page.orders),
          AsyncState<bool>.data(page.hasMore),
          outdated: shown.outdated,
        );
        _watchDeadlines(page.orders);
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
      _messages[id] ??= feed!.watch(orderId: id).listen((_) => _hint());
    }
    // After the new ones, so that the connection stays open.
    _messages.removeWhere((String id, StreamSubscription<OrderSignal> old) {
      if (wanted.contains(id)) return false;
      unawaited(old.cancel());
      return true;
    });
  }

  void _forgetConnection() {
    unawaited(_connection?.cancel());
    _connection = null;
  }

  /// A new connection is reported once for every order.
  void _hint() => _hinted ??= Timer(Duration.zero, () {
    _hinted = null;
    unawaited(refresh());
  });

  void _watchDeadlines(List<Order> orders) {
    for (final Order order in orders) {
      if (order.status == OrderStatus.pending && order.secondsToPay > 0) {
        _deadlines[order.id] ??= Timer(
          Duration(seconds: order.secondsToPay),
          () => _runOut(order.id),
        );
      }
    }
  }

  void _forgetDeadlines() {
    for (final Timer deadline in _deadlines.values) {
      deadline.cancel();
    }
    _deadlines.clear();
  }

  /// Says at once that the time is over, also without a connection, and asks
  /// the server what became of the order.
  void _runOut(String id) {
    final OrderList shown = state.dataOrNull!;
    _show(
      List<Order>.unmodifiable(<Order>[
        for (final Order o in shown.orders) o.id == id ? o.outOfTime() : o,
      ]),
      shown.more,
      outdated: shown.outdated,
    );
    unawaited(refresh());
  }

  void _show(
    List<Order> orders,
    AsyncState<bool> more, {
    bool outdated = false,
  }) => state = AsyncState<OrderList>.data(
    OrderList(orders: orders, more: more, outdated: outdated),
  );
}
