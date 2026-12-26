import 'dart:async';

import 'package:app_push_firebase/app_push_firebase.dart';
import 'package:core/core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../config/push.dart';
import '../../config/router.dart';
import '../../widgets/on_resume.dart';
import 'push_registration.dart';

/// Opens the order of a tapped push message, and shows a message that arrives
/// while the app is open. Stands around the pages of [router].
class PushMessenger extends ConsumerStatefulWidget {
  const PushMessenger({required this.router, required this.child, super.key});

  final GoRouter router;
  final Widget child;

  @override
  ConsumerState<PushMessenger> createState() => _PushMessengerState();
}

class _PushMessengerState extends ConsumerState<PushMessenger> {
  late final List<StreamSubscription<PushMessage>> _subscriptions;

  @override
  void initState() {
    super.initState();
    final PushMessages push = ref.read(pushMessagesProvider);
    _subscriptions = <StreamSubscription<PushMessage>>[
      push.opened.listen(_opened),
      push.arrived.listen(_arrived),
    ];
  }

  @override
  void dispose() {
    for (final StreamSubscription<PushMessage> subscription in _subscriptions) {
      unawaited(subscription.cancel());
    }
    super.dispose();
  }

  void _opened(PushMessage message) {
    final OrderMessage? order = OrderMessage.tryParse(message.data);
    if (order != null) _open(order.orderId);
  }

  void _open(String orderId) {
    // A dialog or a photo would stay on top of the order.
    widget.router.routerDelegate.navigatorKey.currentState?.popUntil(
      (Route<Object?> route) => route.settings is Page<Object?>,
    );
    // The guard sends whoever is not logged in to the login page.
    widget.router.go(AppRoutes.order(orderId));
  }

  void _arrived(PushMessage message) {
    final OrderMessage? order = OrderMessage.tryParse(message.data);
    // It may have been sent before a logout.
    if (order == null || ref.read(currentUserProvider) == null) return;
    final OrderNotifierProvider page = orderNotifierProvider(order.orderId);
    if (_isOpen(order.orderId)) {
      unawaited(ref.read(page.notifier).refresh());
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message.title ?? AppStrings.push.news),
          persist: false,
          action: SnackBarAction(
            label: AppStrings.push.view,
            onPressed: () => _open(order.orderId),
          ),
        ),
      );
  }

  bool _isOpen(String orderId) =>
      widget.router.routerDelegate.currentConfiguration.uri.path ==
      AppRoutes.order(orderId);

  @override
  Widget build(BuildContext context) {
    // Keeps the phone registered, whatever page is open.
    ref.listen(pushRegistrationProvider, (_, _) {});
    return OnResume(
      onResume: () =>
          unawaited(ref.read(pushRegistrationProvider.notifier).refresh()),
      child: widget.child,
    );
  }
}
