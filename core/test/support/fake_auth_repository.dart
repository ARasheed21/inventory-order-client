import 'dart:async';

import 'package:core/core.dart';
import 'package:fpdart/fpdart.dart';

/// Answers whatever the test sets, without a network.
final class FakeAuthRepository implements AuthRepository {
  Future<Either<Failure, Session>> Function() onAuthenticate = () async =>
      const Left(NetworkFailure());
  Future<Either<Failure, Profile>> Function() onProfile = () async =>
      const Left(NetworkFailure());
  int authenticateCalls = 0;
  bool loggedOut = false;

  @override
  Future<Either<Failure, Session>> login(String username, String password) {
    authenticateCalls++;
    return onAuthenticate();
  }

  @override
  Future<Either<Failure, Session>> register(
    String username,
    String email,
    String password,
  ) {
    authenticateCalls++;
    return onAuthenticate();
  }

  @override
  Future<Either<Failure, Profile>> fetchProfile() => onProfile();

  @override
  Future<Either<Failure, void>> logout() async {
    loggedOut = true;
    return const Right(null);
  }

  @override
  Future<Either<Failure, Session>> refresh() => onAuthenticate();

  final StreamController<Session?> _sessions =
      StreamController<Session?>.broadcast(sync: true);

  /// Changes who is logged in.
  void become(Session? session) {
    current = session;
    _sessions.add(session);
  }

  @override
  Session? current;

  @override
  bool get sessionExpired => false;

  @override
  Stream<Session?> watchSession() => _sessions.stream;
}
