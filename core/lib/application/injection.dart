import 'package:app_telemetry/app_telemetry.dart';
import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';

import '../data/cache/read_cache.dart';
import '../data/cache/saved_data.dart';
import '../data/network/api_http_client.dart';
import '../data/realtime/realtime_channel.dart';
import '../data/repositories/auth_repository_impl.dart';
import '../data/repositories/cart_repository_impl.dart';
import '../data/repositories/device_repository_impl.dart';
import '../data/repositories/order_repository_impl.dart';
import '../data/repositories/product_repository_impl.dart';
import '../domain/entities/session.dart';
import '../domain/repositories/auth_repository.dart';
import '../domain/repositories/cart_repository.dart';
import '../domain/repositories/device_repository.dart';
import '../domain/repositories/order_feed.dart';
import '../domain/repositories/order_repository.dart';
import '../domain/repositories/payment_sheet.dart';
import '../domain/repositories/product_repository.dart';
import '../infrastructure/config/env_config.dart';

/// Service locator for long-lived core services (plan R5, Constitution III).
///
/// Platform packages register platform-specific implementations (credential
/// stores) BEFORE calling [configureCore].
final GetIt getIt = GetIt.instance;

/// Builds and registers all core services. Call once from platform
/// `main()` after environment configuration is loaded.
///
/// [onDioBuilt] is an optional hook invoked after each Dio instance is
/// configured. Platform packages use it to install certificate pinning
/// (Constitution VIII, FR-013) without pulling `dart:io` into core.
/// [savedData] keeps products and orders for the time without a connection;
/// without one, nothing outlives the app. [paymentSheet] opens the checkout
/// screen of the payment service.
Future<void> configureCore({
  required EnvironmentConfig config,
  required CredentialStore credentialStore,
  SavedDataStore savedData = const NoSavedData(),
  Reporter reporter = const ConsoleReporter(),
  Analytics analytics = const NoAnalytics(),
  PaymentSheet paymentSheet = const NoPaymentSheet(),
  void Function(Dio dio)? onDioBuilt,
}) async {
  getIt.registerSingleton<PaymentSheet>(paymentSheet);
  getIt.registerSingleton<EnvironmentConfig>(config);
  getIt.registerSingleton<Reporter>(reporter);
  getIt.registerSingleton<Analytics>(analytics);
  getIt.registerSingleton<CredentialStore>(credentialStore);
  getIt.registerSingleton<ReadCache>(InMemoryReadCache());

  late final AuthRepositoryImpl repository;
  final SavedData saved = SavedData(
    savedData,
    owner: () => repository.current?.userId,
    reporter: reporter,
  );
  repository = AuthRepositoryImpl(
    dio: buildDio(
      config: config,
      credentials: _LazyCredentials(),
      reporter: reporter,
      onDioBuilt: onDioBuilt,
    ),
    credentialStore: credentialStore,
    readCache: getIt<ReadCache>(),
    savedData: saved,
    reporter: reporter,
  );

  // The Dio interceptors resolve credentials lazily through getIt so the
  // repository and client can reference each other without a cycle.
  getIt.registerSingleton<SessionCredentials>(_LazyCredentials());
  getIt.registerSingleton<AuthRepositoryImpl>(repository);
  getIt.registerSingleton<AuthRepository>(repository);
  final Dio dio = buildDio(
    config: config,
    credentials: _LazyCredentials(),
    reporter: reporter,
    onDioBuilt: onDioBuilt,
  );
  getIt.registerSingleton<OrderRepository>(
    OrderRepositoryImpl(dio: dio, cache: getIt<ReadCache>(), saved: saved),
  );
  getIt.registerSingleton<ProductRepository>(
    ProductRepositoryImpl(dio: dio, cache: getIt<ReadCache>(), saved: saved),
  );
  getIt.registerSingleton<CartRepository>(CartRepositoryImpl(dio: dio));
  getIt.registerSingleton<DeviceRepository>(DeviceRepositoryImpl(dio: dio));
  getIt.registerSingleton<OrderFeed>(
    RealtimeChannel(
      url: config.wsUrl,
      credentials: getIt<SessionCredentials>(),
      reporter: reporter,
    ),
  );

  await repository.restore();
}

/// Bridges Dio to the registered [AuthRepository] without creating a
/// construction-time dependency cycle.
final class _LazyCredentials implements SessionCredentials {
  SessionCredentials? get _delegate {
    try {
      return getIt<AuthRepositoryImpl>();
    } on Object {
      return null;
    }
  }

  @override
  String? get accessToken => _delegate?.accessToken;

  @override
  int get loginNumber => _delegate?.loginNumber ?? 0;

  @override
  Future<String?> renewAccessToken() =>
      _delegate?.renewAccessToken() ?? Future<String?>.value(null);
}
