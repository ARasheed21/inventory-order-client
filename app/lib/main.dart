import 'dart:io';

import 'package:app_push_firebase/app_push_firebase.dart' show PushMessages;
import 'package:app_remote_settings_firebase/app_remote_settings_firebase.dart'
    show RemoteSettings;
import 'package:app_telemetry_firebase/app_telemetry_firebase.dart'
    show ScreenTracker;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:core/core.dart';

import 'config/app_env.dart';
import 'config/certificate_pinning.dart';
import 'config/credential_store.dart';
import 'config/observability.dart';
import 'config/payments.dart';
import 'config/push.dart';
import 'config/remote_settings.dart';
import 'config/router.dart';
import 'config/saved_data.dart';
import 'config/session_gate.dart';
import 'config/theme.dart';
import 'features/notifications/push_messenger.dart';
import 'features/update/update_gate.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final EnvironmentConfig config = AppEnv.load();
  final Telemetry telemetry = await startTelemetry(config);
  // Before the first HTTP client is made. All WebSockets share one.
  HttpOverrides.global = pinsFrom(config, telemetry);

  telemetry.log(
    AppLogLevel.info,
    'app.start',
    context: {
      'environment': config.environment.name,
      'api': config.apiBaseUrl.toString(),
    },
  );

  await configureCore(
    config: config,
    credentialStore: FlutterSecureCredentialStore(),
    savedData: openSavedData(),
    reporter: telemetry,
    analytics: telemetry,
    paymentSheet: const PaymobSheet(),
  );

  final PushMessages push = await startPush(telemetry);
  final RemoteSettings settings = await startSettings(config, telemetry);
  runApp(
    ProviderScope(
      overrides: <Override>[
        pushMessagesProvider.overrideWithValue(push),
        remoteSettingsProvider.overrideWithValue(settings),
      ],
      child: const InventoryApp(),
    ),
  );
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
  late final ScreenTracker _screens;

  @override
  void initState() {
    super.initState();
    final AuthRepository repository = ref.read(authRepositoryProvider);
    _refresh = RouterRefresh(repository.watchSession());
    _router = buildAppRouter(
      SessionAuthGate(repository),
      refreshListenable: _refresh,
    );
    _screens = ScreenTracker(
      changes: _router.routerDelegate,
      // The pattern, so no id of an order leaves the phone.
      current: () => _router.routerDelegate.currentConfiguration.fullPath,
      analytics: ref.read(analyticsProvider),
    );
  }

  @override
  void dispose() {
    _screens.dispose();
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
    builder: (_, Widget? pages) => PushMessenger(
      router: _router,
      child: UpdateGate(child: pages!),
    ),
  );
}
