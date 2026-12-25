import 'package:core/core.dart';
import 'package:dio/dio.dart';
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
}
