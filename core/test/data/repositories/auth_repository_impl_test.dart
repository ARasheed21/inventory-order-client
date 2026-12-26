import 'dart:async';

import 'package:core/infrastructure/config/env_config.dart';
import 'package:core/data/cache/read_cache.dart';
import 'package:core/data/cache/saved_data.dart';
import 'package:core/data/network/api_http_client.dart';
import 'package:core/data/repositories/auth_repository_impl.dart';
import 'package:core/domain/entities/profile.dart';
import 'package:core/domain/entities/session.dart';
import 'package:core/domain/failures.dart';
import 'package:core/domain/resource_key.dart';
import 'package:core/infrastructure/security/credential_storage.dart';
import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';
import 'package:test/test.dart';

import '../../support/fake_backend.dart';

const Duration _limit = Duration(seconds: 3);

final Session _stored = Session(
  userId: 'u-1',
  username: 'alice',
  role: Role.customer,
  accessToken: 'access-1',
  refreshToken: 'refresh-1',
  accessExpiresAt: DateTime.utc(2030),
);

Reply _tokens(int n) => Reply(200, <String, Object?>{
  'accessToken': 'access-$n',
  'refreshToken': 'refresh-$n',
  'expiresIn': 900,
});

const Reply _alice = Reply(200, <String, Object?>{
  'userId': 'u-1',
  'username': 'alice',
  'email': 'alice@example.com',
  'roles': <String>['ROLE_CUSTOMER'],
});

/// Wires the repository to its own Dio and to a second one, like the app.
final class _Harness implements SessionCredentials {
  _Harness({CredentialStorage? storage})
    : storage = storage ?? InMemoryCredentialStorage() {
    final EnvironmentConfig config = EnvironmentConfig.fromEnvironment(
      lookup: const <String, String>{
        'API_BASE_URL': 'http://test/api',
        'WS_URL': 'ws://test/api/ws/websocket',
        'APP_ENV': 'dev',
      },
    );
    Dio build() => buildDio(
      config: config,
      credentials: this,
      onDioBuilt: (Dio dio) => dio.httpClientAdapter = backend,
    );
    repository = AuthRepositoryImpl(
      dio: build(),
      credentialStore: this.storage,
      readCache: cache,
      savedData: SavedData(const NoSavedData(), owner: () => null),
    );
    otherDio = build();
  }

  final FakeBackend backend = FakeBackend();
  final CredentialStorage storage;
  final ReadCache cache = InMemoryReadCache();
  late final AuthRepositoryImpl repository;
  late final Dio otherDio;

  @override
  String? get accessToken => repository.accessToken;

  @override
  int get loginNumber => repository.loginNumber;

  @override
  Future<String?> renewAccessToken() => repository.renewAccessToken();

  Future<void> loggedIn() async {
    await storage.save(_stored);
    await repository.restore();
  }
}

final class _BrokenStorage implements CredentialStorage {
  @override
  Future<void> save(Session session) async => throw StateError('keystore');

  @override
  Future<Session?> load() async => throw StateError('keystore');

  @override
  Future<void> clear() async => throw StateError('keystore');
}

String _message(Either<Failure, Object?> result) =>
    result.fold((Failure f) => f.userMessage, (_) => fail('expected failure'));

void main() {
  group('staying logged in', () {
    test('a late listener still gets the restored session', () async {
      final _Harness h = _Harness();
      await h.loggedIn();

      expect(await h.repository.watchSession().first.timeout(_limit), _stored);
    });

    test('unreadable storage gives a logged-out app, not a crash', () async {
      final _Harness h = _Harness(storage: _BrokenStorage());

      await h.repository.restore();

      expect(h.repository.current, isNull);
    });
  });

  group('login', () {
    test('takes id, username and role from the profile', () async {
      final _Harness h = _Harness();
      h.backend
        ..on('POST /api/auth/login', (_) => _tokens(1))
        ..on(
          'GET /api/auth/me',
          (_) => const Reply(200, <String, Object?>{
            'userId': 'u-9',
            'username': 'wendy',
            'email': 'wendy@example.com',
            'roles': <String>['ROLE_WAREHOUSE'],
          }),
        );

      await h.repository.login('wendy', 'pw');

      expect(h.repository.current?.userId, 'u-9');
      expect(h.repository.current?.username, 'wendy');
      expect(h.repository.current?.role, Role.warehouse);
      expect(h.backend.requests.last.authorization, 'Bearer access-1');
      expect(await h.storage.load(), h.repository.current);
    });

    test('stores nothing when the profile cannot be loaded', () async {
      final _Harness h = _Harness();
      h.backend
        ..on('POST /api/auth/login', (_) => _tokens(1))
        ..on('GET /api/auth/me', (_) => offline());

      final Either<Failure, Session> result = await h.repository.login(
        'alice',
        'pw',
      );

      expect(result.getLeft().toNullable(), isA<NetworkFailure>());
      expect(h.repository.current, isNull);
      expect(await h.storage.load(), isNull);
    });

    test('a wrong password does not talk about an expired session', () async {
      final _Harness h = _Harness();
      h.backend.on('POST /api/auth/login', (_) => apiError(401, 'Bad'));

      expect(
        _message(await h.repository.login('alice', 'wrong')),
        'Invalid username or password.',
      );
    });

    test('still works when the phone cannot store the session', () async {
      final _Harness h = _Harness(storage: _BrokenStorage());
      h.backend
        ..on('POST /api/auth/login', (_) => _tokens(1))
        ..on('GET /api/auth/me', (_) => _alice);

      final Either<Failure, Session> result = await h.repository.login(
        'alice',
        'pw',
      );

      expect(result.isRight(), isTrue);
      expect(h.repository.current?.username, 'alice');
    });
  });

  group('register', () {
    test('logs the new customer in and sends cleaned values', () async {
      final _Harness h = _Harness();
      h.backend.on(
        'POST /api/auth/register',
        (_) => const Reply(201, <String, Object?>{
          'username': 'alice',
          'accessToken': 'access-1',
          'refreshToken': 'refresh-1',
          'expiresIn': 900,
        }),
      );

      await h.repository.register(' alice ', 'Alice@Example.com', 'Secr3tPwd1');

      expect(h.backend.requests.single.body, <String, Object?>{
        'username': 'alice',
        'email': 'alice@example.com',
        'password': 'Secr3tPwd1',
      });
      expect(h.repository.current?.role, Role.customer);
    });

    test('says when the name or email is taken', () async {
      final _Harness h = _Harness();
      h.backend.on(
        'POST /api/auth/register',
        (_) => apiError(409, 'Username or email already registered'),
      );

      final Either<Failure, Session> result = await h.repository.register(
        'alice',
        'alice@example.com',
        'Secr3tPwd1',
      );

      expect(result.getLeft().toNullable(), isA<ConflictFailure>());
      expect(_message(result), 'Username or email already registered.');
    });
  });

  group('logout', () {
    test('ends the login on the server and on the phone', () async {
      final _Harness h = _Harness();
      await h.loggedIn();
      h.cache.put<String>(ResourceKey('orders', 'list'), 'private');
      h.backend.on('POST /api/auth/logout', (_) => const Reply(204));

      await h.repository.logout();

      expect(h.backend.requests.single.body, <String, Object?>{
        'refreshToken': 'refresh-1',
      });
      expect(h.repository.current, isNull);
      expect(await h.storage.load(), isNull);
      expect(h.cache.get<String>(ResourceKey('orders', 'list')), isNull);
    });

    test('works without a connection', () async {
      final _Harness h = _Harness();
      await h.loggedIn();
      h.backend.on('POST /api/auth/logout', (_) => offline());

      final Either<Failure, void> result = await h.repository.logout();

      expect(result.isRight(), isTrue);
      expect(h.repository.current, isNull);
      expect(await h.storage.load(), isNull);
    });

    test('is not undone by a refresh that answers late', () async {
      final _Harness h = _Harness();
      await h.loggedIn();
      final Completer<Reply> late = Completer<Reply>();
      h.backend
        ..on('POST /api/auth/refresh', (_) => late.future)
        ..on('POST /api/auth/logout', (_) => const Reply(204));

      final Future<Either<Failure, Session>> refresh = h.repository.refresh();
      await pumpEventQueue();
      await h.repository.logout();
      late.complete(_tokens(2));
      await refresh.timeout(_limit);

      expect(h.repository.current, isNull);
      expect(await h.storage.load(), isNull);
    });
  });

  group('refresh', () {
    void acceptOnly(_Harness h, String token) => h.backend
      ..on(
        'GET /api/orders',
        (SeenRequest r) => r.authorization == 'Bearer $token'
            ? const Reply(200, <String, Object?>{'content': <Object?>[]})
            : apiError(401, 'Expired'),
      )
      ..on(
        'GET /api/auth/me',
        (SeenRequest r) => r.authorization == 'Bearer $token'
            ? _alice
            : apiError(401, 'Expired'),
      );

    test('happens once for requests that expire together', () async {
      final _Harness h = _Harness();
      await h.loggedIn();
      acceptOnly(h, 'access-2');
      h.backend.on('POST /api/auth/refresh', (_) async {
        await Future<void>.delayed(const Duration(milliseconds: 20));
        return _tokens(2);
      });

      final List<Object?> answers = await Future.wait<Object?>([
        h.repository.fetchProfile(),
        h.otherDio.get<Object?>('/orders'),
        h.otherDio.get<Object?>('/orders'),
      ]).timeout(_limit);

      expect((answers.first! as Either<Failure, Profile>).isRight(), isTrue);
      expect(h.backend.count('POST /api/auth/refresh'), 1);
      expect(h.repository.current?.refreshToken, 'refresh-2');
      expect(h.repository.current?.username, 'alice');
      expect((await h.storage.load())?.refreshToken, 'refresh-2');
    });

    test('is skipped when the token was renewed in the meantime', () async {
      final _Harness h = _Harness();
      await h.loggedIn();
      acceptOnly(h, 'access-2');
      h.backend.on('POST /api/auth/refresh', (_) => _tokens(2));
      final Completer<void> slow = Completer<void>();
      h.backend.on('GET /api/cart', (SeenRequest r) async {
        if (r.authorization == 'Bearer access-2') return const Reply(200);
        await slow.future;
        return apiError(401, 'Expired');
      });

      final Future<Response<Object?>> late = h.otherDio.get<Object?>('/cart');
      await pumpEventQueue();
      await h.otherDio.get<Object?>('/orders');
      slow.complete();

      expect((await late.timeout(_limit)).statusCode, 200);
      expect(h.backend.count('POST /api/auth/refresh'), 1);
    });

    test('that is refused ends the session and answers the request', () async {
      final _Harness h = _Harness();
      await h.loggedIn();
      acceptOnly(h, 'nothing');
      h.backend.on('POST /api/auth/refresh', (_) => apiError(401, 'Used'));

      final Either<Failure, Profile> result = await h.repository
          .fetchProfile()
          .timeout(_limit);

      expect(result.getLeft().toNullable(), isA<AuthenticationFailure>());
      expect(h.repository.current, isNull);
      expect(h.repository.sessionExpired, isTrue);
      expect(await h.storage.load(), isNull);
    });

    test('that fails on the network keeps the session', () async {
      final _Harness h = _Harness();
      await h.loggedIn();
      acceptOnly(h, 'access-2');
      h.backend.on('POST /api/auth/refresh', (_) => offline());

      final Either<Failure, Profile> result = await h.repository
          .fetchProfile()
          .timeout(_limit);

      expect(result.getLeft().toNullable(), isA<NetworkFailure>());
      expect(h.repository.current, _stored);
      expect(h.repository.sessionExpired, isFalse);
    });

    test('is tried once per request, also if the new token fails', () async {
      final _Harness h = _Harness();
      await h.loggedIn();
      acceptOnly(h, 'nothing');
      h.backend.on('POST /api/auth/refresh', (_) => _tokens(2));

      final Either<Failure, Profile> result = await h.repository
          .fetchProfile()
          .timeout(_limit);

      expect(result.isLeft(), isTrue);
      expect(h.backend.count('POST /api/auth/refresh'), 1);
    });
  });

  test('the expired note goes away with the next login', () async {
    final _Harness h = _Harness();
    await h.loggedIn();
    h.backend
      ..on('POST /api/auth/refresh', (_) => apiError(401, 'Used'))
      ..on('POST /api/auth/login', (_) => _tokens(3))
      ..on('GET /api/auth/me', (_) => _alice);
    await h.repository.refresh();
    expect(h.repository.sessionExpired, isTrue);

    await h.repository.login('alice', 'pw');

    expect(h.repository.sessionExpired, isFalse);
  });
}
