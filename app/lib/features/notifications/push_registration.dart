import 'dart:async';

import 'package:app_push_firebase/app_push_firebase.dart';
import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/push.dart';

/// What the order page says about push messages.
enum PushOffer { nothing, turnOn, blocked }

final NotifierProvider<PushRegistration, PushOffer> pushRegistrationProvider =
    NotifierProvider<PushRegistration, PushOffer>(PushRegistration.new);

/// Registers this phone for messages while a customer is logged in and allows
/// them, and ends that with the login.
class PushRegistration extends Notifier<PushOffer> {
  /// Stands for the current login. An answer that arrives later is dropped.
  Object? _login;

  /// What the phone's address is, and which one the server has.
  String? _address;
  String? _sent;

  /// After a no, the app does not ask again until its next start.
  bool _declined = false;

  PushMessages get _push => ref.read(pushMessagesProvider);

  @override
  PushOffer build() {
    final PushMessages push = ref.watch(pushMessagesProvider);
    final String? user = ref.watch(currentUserProvider);
    final Object login = _login = Object();
    _address = null;
    _sent = null;
    ref.onDispose(() => _login = null);
    // Staff get no messages, because orders belong to customers.
    if (user == null ||
        ref.read(authRepositoryProvider).current?.role != Role.customer) {
      unawaited(_end());
      return PushOffer.nothing;
    }
    final StreamSubscription<String> addresses = push.addresses.listen((
      String address,
    ) {
      _address = address;
      unawaited(_send());
    });
    ref.onDispose(() => unawaited(addresses.cancel()));
    scheduleMicrotask(() {
      if (identical(_login, login)) unawaited(refresh());
    });
    return PushOffer.nothing;
  }

  /// Looks at the permission again, which can change in the phone's settings,
  /// and does what did not work before. Call it when the app comes back.
  Future<void> refresh() async {
    final Object? login = _login;
    await _apply(login, await _push.permission());
  }

  /// Shows the question of the phone.
  Future<void> turnOn() async {
    final Object? login = _login;
    final PushPermission answer = await _push.askPermission();
    if (answer == PushPermission.refused || answer == PushPermission.notAsked) {
      _declined = true;
    }
    await _apply(login, answer);
  }

  Future<void> _apply(Object? login, PushPermission permission) async {
    if (login == null || !identical(login, _login)) return;
    if (ref.read(currentUserProvider) == null) return;
    state = switch (permission) {
      PushPermission.notAsked || PushPermission.refused =>
        _declined ? PushOffer.nothing : PushOffer.turnOn,
      PushPermission.blocked => PushOffer.blocked,
      PushPermission.allowed || PushPermission.unavailable => PushOffer.nothing,
    };
    if (permission != PushPermission.allowed) return;
    if (_address != null) return _send();
    // Before it starts, because the app may be closed at any time.
    await _remember(true);
    if (identical(login, _login)) await _push.register();
  }

  /// Tells the server, unless it knows. [refresh] tries again after a failure.
  Future<void> _send() async {
    final Object? login = _login;
    final String? address = _address;
    if (address == null || address == _sent) return;
    final bool worked =
        (await ref.read(deviceRepositoryProvider).register(address)).isRight();
    if (worked && identical(login, _login)) _sent = address;
  }

  /// The server forgets the phone with the login. Without a connection, this
  /// also keeps older messages from appearing after the next start.
  Future<void> _end() async {
    final Object? login = _login;
    if (!await _wasRegistered()) return;
    if (!identical(login, _login)) return;
    if (await _push.unregister() && identical(login, _login)) {
      await _remember(false);
    }
  }

  Future<bool> _wasRegistered() async {
    try {
      return await ref.read(pushMemoryProvider).isRegistered();
    } on Object catch (error, stackTrace) {
      _report(error, stackTrace);
      return true;
    }
  }

  Future<void> _remember(bool registered) async {
    try {
      await ref.read(pushMemoryProvider).setRegistered(registered);
    } on Object catch (error, stackTrace) {
      _report(error, stackTrace);
    }
  }

  void _report(Object error, StackTrace stackTrace) =>
      getIt<Reporter>().recordError(error, stackTrace: stackTrace);
}
