import 'package:app_push_firebase/app_push_firebase.dart';
import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// The push messages of this phone. `main` starts them; tests and builds
/// without Firebase have none.
final Provider<PushMessages> pushMessagesProvider = Provider<PushMessages>(
  (_) => const NoPushMessages(),
);

/// Remembers over a restart whether this phone may still be registered.
final Provider<PushMemory> pushMemoryProvider = Provider<PushMemory>(
  (_) => const SecurePushMemory(),
);

/// Starts Firebase for push messages. Without `google-services.json` the app
/// has none.
Future<PushMessages> startPush(Reporter reporter) => startFirebasePush(
  // Mostly a missing connection, so it is no error report. The type says
  // enough, and the text may hold the address of the phone.
  onError: (Object error, _) => reporter.log(
    AppLogLevel.warning,
    'push.failed',
    context: <String, Object?>{'error': '${error.runtimeType}'},
  ),
);

/// Whether this phone may still be registered at Google, so that a logout
/// without a connection can be finished later.
abstract interface class PushMemory {
  Future<bool> isRegistered();

  Future<void> setRegistered(bool value);
}

/// Next to the login, in the secure storage.
final class SecurePushMemory implements PushMemory {
  const SecurePushMemory();

  static const FlutterSecureStorage _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );
  static const String _key = 'inventory.push.registered';

  @override
  Future<bool> isRegistered() async => await _storage.read(key: _key) != null;

  @override
  Future<void> setRegistered(bool value) =>
      _storage.write(key: _key, value: value ? 'yes' : null);
}
