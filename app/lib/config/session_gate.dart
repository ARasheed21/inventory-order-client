import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:core/core.dart';

import 'router.dart';

/// Decides from the current session which part of the app is open
/// (Constitution VI): login pages, the customer app, or the staff notice.
final class SessionAuthGate implements AuthGate {
  const SessionAuthGate(this._repository);

  final AuthRepository _repository;

  @override
  String? redirect(String location) {
    final bool onAuthPage =
        location == AppRoutes.login || location == AppRoutes.register;
    final Session? session = _repository.current;
    if (session == null) return onAuthPage ? null : AppRoutes.login;
    if (session.role != Role.customer) {
      return location == AppRoutes.staff ? null : AppRoutes.staff;
    }
    return onAuthPage || location == AppRoutes.staff ? AppRoutes.shop : null;
  }
}

/// Makes go_router ask the [AuthGate] again whenever the session changes.
final class RouterRefresh extends ChangeNotifier {
  RouterRefresh(Stream<Session?> sessions) {
    _subscription = sessions.listen((_) => notifyListeners());
  }

  late final StreamSubscription<Session?> _subscription;

  @override
  void dispose() {
    unawaited(_subscription.cancel());
    super.dispose();
  }
}
