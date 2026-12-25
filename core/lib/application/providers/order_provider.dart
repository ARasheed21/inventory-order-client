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
import '../injection.dart';
import 'auth_provider.dart';

part 'order_provider.g.dart';

/// The repository registered by `configureCore`; tests override it.
@Riverpod(keepAlive: true)
OrderRepository orderRepository(Ref ref) => getIt<OrderRepository>();

/// The live messages registered by `configureCore`; tests override them.
@Riverpod(keepAlive: true)
OrderFeed orderFeed(Ref ref) => getIt<OrderFeed>();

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

/// What the customer asked for and the server has not answered yet.
enum OrderAction { paying, cancelling }

/// Why the last payment or cancellation did not do what the customer wanted.
enum OrderProblem {
  paymentFailed,

  /// Neither the answer nor the order could be loaded.
  paymentUnknown,
  cancelFailed,

  /// Neither the answer nor the order could be loaded.
  cancelUnknown,

  /// The order had been paid in the meantime.
  cancelTooLate,
}

/// What the order page shows.
@immutable
final class OrderView {
  const OrderView({
    required this.order,
    this.secondsLeft,
    this.action,
    this.problem,
    this.timeIsOver = false,
    this.outdated = false,
  });

  final Order order;

  /// Time left to pay, or `null` when the order does not wait for a payment
  /// or the server has not said yet.
  final int? secondsLeft;
  final OrderAction? action;
  final OrderProblem? problem;

  /// Whether the order cannot be paid because the reservation expired.
  final bool timeIsOver;

  /// Whether loading the current state failed.
  final bool outdated;

  bool get canPay =>
      order.status == OrderStatus.pending && !timeIsOver && action == null;

  bool get canCancel => canPay;
}

/// One order (PRD stories 22 to 27). What it shows always comes from the
/// server: live messages and the end of the countdown only make it ask again.
@riverpod
class OrderNotifier extends _$OrderNotifier {
  /// Stands for the current login and page. `null` when nobody is logged in.
  /// An answer that arrives after it changed is dropped.
  Object? _login;

  /// The running load; only its answer counts.
  Object? _running;
  Timer? _countdown;
  StreamSubscription<OrderSignal>? _messages;

  Order? _order;
  int? _secondsLeft;
  OrderAction? _action;
  OrderProblem? _problem;
  bool _ranOut = false;
  bool _outdated = false;

  /// Whether something asked for a load while an action was running.
  bool _loadAfterAction = false;

  @override
  AsyncState<OrderView> build(String id) {
    final String? user = ref.watch(currentUserProvider);
    ref.onDispose(() {
      _login = null;
      _running = null;
      _stop();
    });
    _login = user == null ? null : Object();
    _order = null;
    _secondsLeft = null;
    _action = null;
    _problem = null;
    _ranOut = false;
    _outdated = false;
    _loadAfterAction = false;
    if (user == null) return const AsyncState<OrderView>.loading();

    final Object first = _running = Object();
    scheduleMicrotask(() {
      if (identical(_running, first)) unawaited(refresh());
    });
    final Order? known = _order = ref.read(orderRepositoryProvider).known(id);
    return known == null
        ? const AsyncState<OrderView>.loading()
        : AsyncState<OrderView>.data(OrderView(order: known));
  }

  /// Loads the order again. What is on screen stays there until the answer
  /// arrives, also when it is a failure.
  Future<void> refresh() async {
    if (_login == null) return;
    if (_action != null) {
      _loadAfterAction = true;
      return;
    }
    final Object load = _running = Object();
    if (_order == null) state = const AsyncState<OrderView>.loading();
    final Either<Failure, Order> result = await ref
        .read(orderRepositoryProvider)
        .fetch(id);
    if (!identical(_running, load)) return;
    result.fold(_failed, _loaded);
  }

  Future<void> pay() => _act(
    OrderAction.paying,
    (OrderRepository repository) => repository.pay(id),
  );

  Future<void> cancel() => _act(
    OrderAction.cancelling,
    (OrderRepository repository) => repository.cancel(id),
  );

  Future<void> _act(
    OrderAction action,
    Future<Either<Failure, Order>> Function(OrderRepository repository) send,
  ) async {
    if (state.dataOrNull?.canPay != true) return;
    final Object? login = _login;
    final OrderRepository repository = ref.read(orderRepositoryProvider);
    // The answer matters for the next visit too, so closing the page does not
    // end the request.
    final KeepAliveLink link = ref.keepAlive();
    // A load that is on its way may describe the order as it was before.
    _running = null;
    _action = action;
    _problem = null;
    _show();
    try {
      final Either<Failure, Order> answer = await send(repository);
      if (!identical(_login, login)) return;
      // After a failure only the order itself tells what happened.
      final Either<Failure, Order> result = answer.isRight()
          ? answer
          : await repository.fetch(id);
      if (!identical(_login, login)) return;
      _action = null;
      result.fold(
        (Failure failure) {
          _problem = action == OrderAction.paying
              ? OrderProblem.paymentUnknown
              : OrderProblem.cancelUnknown;
          _failed(failure);
        },
        (Order order) {
          final bool cancelledHere =
              action == OrderAction.cancelling && answer.isRight();
          if (cancelledHere) _ranOut = false;
          _loaded(order);
          if (answer.isLeft()) _problem = _problemAfter(action, order);
          _show();
        },
      );
      if (_loadAfterAction) {
        _loadAfterAction = false;
        unawaited(refresh());
      }
    } finally {
      link.close();
    }
  }

  /// What a refused or lost [action] means, now that the order is known.
  static OrderProblem? _problemAfter(OrderAction action, Order order) {
    final bool paying = action == OrderAction.paying;
    return switch (order.status) {
      // Without time left, that is the explanation.
      OrderStatus.pending when order.secondsToPay <= 0 => null,
      OrderStatus.pending =>
        paying ? OrderProblem.paymentFailed : OrderProblem.cancelFailed,
      OrderStatus.paid ||
      OrderStatus.shipped ||
      OrderStatus.delivered => paying ? null : OrderProblem.cancelTooLate,
      OrderStatus.cancelled || OrderStatus.unknown => null,
    };
  }

  void _failed(Failure failure) {
    if (failure is NotFoundFailure || _order == null) {
      _stop();
      _order = null;
      state = AsyncState<OrderView>.error(failure);
    } else {
      _outdated = true;
      _show();
      // Loads the order as soon as there is a connection.
      _listen();
    }
  }

  void _loaded(Order order) {
    if (order.status != OrderStatus.pending) {
      if (order.status != _order?.status) _problem = null;
    } else if (_problem == OrderProblem.paymentUnknown) {
      _problem = _problemAfter(OrderAction.paying, order);
    } else if (_problem == OrderProblem.cancelUnknown) {
      _problem = _problemAfter(OrderAction.cancelling, order);
    }
    final bool isNews = order.status != _order?.status;
    _order = order;
    _outdated = false;
    _countDown(order);
    _show();
    _listen();
    if (isNews && ref.exists(unpaidOrderProvider)) {
      unawaited(ref.read(unpaidOrderProvider.notifier).refresh());
    }
  }

  /// Only for an order that is the customer's own, as the server refuses to
  /// report about others.
  void _listen() => _messages ??= ref
      .read(orderFeedProvider)
      .watch(orderId: id)
      .listen(_received);

  void _countDown(Order order) {
    _countdown?.cancel();
    if (order.status != OrderStatus.pending) {
      _secondsLeft = null;
      if (order.status != OrderStatus.cancelled) _ranOut = false;
      return;
    }
    final int total = order.secondsToPay;
    _secondsLeft = total > 0 ? total : 0;
    _ranOut = total <= 0;
    if (_ranOut) return;
    // `tick` also counts the seconds that passed while the app was paused.
    _countdown = Timer.periodic(const Duration(seconds: 1), (Timer timer) {
      final int left = total - timer.tick;
      if (left > 0) {
        _secondsLeft = left;
        _show();
      } else {
        _runOut();
        unawaited(refresh());
      }
    });
  }

  void _runOut() {
    _countdown?.cancel();
    _secondsLeft = 0;
    _ranOut = true;
    _show();
  }

  void _received(OrderSignal signal) {
    if (_order?.status == OrderStatus.pending && signal is OrderHint) {
      if (signal.event == OrderEvent.reservationExpired) {
        _runOut();
      } else if (signal.event == OrderEvent.paymentFailed && _action == null) {
        _problem = OrderProblem.paymentFailed;
        _show();
      }
    }
    unawaited(refresh());
  }

  void _stop() {
    _countdown?.cancel();
    unawaited(_messages?.cancel());
    _messages = null;
  }

  void _show() {
    final Order order = _order!;
    state = AsyncState<OrderView>.data(
      OrderView(
        order: order,
        secondsLeft: _secondsLeft,
        action: _action,
        problem: _problem,
        // While an action runs, nobody can say what became of the order.
        timeIsOver:
            _ranOut &&
            _action == null &&
            (order.status == OrderStatus.pending ||
                order.status == OrderStatus.cancelled),
        outdated: _outdated,
      ),
    );
  }
}
