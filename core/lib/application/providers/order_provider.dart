import 'dart:async';

import 'package:fpdart/fpdart.dart' hide Order;
import 'package:meta/meta.dart';
import 'package:riverpod/riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/entities/order.dart';
import '../../domain/entities/payment_session.dart';
import '../../domain/failures.dart';
import '../../domain/repositories/order_feed.dart';
import '../../domain/repositories/order_repository.dart';
import '../../domain/repositories/payment_sheet.dart';
import '../async_state.dart';
import '../shop_event.dart';
import 'analytics_provider.dart';
import 'auth_provider.dart';
import 'order_list_provider.dart';
import 'order_sources.dart';

part 'order_provider.g.dart';

/// What the customer asked for and the server has not answered yet.
enum OrderAction {
  paying,

  /// The customer has paid on the checkout screen, and the server does not
  /// know yet.
  confirming,

  /// The customer closed the checkout screen. That can be after paying.
  checking,
  cancelling,
}

/// Why the last payment or cancellation did not do what the customer wanted.
enum OrderProblem {
  paymentFailed,

  /// The server does not take money for this order.
  paymentRefused,

  /// Neither the answer nor the order could be loaded.
  paymentUnknown,

  /// The checkout screen said that it is paid, but the server has not
  /// confirmed it yet.
  paymentUnconfirmed,

  /// The checkout screen said that the payment is not finished yet.
  paymentPending,

  /// The order was cancelled before the server heard of the payment.
  paymentTooLate,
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

  /// Not while a payment is only waiting for its confirmation, as the customer
  /// would pay twice.
  bool get canPay =>
      order.status == OrderStatus.pending &&
      !timeIsOver &&
      action == null &&
      problem != OrderProblem.paymentUnconfirmed;

  bool get canCancel => canPay;
}

/// One order (PRD stories 22 to 27). What it shows always comes from the
/// server: live messages and the end of the countdown only make it ask again.
@riverpod
class OrderNotifier extends _$OrderNotifier {
  /// How long the page waits for the confirmation of a payment.
  static const Duration confirmationLimit = Duration(seconds: 30);

  /// How long Pay stays off after the customer closed the checkout screen.
  /// Later the server refuses to take money twice.
  static const Duration checkLimit = Duration(seconds: 5);
  static const Duration _confirmationPause = Duration(seconds: 2);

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

  /// Completes when it is time to ask again about a payment.
  Completer<void>? _news;

  /// Whether the customer has paid on the checkout screen, as far as it knows.
  bool _mayBePaid = false;

  /// Keeps the order while its payment is not confirmed.
  KeepAliveLink? _waiting;

  @override
  AsyncState<OrderView> build(String id) {
    final String? user = ref.watch(currentUserProvider);
    ref.onDispose(() {
      _login = null;
      _running = null;
      _waiting = null;
      _wake();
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
    _mayBePaid = false;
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
      _wake();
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

  /// Starts a payment, lets the customer pay on the checkout screen and waits
  /// until the server knows the result.
  Future<void> pay() => _act(OrderAction.paying, (
    OrderRepository repository,
    bool Function() isOver,
  ) async {
    final PaymentSheet sheet = ref.read(paymentSheetProvider);
    final Either<Failure, PaymentSession> session = await repository
        .startPayment(id);
    if (isOver()) return;
    switch (session.toNullable()) {
      case null:
        final Failure failure = session.getLeft().toNullable()!;
        await _settle(repository, isOver, Left(failure), isSent: false);
        // The order is fine, but the server will not take money for it.
        if (failure is ConflictFailure &&
            _problem == OrderProblem.paymentFailed) {
          _problem = OrderProblem.paymentRefused;
          _show();
        }
      case SimulatedPayment():
        await _settle(repository, isOver, await repository.pay(id));
      case final SheetPayment payment:
        final PaymentSheetResult result = await sheet.open(payment);
        if (isOver()) return;
        switch (result) {
          case PaymentSheetResult.failed:
            await _settle(repository, isOver, const Left(UnknownFailure()));
          case PaymentSheetResult.closed:
            // Not a problem, but it can also be closed after paying.
            await _confirm(repository, isOver, null);
          case PaymentSheetResult.completed:
            await _confirm(repository, isOver, OrderProblem.paymentUnconfirmed);
          case PaymentSheetResult.pending:
            await _confirm(repository, isOver, OrderProblem.paymentPending);
        }
    }
  });

  Future<void> cancel() => _act(
    OrderAction.cancelling,
    (OrderRepository repository, bool Function() isOver) async =>
        _settle(repository, isOver, await repository.cancel(id)),
  );

  /// Runs [act], unless something else is running. It must stop when `isOver`,
  /// because then the answers are for somebody who is not there any more.
  Future<void> _act(
    OrderAction action,
    Future<void> Function(OrderRepository repository, bool Function() isOver)
    act,
  ) async {
    if (state.dataOrNull?.canPay != true) return;
    final Object? login = _login;
    bool isOver() => !identical(_login, login);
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
      await act(repository, isOver);
      if (!isOver() && _loadAfterAction) {
        _loadAfterAction = false;
        unawaited(refresh());
      }
    } finally {
      link.close();
    }
  }

  /// Ends the running action with the server's [answer] to it. [isSent] is
  /// false when no request that changes the order has left the phone.
  Future<void> _settle(
    OrderRepository repository,
    bool Function() isOver,
    Either<Failure, Order> answer, {
    bool isSent = true,
  }) async {
    if (isOver()) return;
    // After a failure only the order itself tells what happened.
    final Either<Failure, Order> result = answer.isRight()
        ? answer
        : await repository.fetch(id);
    if (isOver()) return;
    final OrderAction action = _action!;
    _action = null;
    _count(
      action,
      answer,
      result.toNullable()?.status ?? (isSent ? null : OrderStatus.pending),
    );
    result.fold(
      (Failure failure) {
        _problem = switch (action) {
          OrderAction.cancelling => OrderProblem.cancelUnknown,
          _ when isSent => OrderProblem.paymentUnknown,
          _ => OrderProblem.paymentFailed,
        };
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
  }

  /// Loads the order until the server has decided about the payment. When that
  /// takes too long, the page goes on with [problem] and live messages. No
  /// [problem] means that the customer has probably not paid.
  Future<void> _confirm(
    OrderRepository repository,
    bool Function() isOver,
    OrderProblem? problem,
  ) async {
    final bool isExpected = problem != null;
    if (isExpected) _mayBePaid = true;
    _action = isExpected ? OrderAction.confirming : OrderAction.checking;
    _show();
    bool isLate = false;
    final Timer limit = Timer(isExpected ? confirmationLimit : checkLimit, () {
      isLate = true;
      _wake();
    });
    try {
      while (true) {
        _news = Completer<void>();
        final Either<Failure, Order> answer = await repository.fetch(id);
        if (isOver()) return;
        final OrderStatus? status = answer.toNullable()?.status;
        final bool isDecided = status != null && status != OrderStatus.pending;
        if (isDecided || isLate) {
          _action = null;
          if (!isDecided && isExpected) {
            _problem = problem;
            // The customer can leave the page and still find this here.
            _waiting = ref.keepAlive();
          }
          answer.fold(_failed, _loaded);
          return;
        }
        final Timer pause = Timer(_confirmationPause, _wake);
        await _news!.future;
        pause.cancel();
        if (isOver()) return;
      }
    } finally {
      limit.cancel();
      _news = null;
    }
  }

  /// Ends the pause between two loads of [_confirm].
  void _wake() {
    if (_news case final Completer<void> news when !news.isCompleted) {
      news.complete();
    }
  }

  /// Counts what the [answer] to the customer's [action] and the [status]
  /// afterwards say. A payment that worked is counted by [_loaded].
  void _count(
    OrderAction action,
    Either<Failure, Order> answer,
    OrderStatus? status,
  ) {
    final ShopEvent? event = switch ((action, status)) {
      (OrderAction.cancelling, OrderStatus.cancelled) when answer.isRight() =>
        const OrderCancelled(),
      (OrderAction.paying, null) => const PaymentFailed(
        PaymentFailureReason.unknown,
      ),
      (OrderAction.paying, OrderStatus.pending || OrderStatus.cancelled) =>
        const PaymentFailed(PaymentFailureReason.refused),
      _ => null,
    };
    if (event != null) ref.read(analyticsProvider).track(event);
  }

  /// What a refused or lost [action] means, now that the order is known.
  static OrderProblem? _problemAfter(OrderAction action, Order order) {
    final bool paying = action != OrderAction.cancelling;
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
      if (order.status != _order?.status) {
        _problem = order.status == OrderStatus.cancelled && _mayBePaid
            ? OrderProblem.paymentTooLate
            : null;
      }
      _waiting?.close();
      _waiting = null;
    } else if (_problem == OrderProblem.paymentUnknown) {
      _problem = _problemAfter(OrderAction.paying, order);
    } else if (_problem == OrderProblem.cancelUnknown) {
      _problem = _problemAfter(OrderAction.cancelling, order);
    }
    final bool isNews = order.status != _order?.status;
    if (_order?.status == OrderStatus.pending && order.status.isPaid) {
      ref.read(analyticsProvider).track(Purchased(order));
    }
    _order = order;
    _outdated = false;
    _countDown(order);
    _show();
    _listen();
    if (isNews) refreshOrders(ref);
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
