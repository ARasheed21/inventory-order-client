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

  @override
  Session? get current => null;

  @override
  bool get sessionExpired => false;

  @override
  Stream<Session?> watchSession() => const Stream<Session?>.empty();
}
