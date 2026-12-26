import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:core/core.dart';

import '../../../config/router.dart';

/// Waits for a [change] of the cart and says why it failed, also when the
/// page was left in the meantime. After success it says [success], if given,
/// with a way to the cart. Says nothing when the login changed meanwhile, as
/// nobody knows then what became of the change.
Future<Failure?> reportCartChange(
  BuildContext context,
  Future<Failure?> change, {
  String? success,
}) async {
  final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
  final GoRouter router = GoRouter.of(context);
  final ProviderContainer container = ProviderScope.containerOf(
    context,
    listen: false,
  );
  bool sameLogin = true;
  final ProviderSubscription<String?> login = container.listen(
    currentUserProvider,
    (_, _) => sameLogin = false,
  );
  final Failure? failure;
  try {
    failure = await change;
  } finally {
    login.close();
  }
  final String? message = failure?.userMessage ?? success;
  if (message == null || !messenger.mounted || !sameLogin) return failure;
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        persist: false,
        action: failure == null
            ? SnackBarAction(
                label: AppStrings.cart.view,
                onPressed: () {
                  // Prices and stock may have changed since it was loaded.
                  unawaited(
                    container.read(cartNotifierProvider.notifier).refresh(),
                  );
                  router.go(AppRoutes.cart);
                },
              )
            : null,
      ),
    );
  return failure;
}
