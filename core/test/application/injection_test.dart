import 'dart:async';

import 'package:core/core.dart';
import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:fpdart/fpdart.dart' hide Order;
import 'package:test/test.dart';

import '../support/fake_backend.dart';
import '../support/saved.dart';

/// The services as `main()` of a client gets them.
void main() {
  late FakeBackend backend;
  late InMemoryCredentialStorage storage;
  late SavedDatabase phone;

  setUp(() {
    backend = FakeBackend();
    storage = InMemoryCredentialStorage();
    phone = SavedDatabase(NativeDatabase.memory());
    addTearDown(() async {
      await pumpEventQueue();
      await phone.close();
    });
  });
  tearDown(getIt.reset);

  Future<void> start() => configureCore(
    config: EnvironmentConfig.fromEnvironment(
      lookup: const <String, String>{
        'API_BASE_URL': 'http://test/api',
        'WS_URL': 'ws://test/api/ws/websocket',
        'APP_ENV': 'dev',
      },
    ),
    credentialStore: storage,
    savedData: phone,
    onDioBuilt: (Dio dio) => dio.httpClientAdapter = backend,
  );

  test('a first start is logged out', () async {
    await start();

    expect(getIt<AuthRepository>().current, isNull);
    expect(backend.requests, isEmpty);
  });

  test('other repositories use and renew the restored login', () async {
    await storage.save(
      Session(
        userId: 'u-1',
        username: 'alice',
        role: Role.customer,
        accessToken: 'access-1',
        refreshToken: 'refresh-1',
        accessExpiresAt: DateTime.utc(2030),
      ),
    );
    backend
      ..on(
        'GET /api/orders',
        (SeenRequest request) => request.authorization == 'Bearer access-2'
            ? const Reply(200, <String, Object?>{
                'content': <Object?>[],
                'page': 0,
                'size': 20,
                'total': 0,
              })
            : const Reply(401, <String, Object?>{'message': 'expired'}),
      )
      ..on(
        'POST /api/auth/refresh',
        (_) => const Reply(200, <String, Object?>{
          'accessToken': 'access-2',
          'refreshToken': 'refresh-2',
          'expiresIn': 900,
        }),
      );

    await start();
    expect(getIt<AuthRepository>().current?.username, 'alice');

    expect((await getIt<OrderRepository>().list()).isRight(), isTrue);
    expect(backend.count('POST /api/auth/refresh'), 1);
    expect((await storage.load())?.refreshToken, 'refresh-2');
  });

  group('a request of the last customer', () {
    late Future<Either<Failure, OrderPage>> orders;

    /// Alice asks for her orders and logs out, then Bob logs in.
    Future<void> aliceThenBob(Completer<Reply> late) async {
      await storage.save(
        Session(
          userId: 'u-1',
          username: 'alice',
          role: Role.customer,
          accessToken: 'access-alice',
          refreshToken: 'refresh-alice',
          accessExpiresAt: DateTime.utc(2030),
        ),
      );
      backend
        ..on('GET /api/orders', (_) => late.future)
        ..on('POST /api/auth/logout', (_) => const Reply(204))
        ..on(
          'POST /api/auth/login',
          (_) => const Reply(200, <String, Object?>{
            'accessToken': 'access-bob',
            'refreshToken': 'refresh-bob',
            'expiresIn': 900,
          }),
        )
        ..on(
          'GET /api/auth/me',
          (_) => const Reply(200, <String, Object?>{
            'userId': 'u-2',
            'username': 'bob',
            'email': 'bob@example.com',
            'roles': <String>['ROLE_CUSTOMER'],
          }),
        );
      await start();
      orders = getIt<OrderRepository>().list();
      await pumpEventQueue();
      await getIt<AuthRepository>().logout();
      await getIt<AuthRepository>().login('bob', 'pw');
    }

    test('is not repeated as the next one', () async {
      final Completer<Reply> late = Completer<Reply>();
      await aliceThenBob(late);
      late.complete(const Reply(401, <String, Object?>{'message': 'expired'}));

      expect((await orders).isLeft(), isTrue);
      expect(backend.count('GET /api/orders'), 1);
      expect(getIt<AuthRepository>().current?.username, 'bob');
    });

    test('leaves nothing in the cache of the next one', () async {
      final Completer<Reply> late = Completer<Reply>();
      await aliceThenBob(late);
      late.complete(
        const Reply(200, <String, Object?>{
          // Complete, or it would be refused for another reason.
          'content': <Object?>[
            <String, Object?>{
              'id': 'o-alice',
              'customerId': 'alice',
              'status': 'PAID',
              'totalAmount': 1,
              'currency': 'EGP',
              'createdAt': '2026-12-25T18:00:00Z',
              'reservedUntil': '2026-12-25T18:15:00Z',
              'reservationSecondsRemaining': 0,
              'items': <Object?>[],
              'shippingAddress': <String, Object?>{
                'street': 'Tahrir Street 1',
                'city': 'Cairo',
                'country': 'EG',
              },
            },
          ],
          'page': 0,
          'size': 20,
          'total': 1,
        }),
      );

      expect((await orders).isLeft(), isTrue);
      expect(getIt<OrderRepository>().known('o-alice'), isNull);
      expect(await getIt<OrderRepository>().saved(), isEmpty);
    });
  });

  group('data on the phone', () {
    /// Alice is logged in and has loaded an order and a product before.
    Future<void> aliceStarts() async {
      await storage.save(
        Session(
          userId: 'u-1',
          username: 'alice',
          role: Role.customer,
          accessToken: 'access-1',
          refreshToken: 'refresh-1',
          accessExpiresAt: DateTime.utc(2030),
        ),
      );
      await phone.saveOrders('u-1', <Order>[orderPlaced(DateTime.utc(2026))]);
      await phone.saveProducts('u-1', <Product>[lamp()]);
      await start();
    }

    Future<void> expectNothingLeft() async {
      expect(await phone.orders('u-1'), isEmpty);
      expect(await phone.products('u-1'), isEmpty);
    }

    test('is there after a restart', () async {
      await aliceStarts();
      expect(await getIt<OrderRepository>().saved(), hasLength(1));
      expect(
        await getIt<ProductRepository>().saved(const ProductFilter()),
        <Product>[lamp()],
      );
    });

    test('is deleted when the customer signs out', () async {
      backend.on('POST /api/auth/logout', (_) => offline());
      await aliceStarts();
      await getIt<OrderRepository>().saved();
      await getIt<AuthRepository>().logout();

      expect(getIt<OrderRepository>().known('o-1'), isNull);
      await expectNothingLeft();
    });

    test('is deleted when the login expires', () async {
      backend
        ..on('GET /api/orders', (_) => apiError(401, 'expired'))
        ..on('POST /api/auth/refresh', (_) => apiError(401, 'expired'));
      await aliceStarts();
      await getIt<OrderRepository>().list();

      expect(getIt<AuthRepository>().current, isNull);
      await expectNothingLeft();
    });

    test('that an earlier login left behind is deleted at the start', () async {
      await phone.saveOrders('u-1', <Order>[orderPlaced(DateTime.utc(2026))]);
      await start();
      await pumpEventQueue();

      await expectNothingLeft();
    });

    test('that an earlier login left behind is deleted by the next', () async {
      backend.on(
        'POST /api/auth/register',
        (_) => const Reply(201, <String, Object?>{
          'username': 'bob',
          'accessToken': 'access-bob',
          'refreshToken': 'refresh-bob',
          'expiresIn': 900,
        }),
      );
      await start();
      await phone.saveOrders('u-1', <Order>[orderPlaced(DateTime.utc(2026))]);
      await getIt<AuthRepository>().register(
        'bob',
        'bob@example.com',
        'Secr3tPwd1',
      );

      expect(getIt<AuthRepository>().current?.username, 'bob');
      expect(await getIt<OrderRepository>().saved(), isEmpty);
      await expectNothingLeft();
    });
  });
}
