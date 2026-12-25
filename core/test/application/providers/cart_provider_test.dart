import 'dart:async';

import 'package:core/core.dart';
import 'package:fpdart/fpdart.dart';
import 'package:riverpod/riverpod.dart';
import 'package:test/test.dart';

import '../../support/fake_auth_repository.dart';
import '../../support/fake_cart_repository.dart';
import '../../support/fake_product_repository.dart';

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
  late FakeCartRepository server;
  late FakeProductRepository shop;
  late Map<String, Product> products;
  late ProviderContainer container;

  CartNotifier notifier() => container.read(cartNotifierProvider.notifier);
  AsyncState<Cart> state() => container.read(cartNotifierProvider);

  /// What is on screen, such as `1x2` for two units of product 1.
  List<String> shown() => <String>[
    for (final CartLine l in state().dataOrNull!.lines)
      '${l.item.productId.substring(2)}x${l.quantity}',
  ];

  setUp(() {
    login = FakeAuthRepository()..current = _sessionOf('alice');
    server = FakeCartRepository();
    products = <String, Product>{
      for (int n = 1; n <= 3; n++) 'p-$n': productOf(n),
    };
    shop = FakeProductRepository()
      ..onFetch = (String id) async {
        final Product? product = products[id];
        return product == null ? const Left(NotFoundFailure()) : Right(product);
      };
    container = ProviderContainer(
      overrides: <Override>[
        authRepositoryProvider.overrideWithValue(login),
        cartRepositoryProvider.overrideWithValue(server),
        productRepositoryProvider.overrideWithValue(shop),
      ],
    );
    addTearDown(container.dispose);
  });

  Future<void> open() async {
    container.listen(cartNotifierProvider, (_, _) {});
    await pumpEventQueue();
  }

  group('loading', () {
    test('shows the products of the cart by name', () async {
      server
        ..put(3, 1)
        ..put(1, 2);
      container.listen(cartNotifierProvider, (_, _) {});
      expect(state().isLoading, isTrue);
      await pumpEventQueue();

      expect(shown(), <String>['1x2', '3x1']);
      expect(state().dataOrNull!.totals.single.amount, '5.00');
      expect(state().dataOrNull!.outdated, isFalse);
    });

    test('an empty cart has no lines', () async {
      await open();
      expect(shown(), isEmpty);
    });

    test('a failure without anything to show can be tried again', () async {
      server
        ..put(1, 2)
        ..refusal = const NetworkFailure();
      await open();
      expect(state(), const AsyncState<Cart>.error(NetworkFailure()));

      server.refusal = null;
      expect(await notifier().refresh(), isNull);
      expect(shown(), <String>['1x2']);
    });

    test('a failed refresh keeps the cart and marks it', () async {
      server.put(1, 2);
      await open();
      server.refusal = const NetworkFailure();
      expect(await notifier().refresh(), isA<NetworkFailure>());
      expect(shown(), <String>['1x2']);
      expect(state().dataOrNull!.outdated, isTrue);

      server.refusal = null;
      await notifier().refresh();
      expect(state().dataOrNull!.outdated, isFalse);
    });

    test('a product that is gone stays as a line without a product', () async {
      server
        ..put(9, 1)
        ..put(1, 2);
      await open();
      expect(shown(), <String>['1x2', '9x1']);
      expect(state().dataOrNull!.lines.last.product, isNull);
      expect(state().dataOrNull!.isTotalComplete, isFalse);
    });

    test('a product that does not load is shown as last seen', () async {
      server.put(1, 2);
      shop
        ..onFetch = ((_) async => const Left(NetworkFailure()))
        ..remembered['p-1'] = productOf(1);
      await open();
      expect(shown(), <String>['1x2']);
      expect(state().dataOrNull!.outdated, isTrue);
    });

    test('without anything known about a product the page fails', () async {
      server.put(1, 2);
      shop.onFetch = (_) async => const Left(NetworkFailure());
      await open();
      expect(state(), const AsyncState<Cart>.error(NetworkFailure()));
    });

    test('two refreshes at once ask the server once', () async {
      await open();
      server.calls.clear();
      await Future.wait(<Future<Failure?>>[
        notifier().refresh(),
        notifier().refresh(),
      ]);
      expect(server.calls, <String>['list']);
    });
  });

  group('changing a quantity', () {
    setUp(() async {
      server
        ..put(1, 1)
        ..put(2, 2);
      await open();
      server.calls.clear();
    });

    test('shows at once, before the server answers', () async {
      server.hold();
      final Future<Failure?> change = notifier().setQuantity('i-1', 3);
      expect(shown(), <String>['1x3', '2x2']);
      expect(state().dataOrNull!.totals.single.amount, '7.00');

      await server.release();
      expect(await change, isNull);
      expect(shown(), <String>['1x3', '2x2']);
      expect(server.calls, <String>['set i-1 3']);
    });

    test('goes back when the server refuses, and says why', () async {
      server
        ..hold()
        ..refusal = const ServerFailure();
      final Future<Failure?> change = notifier().setQuantity('i-1', 3);
      await server.release();
      expect(await change, isA<ServerFailure>());
      expect(shown(), <String>['1x1', '2x2']);
    });

    test('quick taps become one more request, with the last one', () async {
      server.hold();
      final List<Future<Failure?>> taps = <Future<Failure?>>[
        notifier().setQuantity('i-1', 2),
      ];
      await pumpEventQueue();
      taps
        ..add(notifier().setQuantity('i-1', 3))
        ..add(notifier().setQuantity('i-1', 4))
        ..add(notifier().setQuantity('i-1', 5));
      expect(shown().first, '1x5');
      await server.release();
      expect(await Future.wait(taps), everyElement(isNull));
      expect(server.calls, <String>['set i-1 2', 'set i-1 5']);
      expect(shown().first, '1x5');
    });

    test('going back also drops the taps that followed', () async {
      server
        ..hold()
        ..refusal = const ServerFailure();
      final Future<Failure?> first = notifier().setQuantity('i-1', 2);
      await pumpEventQueue();
      final Future<Failure?> second = notifier().setQuantity('i-1', 3);
      await server.release();
      expect(await first, isA<ServerFailure>());
      expect(await second, isNull, reason: 'one message is enough');
      expect(shown().first, '1x1');
      expect(server.calls, isNot(contains('set i-1 3')));
    });

    test('is no failure when only the reply was lost', () async {
      server.losesReplies = true;
      expect(await notifier().setQuantity('i-1', 3), isNull);
      expect(shown().first, '1x3');
    });

    test('a refresh on its way does not undo it on screen', () async {
      server.hold();
      final Future<Failure?> refresh = notifier().refresh();
      await pumpEventQueue();
      final Future<Failure?> change = notifier().setQuantity('i-1', 4);
      final List<String> seen = <String>[];
      container.listen(cartNotifierProvider, (_, _) => seen.add(shown().first));
      await server.release();
      await refresh;
      await change;
      expect(seen, everyElement('1x4'));
      expect(shown().first, '1x4');
      expect(server.calls, <String>['list', 'set i-1 4']);
    });

    test('never asks for more than there are', () async {
      final Failure? failure = await notifier().setQuantity('i-1', 6);
      expect(failure!.userMessage, AppStrings.cart.limit(5));
      expect(shown().first, '1x1');
      expect(server.calls, isEmpty);
    });

    test('an item that another device removed disappears', () async {
      server
        ..stored = <CartItem>[server.stored.last]
        ..changeRefusal = const NotFoundFailure();
      expect(await notifier().setQuantity('i-1', 2), isA<NotFoundFailure>());
      expect(shown(), <String>['2x2']);
    });
  });

  group('removing', () {
    setUp(() async {
      server
        ..put(1, 1)
        ..put(9, 2);
      await open();
      server.calls.clear();
    });

    test('takes the line away at once', () async {
      server.hold();
      final Future<Failure?> removal = notifier().remove('i-1');
      expect(shown(), <String>['9x2']);
      await server.release();
      expect(await removal, isNull);
      expect(server.stored.single.id, 'i-9');
    });

    test('works for a product that is gone', () async {
      expect(await notifier().remove('i-9'), isNull);
      expect(shown(), <String>['1x1']);
    });

    test('is done although an earlier change was refused', () async {
      server
        ..hold()
        ..changeRefusal = const ServerFailure();
      final Future<Failure?> change = notifier().setQuantity('i-1', 2);
      await pumpEventQueue();
      final Future<Failure?> removal = notifier().remove('i-1');
      unawaited(change.whenComplete(() => server.changeRefusal = null));
      await server.release();
      expect(await change, isA<ServerFailure>());
      expect(await removal, isNull);
      expect(shown(), <String>['9x2']);
      expect(server.stored.single.id, 'i-9');
    });

    test('brings the line back when the server refuses', () async {
      server.refusal = const ServerFailure();
      expect(await notifier().remove('i-1'), isA<ServerFailure>());
      expect(shown(), <String>['1x1', '9x2']);
    });

    test('is no failure when the item was gone already', () async {
      server
        ..stored = <CartItem>[server.stored.last]
        ..changeRefusal = const NotFoundFailure();
      expect(await notifier().remove('i-1'), isNull);
      expect(shown(), <String>['9x2']);
    });
  });

  group('adding', () {
    test('puts a new product into the cart', () async {
      server.put(2, 1);
      await open();
      expect(await notifier().add(products['p-1']!, 3), isNull);
      expect(shown(), <String>['1x3', '2x1']);
      expect(server.calls, <String>['list', 'add p-1 3']);
    });

    test('adds to what is there, up to the available units', () async {
      server.put(1, 2);
      await open();
      expect(await notifier().add(products['p-1']!, 3), isNull);
      expect(shown(), <String>['1x5']);

      final Failure? failure = await notifier().add(products['p-1']!, 1);
      expect(failure!.userMessage, AppStrings.cart.limit(5));
      expect(server.calls.last, 'add p-1 3');
    });

    test('knows the cart before it checks the limit', () async {
      server
        ..put(1, 4)
        ..hold();
      container.listen(cartNotifierProvider, (_, _) {});
      final Future<Failure?> adding = notifier().add(products['p-1']!, 2);
      await server.release();
      expect((await adding)!.userMessage, AppStrings.cart.limit(5));
      expect(server.calls, <String>['list']);
    });

    test('loads the cart first when that failed before', () async {
      server.refusal = const NetworkFailure();
      await open();
      expect(await notifier().add(products['p-1']!, 1), isA<NetworkFailure>());
      expect(server.calls, isNot(contains('add p-1 1')));

      server.refusal = null;
      expect(await notifier().add(products['p-1']!, 1), isNull);
      expect(shown(), <String>['1x1']);
    });

    test('is done when only the reply was lost', () async {
      await open();
      server.losesReplies = true;
      expect(await notifier().add(products['p-1']!, 2), isNull);
      expect(shown(), <String>['1x2']);
      expect(
        server.calls.where((String c) => c.startsWith('add')),
        hasLength(1),
      );
    });

    group('after the connection was lost with the reply', () {
      setUp(() async {
        await open();
        server.losesConnection = true;
        expect(
          await notifier().add(products['p-1']!, 1),
          isA<NetworkFailure>(),
        );
        expect(server.stored.single.quantity, 1);
      });

      void reconnect() => server
        ..losesConnection = false
        ..refusal = null
        ..calls.clear();

      test('trying again does not add twice', () async {
        expect(
          await notifier().add(products['p-1']!, 1),
          isA<NetworkFailure>(),
        );
        reconnect();
        expect(await notifier().add(products['p-1']!, 1), isNull);
        expect(shown(), <String>['1x1']);
        expect(server.calls, <String>['list']);
      });

      test('another quantity first shows what is there now', () async {
        reconnect();
        expect(
          await notifier().add(products['p-1']!, 2),
          isA<ConflictFailure>(),
        );
        expect(shown(), <String>['1x1']);
        expect(await notifier().add(products['p-1']!, 2), isNull);
        expect(shown(), <String>['1x3']);
      });

      test('adding more after a refresh is a new wish', () async {
        reconnect();
        await notifier().refresh();
        expect(shown(), <String>['1x1']);
        expect(await notifier().add(products['p-1']!, 1), isNull);
        expect(shown(), <String>['1x2']);
      });
    });

    test('says why it failed', () async {
      server.put(1, 1);
      await open();
      server.refusal = const NotFoundFailure();
      expect(await notifier().add(products['p-1']!, 2), isA<NotFoundFailure>());
      expect(shown(), <String>['1x1']);
    });

    test('goes on when the product page is closed', () async {
      server.hold();
      final ProviderSubscription<AsyncState<Cart>> page = container.listen(
        cartNotifierProvider,
        (_, _) {},
      );
      final Future<Failure?> adding = notifier().add(products['p-1']!, 1);
      page.close();
      await pumpEventQueue();
      await server.release();
      expect(await adding, isNull);
      await open();
      expect(shown(), <String>['1x1']);
    });
  });

  group('another customer', () {
    test('never sees the cart of the one before', () async {
      server.put(1, 2);
      await open();
      login.become(null);
      await pumpEventQueue();
      expect(state().isLoading, isTrue);

      server.stored = <CartItem>[];
      login.become(_sessionOf('bob'));
      await pumpEventQueue();
      expect(shown(), isEmpty);
    });

    test('is not affected by changes that were still waiting', () async {
      server.put(1, 1);
      await open();
      server.hold();
      unawaited(notifier().setQuantity('i-1', 2));
      await pumpEventQueue();
      unawaited(notifier().setQuantity('i-1', 3));
      unawaited(notifier().add(products['p-2']!, 1));

      login
        ..become(null)
        ..become(_sessionOf('bob'));
      server.calls.clear();
      await server.release();
      await pumpEventQueue();
      expect(server.calls, <String>['list']);
    });

    test('a renewed login of the same customer keeps the cart', () async {
      server.put(1, 1);
      await open();
      server.calls.clear();
      login.become(_sessionOf('alice'));
      await pumpEventQueue();
      expect(shown(), <String>['1x1']);
      expect(server.calls, isEmpty);
    });
  });
}
