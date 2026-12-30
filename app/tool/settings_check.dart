import 'package:core/core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inventory_app/config/app_env.dart';
import 'package:inventory_app/config/remote_settings.dart';

/// Shows and logs the remote settings of the app's Firebase project, without
/// the shop and its server. `settings_check.sh` watches the log.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    ProviderScope(
      overrides: <Override>[
        remoteSettingsProvider.overrideWithValue(
          await startSettings(AppEnv.load(), const ConsoleReporter()),
        ),
      ],
      child: const _Check(),
    ),
  );
}

class _Check extends ConsumerWidget {
  const _Check();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final String values = <String>[
      'payments_enabled=${ref.watch(paymentsEnabledProvider)}',
      'minimum_build blocks=${ref.watch(updateRequiredProvider)}',
      'shop_notice=${ref.watch(shopNoticeProvider)}',
    ].join(', ');
    debugPrint('settings: $values');
    return MaterialApp(
      home: Scaffold(body: Center(child: Text(values))),
    );
  }
}
