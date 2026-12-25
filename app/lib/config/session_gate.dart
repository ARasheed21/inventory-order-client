import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:core/core.dart';

import 'router.dart';

/// Decides from the current session which part of the app is open
/// (Constitution VI): login pages, the customer app, or the staff notice.
final class SessionAuthGate implements AuthGate {
  const SessionAuthGate(this._repository);

  final AuthRepository _repository;

  static const String _from = 'from';

  @override
  String? redirect(Uri uri) {
    final String location = uri.path;
    final bool onAuthPage =
        location == AppRoutes.login || location == AppRoutes.register;
    final Session? session = _repository.current;
    if (session == null) return onAuthPage ? null : _login(uri);
    if (session.role != Role.customer) {
      return location == AppRoutes.staff ? null : AppRoutes.staff;
    }
    if (onAuthPage) return uri.queryParameters[_from] ?? AppRoutes.shop;
    return location == AppRoutes.staff ? AppRoutes.shop : null;
  }

  /// Remembers the open page when the login expired, so that the customer
  /// can go on there. Signing out forgets it.
  String _login(Uri page) =>
      _repository.sessionExpired && page.path != AppRoutes.shop
      ? Uri(
          path: AppRoutes.login,
          queryParameters: <String, String>{_from: '$page'},
        ).toString()
      : AppRoutes.login;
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
