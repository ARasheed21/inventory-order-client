import 'dart:async';

import 'package:core/core.dart';
import 'package:fpdart/fpdart.dart';
import 'package:riverpod/riverpod.dart';
import 'package:test/test.dart';

import '../../support/fake_auth_repository.dart';

final Session _session = Session(
  userId: 'u-1',
  username: 'alice',
  role: Role.customer,
  accessToken: 'a',
  refreshToken: 'r',
  accessExpiresAt: DateTime.utc(2030),
);

const Profile _profile = Profile(
  id: 'u-1',
  username: 'alice',
  email: 'alice@example.com',
  roles: <Role>{Role.customer},
);

void main() {
  late FakeAuthRepository repository;
  late ProviderContainer container;

  setUp(() {
    repository = FakeAuthRepository();
    container = ProviderContainer(
      overrides: <Override>[
        authRepositoryProvider.overrideWithValue(repository),
      ],
    );
    addTearDown(container.dispose);
  });

  group('AuthNotifier', () {
    test('goes through authenticating to authenticated', () async {
      repository.onAuthenticate = () async => Right(_session);
      final List<AuthState> states = <AuthState>[];
      container.listen(
        authNotifierProvider,
        (_, AuthState next) => states.add(next),
      );

      await container
          .read(authNotifierProvider.notifier)
          .login(username: 'alice', password: 'pw');

      expect(states.first, isA<AuthAuthenticating>());
      expect((states.last as AuthAuthenticated).session, _session);
    });

    test('ends in the failure of the repository', () async {
      container.listen(authNotifierProvider, (_, _) {});

      await container
          .read(authNotifierProvider.notifier)
          .register(username: 'a', email: 'b', password: 'c');

      expect(
        (container.read(authNotifierProvider) as AuthFailure).failure,
        isA<NetworkFailure>(),
      );
    });

    test('ignores a second tap while the first is running', () async {
      final Completer<Either<Failure, Session>> answer =
          Completer<Either<Failure, Session>>();
      repository.onAuthenticate = () => answer.future;
      container.listen(authNotifierProvider, (_, _) {});
      final AuthNotifier notifier = container.read(
        authNotifierProvider.notifier,
      );

      final Future<void> first = notifier.login(username: 'a', password: 'b');
      await notifier.login(username: 'a', password: 'b');
      answer.complete(Right(_session));
      await first;

      expect(repository.authenticateCalls, 1);
    });

    test('survives a page that closes before the answer', () async {
      final Completer<Either<Failure, Session>> answer =
          Completer<Either<Failure, Session>>();
      repository.onAuthenticate = () => answer.future;
      final ProviderSubscription<AuthState> page = container.listen(
        authNotifierProvider,
        (_, _) {},
      );

      final Future<void> login = container
          .read(authNotifierProvider.notifier)
          .login(username: 'a', password: 'b');
      page.close();
      await container.pump();
      answer.complete(Right(_session));

      await expectLater(login, completes);
    });

    test('logs out through the repository', () async {
      await container.read(authNotifierProvider.notifier).logout();
      expect(repository.loggedOut, isTrue);
    });
  });

  group('ProfileNotifier', () {
    test('loads, and can be tried again after a failure', () async {
      container.listen(profileNotifierProvider, (_, _) {});
      expect(container.read(profileNotifierProvider).isLoading, isTrue);
      await pumpEventQueue();
      expect(
        container.read(profileNotifierProvider),
        const AsyncState<Profile>.error(NetworkFailure()),
      );

      repository.onProfile = () async => const Right(_profile);
      await container.read(profileNotifierProvider.notifier).reload();

      expect(container.read(profileNotifierProvider).dataOrNull, _profile);
    });

    test('survives a page that closes before the answer', () async {
      final Completer<Either<Failure, Profile>> answer =
          Completer<Either<Failure, Profile>>();
      repository.onProfile = () => answer.future;
      final ProviderSubscription<AsyncState<Profile>> page = container.listen(
        profileNotifierProvider,
        (_, _) {},
      );
      await pumpEventQueue();

      page.close();
      await container.pump();
      answer.complete(const Right(_profile));
      await pumpEventQueue();
    });
  });

  test('a late profile of the last login is not shown to the next', () async {
    final Completer<Either<Failure, Profile>> late =
        Completer<Either<Failure, Profile>>();
    repository.onProfile = () => late.future;
    final ProviderSubscription<AsyncState<Profile>> firstPage = container
        .listen(profileNotifierProvider, (_, _) {});
    await pumpEventQueue();
    firstPage.close();
    await container.pump();

    const Profile bob = Profile(
      id: 'u-2',
      username: 'bob',
      email: 'bob@example.com',
      roles: <Role>{Role.customer},
    );
    repository.onProfile = () async => const Right(bob);
    container.listen(profileNotifierProvider, (_, _) {});
    await pumpEventQueue();
    late.complete(const Right(_profile));
    await pumpEventQueue();

    expect(container.read(profileNotifierProvider).dataOrNull, bob);
  });

  test('a profile names the highest role', () {
    Role roleOf(List<String> roles) =>
        Profile.fromJson(<String, dynamic>{'roles': roles}).role;
    expect(roleOf(<String>['ROLE_CUSTOMER', 'ROLE_ADMIN']), Role.admin);
    expect(roleOf(<String>['ROLE_WAREHOUSE']), Role.warehouse);
    expect(roleOf(<String>['ROLE_CUSTOMER']), Role.customer);
  });
}
