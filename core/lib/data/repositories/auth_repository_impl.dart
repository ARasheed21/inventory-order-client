import 'dart:async';

import 'package:built_collection/built_collection.dart';
import 'package:built_value/json_object.dart';
import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';

import '../../constants/strings.dart';
import '../../domain/entities/profile.dart';
import '../../domain/entities/session.dart';
import '../../domain/failures.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/value_objects/email.dart';
import '../../domain/value_objects/password.dart';
import '../../domain/value_objects/username.dart';
import '../../infrastructure/observability/auth_logging.dart';
import '../../infrastructure/observability/reporter.dart';
import '../cache/read_cache.dart';
import '../cache/saved_data.dart';
import '../network/api_http_client.dart';
import '../network/failure_mapper.dart';
import '../network/generated/src/api/authentication_api.dart';
import '../network/generated/src/model/auth_response.dart';
import '../network/generated/src/model/login_request.dart';
import '../network/generated/src/model/refresh_request.dart';
import '../network/generated/src/model/register_request.dart';
import '../network/generated/src/model/register_response.dart';
import '../network/generated/src/serializers.dart';

/// Data-layer implementation of [AuthRepository] backed by the generated
/// contract client and a platform-provided secure [CredentialStore].
///
/// The only owner of the session: guards read [current], and every HTTP
/// client renews its token through [renewAccessToken].
final class AuthRepositoryImpl implements AuthRepository, SessionCredentials {
  AuthRepositoryImpl({
    required Dio dio,
    required this.credentialStore,
    required ReadCache readCache,
    required SavedData savedData,
    Reporter reporter = const ConsoleReporter(),
  }) : _api = AuthenticationApi(dio, standardSerializers),
       _readCache = readCache,
       _savedData = savedData,
       _reporter = reporter;

  final AuthenticationApi _api;
  final CredentialStore credentialStore;
  final ReadCache _readCache;
  final SavedData _savedData;
  final Reporter _reporter;

  final StreamController<Session?> _changes =
      StreamController<Session?>.broadcast();
  Session? _current;
  bool _sessionExpired = false;
  int _loginNumber = 0;

  /// The running refresh and the refresh token it was started for.
  (String, Future<Session?>)? _refreshing;

  @override
  Session? get current => _current;

  @override
  bool get sessionExpired => _sessionExpired;

  @override
  String? get accessToken => _current?.accessToken;

  @override
  int get loginNumber => _loginNumber;

  @override
  Stream<Session?> watchSession() =>
      Stream<Session?>.multi((MultiStreamController<Session?> listener) {
        listener.add(_current);
        final StreamSubscription<Session?> changes = _changes.stream.listen(
          listener.add,
        );
        listener.onCancel = changes.cancel;
      });

  /// Restores a persisted session from secure storage at startup so users
  /// stay logged in across restarts. Unreadable storage means logged out.
  Future<void> restore() async {
    try {
      final Session? stored = await credentialStore.load();
      if (stored != null && _current == null) _announce(stored);
    } on Object catch (error, stackTrace) {
      _reporter.recordError(error, stackTrace: stackTrace);
      await _forgetStored();
    }
    // The app may have been closed before a logout was through.
    if (_current == null) unawaited(_savedData.clear());
  }

  @override
  Future<Either<Failure, Session>> login(
    String username,
    String password,
  ) async {
    final AuthResponse? tokens;
    try {
      tokens = (await _api.login(
        loginRequest: LoginRequest(
          (LoginRequestBuilder b) => b
            ..username = username
            ..password = password,
        ),
      )).data;
    } on DioException catch (e, s) {
      final Failure failure = mapDioError(e, stackTrace: s);
      return Left(
        failure is AuthenticationFailure
            ? AuthenticationFailure(message: AppStrings.auth.invalidCredentials)
            : failure,
      );
    }
    final String access = tokens?.accessToken ?? '';
    final String refresh = tokens?.refreshToken ?? '';
    if (access.isEmpty || refresh.isEmpty) return const Left(ServerFailure());

    // The login answer holds tokens only; who logged in comes from the profile.
    return (await _loadProfile(accessToken: access)).fold(Left.new, (
      Profile profile,
    ) async {
      final Session session = Session(
        userId: profile.id,
        username: profile.username,
        role: profile.role,
        accessToken: access,
        refreshToken: refresh,
        accessExpiresAt: _expiry(tokens?.expiresIn),
      );
      await _start(session);
      return Right(session);
    });
  }

  @override
  Future<Either<Failure, Session>> register(
    String username,
    String email,
    String password,
  ) async {
    final Either<ValidationFailure, Username> name = Username.validate(
      username,
    );
    final Either<ValidationFailure, Email> mail = Email.validate(email);
    final Map<String, String> fieldErrors = <String, String>{
      ...?name.getLeft().toNullable()?.fields,
      ...?mail.getLeft().toNullable()?.fields,
      ...?Password.validate(password).getLeft().toNullable()?.fields,
    };
    if (fieldErrors.isNotEmpty) {
      return Left(ValidationFailure(fields: fieldErrors));
    }
    try {
      final RegisterResponse? created = (await _api.register(
        registerRequest: RegisterRequest(
          (RegisterRequestBuilder b) => b
            ..username = name.toNullable()!.value
            ..email = mail.toNullable()!.value
            ..password = password,
        ),
      )).data;
      final String access = created?.accessToken ?? '';
      final String refresh = created?.refreshToken ?? '';
      if (access.isEmpty || refresh.isEmpty) return const Left(ServerFailure());
      final String savedName = created?.username ?? name.toNullable()!.value;
      final Session session = Session(
        userId: savedName,
        username: savedName,
        // The contract: registration always creates a customer.
        role: Role.customer,
        accessToken: access,
        refreshToken: refresh,
        accessExpiresAt: _expiry(created?.expiresIn),
      );
      await _start(session);
      return Right(session);
    } on DioException catch (e, s) {
      final Failure failure = mapDioError(e, stackTrace: s);
      return Left(
        failure is ConflictFailure
            ? ConflictFailure(message: AppStrings.auth.alreadyRegistered)
            : failure,
      );
    }
  }

  @override
  Future<Either<Failure, Profile>> fetchProfile() => _loadProfile();

  Future<Either<Failure, Profile>> _loadProfile({String? accessToken}) async {
    try {
      final BuiltMap<String, JsonObject?>? data = (await _api.me(
        headers: accessToken == null
            ? null
            : <String, dynamic>{'Authorization': 'Bearer $accessToken'},
      )).data;
      if (data == null) return const Left(ServerFailure());
      return Right(
        Profile.fromJson(<String, dynamic>{
          for (final MapEntry<String, JsonObject?> e in data.entries)
            e.key: e.value?.value,
        }),
      );
    } on DioException catch (e, s) {
      return Left(mapDioError(e, stackTrace: s));
    }
  }

  /// Logs out on the phone at once, then tells the server. Without a
  /// connection the server-side login simply runs out by itself.
  @override
  Future<Either<Failure, void>> logout() async {
    final Session? session = _current;
    await _end();
    if (session != null) {
      try {
        await _api.logout(
          refreshRequest: RefreshRequest(
            (RefreshRequestBuilder b) => b..refreshToken = session.refreshToken,
          ),
        );
      } on DioException catch (e) {
        _reporter.log(
          AppLogLevel.warning,
          AuthLogEvent.logout,
          context: <String, Object?>{'server': e.type.name},
        );
      }
    }
    return const Right<Failure, void>(null);
  }

  @override
  Future<Either<Failure, Session>> refresh() async {
    try {
      final Session? renewed = await _refreshOnce();
      return renewed == null
          ? const Left(AuthenticationFailure())
          : Right(renewed);
    } on DioException catch (e, s) {
      return Left(mapDioError(e, stackTrace: s));
    }
  }

  @override
  Future<String?> renewAccessToken() async =>
      (await _refreshOnce())?.accessToken;

  /// All callers share one running refresh, because a refresh token works
  /// only once.
  Future<Session?> _refreshOnce() {
    final Session? session = _current;
    if (session == null) return Future<Session?>.value();
    final (String, Future<Session?>)? running = _refreshing;
    if (running != null && running.$1 == session.refreshToken) {
      return running.$2;
    }
    final Future<Session?> refresh = _refresh(session);
    _refreshing = (session.refreshToken, refresh);
    return refresh.whenComplete(() {
      if (identical(_refreshing?.$2, refresh)) _refreshing = null;
    });
  }

  /// Returns the renewed session, or `null` when the login is over. Throws
  /// when the server could not answer; the session is then kept.
  Future<Session?> _refresh(Session session) async {
    final AuthResponse? tokens;
    try {
      tokens = (await _api.refresh(
        refreshRequest: RefreshRequest(
          (RefreshRequestBuilder b) => b..refreshToken = session.refreshToken,
        ),
      )).data;
    } on DioException catch (e) {
      final int? status = e.response?.statusCode;
      if (status != 400 && status != 401) rethrow;
      if (_isCurrent(session)) {
        _reporter.log(AppLogLevel.warning, AuthLogEvent.sessionExpired);
        await _end(expired: true);
      }
      return null;
    }
    // Logged out while the answer was on its way: stay logged out.
    if (!_isCurrent(session)) return null;
    final Session renewed = session.copyWith(
      accessToken: tokens?.accessToken,
      refreshToken: tokens?.refreshToken,
      accessExpiresAt: _expiry(tokens?.expiresIn),
    );
    await _keep(renewed);
    return renewed;
  }

  bool _isCurrent(Session session) =>
      _current?.refreshToken == session.refreshToken;

  Future<void> _start(Session session) async {
    _loginNumber++;
    _sessionExpired = false;
    _readCache.clear();
    // Asked for first, so that nothing of this login is deleted.
    final Future<void> cleared = _savedData.clear();
    await _keep(session);
    await cleared;
  }

  Future<void> _keep(Session session) async {
    _announce(session);
    try {
      await credentialStore.save(session);
    } on Object catch (error, stackTrace) {
      // The user is logged in until the app closes; only the restart is lost.
      _reporter.recordError(error, stackTrace: stackTrace);
    }
  }

  Future<void> _end({bool expired = false}) async {
    _loginNumber++;
    _sessionExpired = expired;
    _readCache.clear();
    final Future<void> cleared = _savedData.clear();
    _announce(null);
    await _forgetStored();
    await cleared;
  }

  Future<void> _forgetStored() async {
    try {
      await credentialStore.clear();
    } on Object catch (error, stackTrace) {
      _reporter.recordError(error, stackTrace: stackTrace);
    }
  }

  void _announce(Session? session) {
    _current = session;
    _changes.add(session);
  }

  static DateTime _expiry(int? expiresIn) =>
      DateTime.now().toUtc().add(Duration(seconds: expiresIn ?? 900));
}
