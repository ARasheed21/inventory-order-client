import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

import 'package:core/core.dart';

import 'config/app_env.dart';
import 'config/certificate_pinning.dart';
import 'config/credential_store.dart';
import 'config/observability.dart';
import 'config/router.dart';
import 'config/saved_data.dart';
import 'config/session_gate.dart';
import 'config/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final EnvironmentConfig config = AppEnv.load();
  final Reporter reporter = createReporter(config);
  // Before the first HTTP client is made. All WebSockets share one.
  HttpOverrides.global = pinsFrom(config, reporter);

  reporter.log(
    AppLogLevel.info,
    'app.start',
    context: {
      'environment': config.environment.name,
      'api': config.apiBaseUrl.toString(),
    },
  );

  if (config.sentryDsn != null) {
    await SentryFlutter.init((SentryFlutterOptions options) {
      options
        ..dsn = config.sentryDsn
        ..tracesSampleRate = 0.2;
    });
  }

  await configureCore(
    config: config,
    credentialStore: FlutterSecureCredentialStore(),
    savedData: openSavedData(),
    reporter: reporter,
  );

  runApp(const ProviderScope(child: InventoryApp()));
}

/// The app itself; expects `configureCore` to have run.
class InventoryApp extends ConsumerStatefulWidget {
  const InventoryApp({super.key});

  @override
  ConsumerState<InventoryApp> createState() => _InventoryAppState();
}

class _InventoryAppState extends ConsumerState<InventoryApp> {
  late final RouterRefresh _refresh;
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    final AuthRepository repository = ref.read(authRepositoryProvider);
    _refresh = RouterRefresh(repository.watchSession());
    _router = buildAppRouter(
      SessionAuthGate(repository),
      refreshListenable: _refresh,
    );
  }

  @override
  void dispose() {
    _router.dispose();
    _refresh.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp.router(
    title: AppStrings.common.appName,
    theme: AppTheme.light(),
    darkTheme: AppTheme.dark(),
    themeMode: ThemeMode.system,
    routerConfig: _router,
  );
}
