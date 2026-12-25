import 'dart:async';

import 'package:core/core.dart';
import 'package:fpdart/fpdart.dart';

Session sessionOf(String username, {Role role = Role.customer}) => Session(
  userId: 'id-$username',
  username: username,
  role: role,
  accessToken: 'access',
  refreshToken: 'refresh',
  accessExpiresAt: DateTime.utc(2030),
);

/// Keeps a session like the real repository, with answers set by the test.
final class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({Session? stored}) : _current = stored;

  final StreamController<Session?> _changes =
      StreamController<Session?>.broadcast();
  Session? _current;

  Future<Either<Failure, Session>> Function(String username) answer =
      (String username) async => Right(sessionOf(username));
  Future<Either<Failure, Profile>> Function() profile = () async =>
      const Left(NetworkFailure());

  final List<String> submitted = <String>[];

  @override
  bool sessionExpired = false;

  @override
  Session? get current => _current;

  @override
  Stream<Session?> watchSession() => _changes.stream;

  /// Ends the session the way a refused refresh does.
  void expire() {
    sessionExpired = true;
    _set(null);
  }

  void _set(Session? session) {
    _current = session;
    _changes.add(session);
  }

  Future<Either<Failure, Session>> _authenticate(String username) async {
    submitted.add(username);
    final Either<Failure, Session> result = await answer(username);
    result.fold((_) {}, _set);
    return result;
  }

  @override
  Future<Either<Failure, Session>> login(String username, String password) =>
      _authenticate(username);

  @override
  Future<Either<Failure, Session>> register(
    String username,
    String email,
    String password,
  ) => _authenticate(username);

  @override
  Future<Either<Failure, void>> logout() async {
    _set(null);
    return const Right(null);
  }

  @override
  Future<Either<Failure, Profile>> fetchProfile() => profile();

  @override
  Future<Either<Failure, Session>> refresh() async =>
      const Left(AuthenticationFailure());
}
