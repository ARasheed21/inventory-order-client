import 'dart:async';

import 'package:core/core.dart';
import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';
import 'package:test/test.dart';

import '../support/fake_backend.dart';

/// The services as `main()` of a client gets them.
void main() {
  late FakeBackend backend;
  late InMemoryCredentialStorage storage;

  setUp(() {
    backend = FakeBackend();
    storage = InMemoryCredentialStorage();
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
            ? const Reply(200, <String, Object?>{'content': <Object?>[]})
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

    expect((await getIt<OrderRepository>().listOrders()).isRight(), isTrue);
    expect(backend.count('POST /api/auth/refresh'), 1);
    expect((await storage.load())?.refreshToken, 'refresh-2');
  });

  group('a request of the last customer', () {
    late Future<Either<Failure, List<OrderSummary>>> orders;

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
            'roles': <String>['ROLE_CUSTOMER'],
          }),
        );
      await start();
      orders = getIt<OrderRepository>().listOrders();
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
          'content': <Object?>[
            <String, Object?>{'id': 'o-alice', 'status': 'PAID'},
          ],
        }),
      );

      expect((await orders).isLeft(), isTrue);
      backend.on('GET /api/orders', (_) => offline());
      expect((await getIt<OrderRepository>().listOrders()).isLeft(), isTrue);
    });
  });
}
