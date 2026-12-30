import 'dart:async';

import 'package:app_remote_settings_firebase/app_remote_settings_firebase.dart';
import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_env.dart';

/// What can be changed in Firebase without a release, see
/// `specs/feature/013-remote-settings/spec.md`. Everyone who has the app can
/// read these values.
abstract final class ShopSettings {
  static const FlagSetting paymentsEnabled = FlagSetting(
    'payments_enabled',
    builtIn: true,
  );
  static const NumberSetting minimumBuild = NumberSetting(
    'minimum_build',
    builtIn: 0,
    min: 0,
  );
  static const TextSetting shopNotice = TextSetting(
    'shop_notice',
    builtIn: '',
    maxLength: 200,
  );
}

/// The remote settings of a release-like build. Development keeps the built-in
/// values and does not ask Firebase.
Future<RemoteSettings> startSettings(
  EnvironmentConfig config,
  Reporter reporter,
) async => config.isReleaseLike
    ? startFirebaseRemoteSettings(
        // Mostly a missing connection, so it is no error report.
        onError: (Object error, _) => reporter.log(
          AppLogLevel.warning,
          'settings.failed',
          context: <String, Object?>{
            'error': '${error.runtimeType}',
            if (error is WrongSettingValue) 'setting': error.name,
          },
        ),
      )
    : FixedRemoteSettings();

/// The settings of this phone. `main` starts them; tests have the built-in
/// values.
final Provider<RemoteSettings> remoteSettingsProvider =
    Provider<RemoteSettings>((_) => FixedRemoteSettings());

/// Whether customers can order and pay. The server decides about each payment;
/// this only spares the customer an attempt that cannot work.
final Provider<bool> paymentsEnabledProvider = _valueOf(
  ShopSettings.paymentsEnabled,
);

/// What the shop tells everyone, or an empty text.
final Provider<String> shopNoticeProvider = _valueOf(ShopSettings.shopNotice);

/// The build number of this app. Tests override it.
final Provider<int> buildNumberProvider = Provider<int>(
  (_) => AppEnv.buildNumber,
);

/// Whether this app is too old to go on. A build without a number, such as one
/// for development, never is.
final Provider<bool> updateRequiredProvider = Provider<bool>((Ref ref) {
  final int build = ref.watch(buildNumberProvider);
  return build > 0 && build < ref.watch(_minimumBuildProvider);
});

final Provider<int> _minimumBuildProvider = _valueOf(ShopSettings.minimumBuild);

/// Follows [setting] while the app runs.
Provider<T> _valueOf<T extends Object>(Setting<T> setting) =>
    Provider<T>((Ref ref) {
      final RemoteSettings settings = ref.watch(remoteSettingsProvider);
      final StreamSubscription<void> changes = settings.changes.listen(
        (_) => ref.invalidateSelf(),
      );
      ref.onDispose(() => unawaited(changes.cancel()));
      return settings.read(setting);
    });
