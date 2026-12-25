import 'package:fpdart/fpdart.dart';

import '../entities/profile.dart';
import '../entities/session.dart';
import '../failures.dart';

/// Domain contract for authentication flows.
///
/// Interface lives in Domain; implementations belong in Data (Constitution V).
abstract interface class AuthRepository {
  Future<Either<Failure, Session>> login(String username, String password);

  Future<Either<Failure, Session>> register(
    String username,
    String email,
    String password,
  );

  /// Always ends the session on this device, also without a connection.
  Future<Either<Failure, void>> logout();

  /// Loads who is logged in from the server.
  Future<Either<Failure, Profile>> fetchProfile();

  /// Silent renewal of an expired/expiring access token (FR-010).
  Future<Either<Failure, Session>> refresh();

  /// Emits the current session at once and then every change; `null` means
  /// logged out (FR-005 guards).
  Stream<Session?> watchSession();

  /// Currently known session or `null`.
  Session? get current;

  /// Whether the last session ended because the server refused to renew it,
  /// so the login page can explain why it is shown.
  bool get sessionExpired;
}
