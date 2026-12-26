import 'dart:async';

import 'package:fpdart/fpdart.dart';
import 'package:meta/meta.dart';
import 'package:riverpod/riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/entities/session.dart';
import '../../domain/failures.dart';
import '../../domain/repositories/auth_repository.dart';
import '../injection.dart';
import '../shop_event.dart';
import 'analytics_provider.dart';

part 'auth_provider.g.dart';

/// State of a login or registration form (Constitution III).
///
/// Sealed union: initial → authenticating → authenticated / failure.
@immutable
sealed class AuthState {
  const AuthState();
}

final class AuthInitial extends AuthState {
  const AuthInitial();
}

final class AuthAuthenticating extends AuthState {
  const AuthAuthenticating();
}

final class AuthAuthenticated extends AuthState {
  const AuthAuthenticated(this.session);
  final Session session;
}

final class AuthFailure extends AuthState {
  const AuthFailure(this.failure);
  final Failure failure;
}

/// The repository registered by `configureCore`; tests override it.
@Riverpod(keepAlive: true)
AuthRepository authRepository(Ref ref) => getIt<AuthRepository>();

/// The id of whoever is logged in, or `null`. Whatever belongs to one customer
/// watches this, so that it starts again for the next one.
@Riverpod(keepAlive: true)
class CurrentUser extends _$CurrentUser {
  @override
  String? build() {
    final AuthRepository repository = ref.watch(authRepositoryProvider);
    final StreamSubscription<Session?> changes = repository
        .watchSession()
        .listen((Session? session) => state = session?.userId);
    ref.onDispose(() => unawaited(changes.cancel()));
    return repository.current?.userId;
  }

  /// A renewed login of the same customer changes nothing.
  @override
  bool updateShouldNotify(String? previous, String? next) => previous != next;
}

/// The wait after too many attempts, in whole seconds.
typedef LoginWaitTime = ({int total, int left});

/// Counts down until the server accepts a login again. Kept outside the login
/// page, because leaving the page does not end the wait. `null`: no wait.
@Riverpod(keepAlive: true)
class LoginWait extends _$LoginWait {
  Timer? _timer;

  @override
  LoginWaitTime? build() {
    ref.onDispose(() => _timer?.cancel());
    return null;
  }

  void start(Duration wait) {
    _timer?.cancel();
    final int total = wait.inSeconds;
    state = (total: total, left: total);
    // `tick` also counts the seconds that passed while the app was paused.
    _timer = Timer.periodic(const Duration(seconds: 1), (Timer timer) {
      final int left = total - timer.tick;
      if (left <= 0) timer.cancel();
      state = left > 0 ? (total: total, left: left) : null;
    });
  }
}

/// Login, registration and logout for the screens.
///
/// Who is logged in is not kept here: route guards ask
/// [AuthRepository.current], so there is one source of truth.
@riverpod
class AuthNotifier extends _$AuthNotifier {
  @override
  AuthState build() => const AuthInitial();

  Future<void> login({required String username, required String password}) =>
      _authenticate(
        const LoggedIn(),
        (AuthRepository repository) => repository.login(username, password),
      );

  /// Registers a new customer, who is then logged in at once (FR-004).
  Future<void> register({
    required String username,
    required String email,
    required String password,
  }) => _authenticate(
    const SignedUp(),
    (AuthRepository repository) =>
        repository.register(username, email, password),
  );

  Future<void> logout() async {
    await ref.read(authRepositoryProvider).logout();
  }

  Future<void> _authenticate(
    ShopEvent success,
    Future<Either<Failure, Session>> Function(AuthRepository repository) call,
  ) async {
    if (state is AuthAuthenticating) return;
    // A successful login closes the page before the call returns; the link
    // keeps this notifier usable until then.
    final KeepAliveLink link = ref.keepAlive();
    state = const AuthAuthenticating();
    try {
      final Either<Failure, Session> result = await call(
        ref.read(authRepositoryProvider),
      );
      if (result.isRight()) ref.read(analyticsProvider).track(success);
      state = result.fold(AuthFailure.new, AuthAuthenticated.new);
    } finally {
      link.close();
    }
  }
}
