import 'package:core/core.dart';
import 'package:fpdart/fpdart.dart' hide Order;
import 'package:riverpod/riverpod.dart';
import 'package:test/test.dart';

import '../../support/fake_auth_repository.dart';
import '../../support/fake_order_repository.dart';
import '../../support/fake_time.dart';

const Map<int, int> _units = <int, int>{1: 2};

Session _sessionOf(String username) => Session(
  userId: 'id-$username',
  username: username,
  role: Role.customer,
  accessToken: 'access',
  refreshToken: 'refresh',
  accessExpiresAt: DateTime.utc(2030),
);

void main() {
  late FakeAuthRepository login;
  late FakeOrderRepository server;
  late FakeOrderFeed feed;
  late FakePaymentSheet sheet;
  late ProviderContainer container;
  late ProviderSubscription<AsyncState<OrderView>> page;

  OrderNotifier notifier() =>
      container.read(orderNotifierProvider('o-1').notifier);
  AsyncState<OrderView> state() => container.read(orderNotifierProvider('o-1'));
  OrderView view() => state().dataOrNull!;

  setUp(() {
    login = FakeAuthRepository()..current = _sessionOf('alice');
    server = FakeOrderRepository();
    feed = FakeOrderFeed();
    sheet = FakePaymentSheet();
    container = ProviderContainer(
      overrides: <Override>[
        authRepositoryProvider.overrideWithValue(login),
        orderRepositoryProvider.overrideWithValue(server),
        orderFeedProvider.overrideWithValue(feed),
        paymentSheetProvider.overrideWithValue(sheet),
      ],
    );
  });
  tearDown(() => container.dispose());

  /// Runs [body] with a clock that only moves when the test says so.
  void timed(void Function(FakeTime time) body) =>
      withFakeTime((FakeTime time) {
        body(time);
        container.dispose();
        time.flushMicrotasks();
      });

  void open(FakeTime time, {Order? answer, Order? known}) {
    if (known != null) server.remembered['o-1'] = known;
    page = container.listen(orderNotifierProvider('o-1'), (_, _) {});
    time.flushMicrotasks();
    if (answer != null) {
      server.last.answer(answer);
      time.elapse(Duration.zero);
    }
  }

  void reply(FakeTime time, Order order) {
    time.flushMicrotasks();
    server.last.answer(order);
    time.elapse(Duration.zero);
  }

  void lose(FakeTime time, [Failure failure = const NetworkFailure()]) {
    time.flushMicrotasks();
    server.last.fail(failure);
    time.elapse(Duration.zero);
  }

  void hint(FakeTime time, OrderEvent event) {
    feed.hint(event);
    time.elapse(Duration.zero);
  }

  Order pending([int seconds = 900]) => orderOf(_units, secondsToPay: seconds);
  Order having(OrderStatus status) => orderOf(_units, status: status);

  group('loading', () {
    test('loads the order and listens to it', () {
      timed((FakeTime time) {
        open(time);
        expect(state().isLoading, isTrue);
        expect(feed.watched, isEmpty);
        reply(time, pending());
        expect(view().order.id, 'o-1');
        expect(view().secondsLeft, 900);
        expect(view().canPay, isTrue);
        expect(view().canCancel, isTrue);
        expect(feed.watched, <String>['o-1']);

        page.close();
        time.elapse(Duration.zero);
        expect(feed.watched, isEmpty);
      });
    });

    test('shows a known order at once, but no old countdown', () {
      timed((FakeTime time) {
        open(time, known: pending());
        expect(view().secondsLeft, isNull);
        expect(view().timeIsOver, isFalse);
        reply(time, pending(880));
        expect(view().secondsLeft, 880);
      });
    });

    test('a failure without anything to show can be tried again', () {
      timed((FakeTime time) {
        open(time);
        lose(time);
        expect(state(), const AsyncState<OrderView>.error(NetworkFailure()));
        notifier().refresh();
        expect(state().isLoading, isTrue);
        reply(time, pending());
        expect(view().canPay, isTrue);
      });
    });

    test('recovers by itself when the first load failed', () {
      timed((FakeTime time) {
        open(time, known: pending());
        lose(time);
        expect(view().outdated, isTrue);
        expect(feed.watched, <String>['o-1']);
        feed.send(const OrderFeedConnected());
        time.elapse(Duration.zero);
        reply(time, pending(700));
        expect(view().secondsLeft, 700);
        expect(view().outdated, isFalse);
      });
    });

    test('an order of someone else is an error and is not listened to', () {
      timed((FakeTime time) {
        open(time);
        lose(time, const NotFoundFailure());
        expect(state(), const AsyncState<OrderView>.error(NotFoundFailure()));
        expect(feed.watched, isEmpty);
      });
    });

    test('a failed refresh keeps the order and marks it', () {
      timed((FakeTime time) {
        open(time, answer: pending());
        notifier().refresh();
        lose(time);
        expect(view().outdated, isTrue);
        expect(view().secondsLeft, 900);
        notifier().refresh();
        reply(time, pending(700));
        expect(view().outdated, isFalse);
      });
    });

    test('only the newest load counts', () {
      timed((FakeTime time) {
        open(time, answer: pending());
        notifier().refresh();
        final OrderRequest older = server.last;
        notifier().refresh();
        reply(time, having(OrderStatus.paid));
        older.answer(pending());
        time.elapse(Duration.zero);
        expect(view().order.status, OrderStatus.paid);
      });
    });
  });

  group('the countdown', () {
    test('counts the server\'s seconds and asks again at zero', () {
      timed((FakeTime time) {
        open(time, answer: pending(3));
        time.elapse(const Duration(seconds: 2));
        expect(view().secondsLeft, 1);
        expect(view().canPay, isTrue);
        expect(server.requests, hasLength(1));

        time.elapse(const Duration(seconds: 1));
        expect(view().secondsLeft, 0);
        expect(view().canPay, isFalse);
        expect(view().canCancel, isFalse);
        expect(view().timeIsOver, isTrue);
        expect(server.requests, hasLength(2));

        reply(time, pending(0));
        time.elapse(const Duration(minutes: 5));
        expect(view().timeIsOver, isTrue);
        expect(server.requests, hasLength(2), reason: 'asks once');
      });
    });

    test('goes on when the server still has time left', () {
      timed((FakeTime time) {
        open(time, answer: pending(1));
        time.elapse(const Duration(seconds: 1));
        reply(time, pending(5));
        expect(view().secondsLeft, 5);
        expect(view().timeIsOver, isFalse);
        expect(view().canPay, isTrue);
      });
    });

    test('stays right after the order expired on the server', () {
      timed((FakeTime time) {
        open(time, answer: pending(1));
        time.elapse(const Duration(seconds: 1));
        reply(time, having(OrderStatus.cancelled));
        expect(view().timeIsOver, isTrue);
      });
    });

    test('ends with the payment', () {
      timed((FakeTime time) {
        open(time, answer: pending(5));
        notifier().refresh();
        reply(time, having(OrderStatus.paid));
        expect(view().secondsLeft, isNull);
        time.elapse(const Duration(minutes: 1));
        expect(view().timeIsOver, isFalse);
        expect(server.requests, hasLength(2));
      });
    });
  });

  group('live messages', () {
    test('load the order again', () {
      timed((FakeTime time) {
        open(time, answer: pending());
        hint(time, OrderEvent.paid);
        reply(time, having(OrderStatus.paid));
        expect(view().order.status, OrderStatus.paid);
        expect(server.requests, hasLength(2));
      });
    });

    test('so does a new connection, as messages may be lost', () {
      timed((FakeTime time) {
        open(time, answer: pending());
        feed.send(const OrderFeedConnected());
        time.elapse(Duration.zero);
        expect(server.requests, hasLength(2));
      });
    });

    test('an expired reservation says why, also without an answer', () {
      timed((FakeTime time) {
        open(time, answer: pending());
        hint(time, OrderEvent.reservationExpired);
        lose(time);
        expect(view().timeIsOver, isTrue);
        expect(view().canPay, isFalse);
        notifier().refresh();
        reply(time, having(OrderStatus.cancelled));
        expect(view().timeIsOver, isTrue);
      });
    });

    test('a cancellation elsewhere is not an expired reservation', () {
      timed((FakeTime time) {
        open(time, answer: pending());
        hint(time, OrderEvent.cancelled);
        reply(time, having(OrderStatus.cancelled));
        expect(view().timeIsOver, isFalse);
        expect(view().canPay, isFalse);
      });
    });

    test('a failed payment on another device is explained', () {
      timed((FakeTime time) {
        open(time, answer: pending());
        hint(time, OrderEvent.paymentFailed);
        reply(time, pending(500));
        expect(view().problem, OrderProblem.paymentFailed);
        expect(view().canPay, isTrue);
      });
    });
  });

  group('paying', () {
    test('waits for the answer', () {
      timed((FakeTime time) {
        open(time, answer: pending());
        notifier().pay();
        expect(view().action, OrderAction.paying);
        expect(view().order.status, OrderStatus.pending);
        expect(view().canPay, isFalse);
        expect(view().canCancel, isFalse);

        reply(time, having(OrderStatus.paid));
        expect(view().action, isNull);
        expect(view().order.status, OrderStatus.paid);
        expect(view().problem, isNull);
      });
    });

    test('happens once, whatever is tapped meanwhile', () {
      timed((FakeTime time) {
        open(time, answer: pending());
        notifier()
          ..pay()
          ..pay()
          ..cancel();
        time.flushMicrotasks();
        expect(server.requests.map((OrderRequest r) => r.call), <String>[
          'fetch o-1',
          'pay o-1',
        ]);
      });
    });

    test('a load from before does not bring the unpaid order back', () {
      timed((FakeTime time) {
        open(time, answer: pending());
        notifier().refresh();
        final OrderRequest before = server.last;
        notifier().pay();
        reply(time, having(OrderStatus.paid));
        before.answer(pending());
        time.elapse(Duration.zero);
        expect(view().order.status, OrderStatus.paid);
      });
    });

    test('a message meanwhile loads the order afterwards', () {
      timed((FakeTime time) {
        open(time, answer: pending());
        notifier().pay();
        hint(time, OrderEvent.paid);
        expect(server.last.call, 'pay o-1');
        reply(time, having(OrderStatus.paid));
        expect(server.last.call, 'fetch o-1');
      });
    });

    test('is a success when only the reply was lost', () {
      timed((FakeTime time) {
        open(time, answer: pending());
        notifier().pay();
        lose(time);
        expect(view().action, OrderAction.paying);
        reply(time, having(OrderStatus.paid));
        expect(view().action, isNull);
        expect(view().problem, isNull);
        expect(view().order.status, OrderStatus.paid);
      });
    });

    test('can be tried again after a failure', () {
      timed((FakeTime time) {
        open(time, answer: pending());
        notifier().pay();
        lose(time, const ServerFailure());
        reply(time, pending(600));
        expect(view().problem, OrderProblem.paymentFailed);
        expect(view().canPay, isTrue);

        notifier().pay();
        expect(view().problem, isNull);
        reply(time, having(OrderStatus.paid));
        expect(view().problem, isNull);
      });
    });

    test('does not guess when the result is not known', () {
      timed((FakeTime time) {
        open(time, answer: pending());
        notifier().pay();
        lose(time);
        lose(time);
        expect(view().problem, OrderProblem.paymentUnknown);
        expect(view().outdated, isTrue);
        expect(view().canPay, isTrue);

        notifier().refresh();
        reply(time, pending(600));
        expect(view().problem, OrderProblem.paymentFailed);
        notifier().refresh();
        reply(time, having(OrderStatus.paid));
        expect(view().problem, isNull);
      });
    });

    test('too late says that the time is over', () {
      timed((FakeTime time) {
        open(time, answer: pending());
        notifier().pay();
        lose(time, const ConflictFailure());
        reply(time, pending(0));
        expect(view().timeIsOver, isTrue);
        expect(view().problem, isNull);
      });
    });

    test('does not call the time over while the answer is on its way', () {
      timed((FakeTime time) {
        open(time, answer: pending(2));
        notifier().pay();
        time.elapse(const Duration(seconds: 5));
        expect(view().timeIsOver, isFalse);
        expect(view().action, OrderAction.paying);
        expect(server.last.call, 'pay o-1');
        lose(time);
        lose(time);
        expect(view().problem, OrderProblem.paymentUnknown);
        expect(view().timeIsOver, isTrue);
        expect(view().canPay, isFalse);
      });
    });

    test('goes on when the page is closed', () {
      timed((FakeTime time) {
        open(time, answer: pending());
        notifier().pay();
        page.close();
        time.elapse(Duration.zero);
        page = container.listen(orderNotifierProvider('o-1'), (_, _) {});
        time.elapse(Duration.zero);
        expect(view().action, OrderAction.paying);
        reply(time, having(OrderStatus.paid));
        expect(view().order.status, OrderStatus.paid);
        expect(server.requests, hasLength(2));
      });
    });
  });

  group('paying on the checkout screen', () {
    const SheetPayment session = SheetPayment(
      publicKey: 'public',
      clientSecret: 'secret',
    );
    setUp(() => server.session = const Right(session));

    /// Taps Pay and leaves the checkout screen with [result].
    void pay(FakeTime time, PaymentSheetResult result) {
      notifier().pay();
      time.flushMicrotasks();
      sheet.close(result);
      time.flushMicrotasks();
    }

    int loads() => server.requests.length;

    test('opens it with the keys of the server, and pays nothing itself', () {
      timed((FakeTime time) {
        open(time, answer: pending());
        notifier()
          ..pay()
          ..pay();
        time.flushMicrotasks();
        expect(sheet.opened, <SheetPayment>[session]);
        expect(server.sessions, 1);
        expect(view().action, OrderAction.paying);
        expect(loads(), 1);
      });
    });

    test('is paid only when the server says so', () {
      timed((FakeTime time) {
        open(time, answer: pending());
        pay(time, PaymentSheetResult.completed);
        expect(view().action, OrderAction.confirming);
        expect(view().canPay, isFalse);
        reply(time, pending(800));
        expect(view().action, OrderAction.confirming);
        expect(view().order.status, OrderStatus.pending);

        time.elapse(const Duration(seconds: 2));
        expect(loads(), 3);
        reply(time, having(OrderStatus.paid));
        expect(view().action, isNull);
        expect(view().problem, isNull);
        expect(view().order.status, OrderStatus.paid);
        time.elapse(const Duration(minutes: 1));
        expect(loads(), 3);
      });
    });

    test('a live message ends the wait early', () {
      timed((FakeTime time) {
        open(time, answer: pending());
        pay(time, PaymentSheetResult.completed);
        reply(time, pending());
        hint(time, OrderEvent.paid);
        expect(loads(), 3);
        reply(time, having(OrderStatus.paid));
        expect(view().order.status, OrderStatus.paid);
      });
    });

    test('a message during a load asks once more', () {
      timed((FakeTime time) {
        open(time, answer: pending());
        pay(time, PaymentSheetResult.completed);
        hint(time, OrderEvent.paid);
        reply(time, pending());
        expect(loads(), 3);
      });
    });

    /// Until the page stops to wait.
    void waitInVain(FakeTime time, {int seconds = 700}) {
      for (int i = 0; i < 20 && view().action != null; i++) {
        reply(time, pending(seconds));
        time.elapse(const Duration(seconds: 2));
      }
    }

    test('that is not confirmed in time cannot be paid again', () {
      timed((FakeTime time) {
        open(time, answer: pending());
        pay(time, PaymentSheetResult.completed);
        waitInVain(time);
        expect(view().problem, OrderProblem.paymentUnconfirmed);
        expect(view().canPay, isFalse);
        expect(view().canCancel, isFalse);
        final int before = server.sessions;
        notifier().pay();
        time.flushMicrotasks();
        expect(server.sessions, before);

        hint(time, OrderEvent.paid);
        reply(time, having(OrderStatus.paid));
        expect(view().problem, isNull);
        expect(view().order.status, OrderStatus.paid);
      });
    });

    test('is still known when the customer comes back to the page', () {
      timed((FakeTime time) {
        open(time, answer: pending());
        pay(time, PaymentSheetResult.completed);
        waitInVain(time);
        page.close();
        time.elapse(const Duration(seconds: 5));
        page = container.listen(orderNotifierProvider('o-1'), (_, _) {});
        time.elapse(Duration.zero);
        expect(view().problem, OrderProblem.paymentUnconfirmed);

        page.close();
        notifier().refresh();
        reply(time, having(OrderStatus.paid));
        time.elapse(Duration.zero);
        expect(feed.watched, isEmpty, reason: 'nothing to wait for');
      });
    });

    test('without a connection is not confirmed, and not failed', () {
      timed((FakeTime time) {
        open(time, answer: pending());
        pay(time, PaymentSheetResult.completed);
        for (int i = 0; i < 20 && view().action != null; i++) {
          lose(time);
          time.elapse(const Duration(seconds: 2));
        }
        expect(view().problem, OrderProblem.paymentUnconfirmed);
        expect(view().outdated, isTrue);
      });
    });

    test('that is not finished can be paid again', () {
      timed((FakeTime time) {
        open(time, answer: pending());
        pay(time, PaymentSheetResult.pending);
        waitInVain(time);
        expect(view().problem, OrderProblem.paymentPending);
        expect(view().canPay, isTrue);
      });
    });

    test('too late for the order speaks of a refund', () {
      timed((FakeTime time) {
        open(time, answer: pending());
        pay(time, PaymentSheetResult.completed);
        waitInVain(time, seconds: 1);
        reply(time, having(OrderStatus.cancelled));
        expect(view().problem, OrderProblem.paymentTooLate);
      });
    });

    test('closing it is no problem, and it can be opened again', () {
      timed((FakeTime time) {
        open(time, answer: pending());
        pay(time, PaymentSheetResult.closed);
        expect(view().action, OrderAction.checking);
        expect(view().canPay, isFalse);
        reply(time, pending(500));
        for (int i = 0; i < 3; i++) {
          time.elapse(const Duration(seconds: 2));
          if (view().action != null) reply(time, pending(500));
        }
        expect(view().action, isNull);
        expect(view().problem, isNull);
        expect(view().secondsLeft, isNotNull);
        expect(view().canPay, isTrue);
        notifier().pay();
        time.flushMicrotasks();
        expect(sheet.opened, hasLength(2));
      });
    });

    test('closing it after paying does not offer to pay again', () {
      timed((FakeTime time) {
        open(time, answer: pending());
        pay(time, PaymentSheetResult.closed);
        reply(time, pending());
        expect(view().canPay, isFalse);
        hint(time, OrderEvent.paid);
        reply(time, having(OrderStatus.paid));
        expect(view().action, isNull);
        expect(view().problem, isNull);
        expect(view().order.status, OrderStatus.paid);
      });
    });

    test('an order that turns out to be paid is no problem', () {
      timed((FakeTime time) {
        server.session = const Left(ConflictFailure());
        open(time, answer: pending());
        notifier().pay();
        reply(time, having(OrderStatus.paid));
        expect(sheet.opened, isEmpty);
        expect(view().problem, isNull);
        expect(view().order.status, OrderStatus.paid);
      });
    });

    test('a refused card can be tried again', () {
      timed((FakeTime time) {
        open(time, answer: pending());
        pay(time, PaymentSheetResult.failed);
        reply(time, pending(500));
        expect(view().problem, OrderProblem.paymentFailed);
        expect(view().canPay, isTrue);
      });
    });

    test('a failure of the screen does not hide a payment', () {
      timed((FakeTime time) {
        open(time, answer: pending());
        pay(time, PaymentSheetResult.failed);
        reply(time, having(OrderStatus.paid));
        expect(view().problem, isNull);
        expect(view().order.status, OrderStatus.paid);
      });
    });

    test('does not open when the payment did not start', () {
      timed((FakeTime time) {
        server.session = const Left(NetworkFailure());
        open(time, answer: pending());
        notifier().pay();
        lose(time);
        expect(sheet.opened, isEmpty);
        expect(view().problem, OrderProblem.paymentFailed);

        server.session = const Left(ConflictFailure());
        notifier().pay();
        reply(time, pending());
        expect(view().problem, OrderProblem.paymentRefused);

        notifier().pay();
        reply(time, pending(0));
        expect(view().problem, isNull);
        expect(view().timeIsOver, isTrue);
      });
    });

    test('ends with the login', () {
      timed((FakeTime time) {
        open(time, answer: pending());
        pay(time, PaymentSheetResult.completed);
        reply(time, pending());
        login.become(null);
        time.elapse(const Duration(minutes: 1));
        expect(state().isLoading, isTrue);
        expect(loads(), 2);
      });
    });
  });

  group('cancelling', () {
    test('is not an expired reservation', () {
      timed((FakeTime time) {
        open(time, answer: pending());
        notifier().cancel();
        expect(view().action, OrderAction.cancelling);
        reply(time, having(OrderStatus.cancelled));
        expect(view().order.status, OrderStatus.cancelled);
        expect(view().timeIsOver, isFalse);
      });
    });

    test('says so when the order was paid already', () {
      timed((FakeTime time) {
        open(time, answer: pending());
        notifier().cancel();
        lose(time, const ConflictFailure());
        reply(time, having(OrderStatus.paid));
        expect(view().problem, OrderProblem.cancelTooLate);
      });
    });

    test('that failed or is not known says so', () {
      timed((FakeTime time) {
        open(time, answer: pending());
        notifier().cancel();
        lose(time);
        lose(time);
        expect(view().problem, OrderProblem.cancelUnknown);
        notifier().cancel();
        lose(time);
        reply(time, pending());
        expect(view().problem, OrderProblem.cancelFailed);
      });
    });
  });

  test('the next customer starts without the last one\'s order', () {
    timed((FakeTime time) {
      open(time, answer: pending());
      notifier().pay();
      time.flushMicrotasks();
      final OrderRequest payment = server.last;
      login.become(null);
      time.elapse(Duration.zero);
      expect(state().isLoading, isTrue);
      expect(feed.watched, isEmpty);
      login.become(_sessionOf('bob'));
      time.elapse(Duration.zero);
      payment.answer(having(OrderStatus.paid));
      time.elapse(Duration.zero);
      expect(state().isLoading, isTrue);
      expect(server.last.call, 'fetch o-1');
    });
  });
}
