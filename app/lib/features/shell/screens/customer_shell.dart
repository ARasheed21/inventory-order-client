import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:core/core.dart';

/// Frame of the customer app: the open tab above the bottom navigation.
class CustomerShell extends ConsumerWidget {
  const CustomerShell({required this.shell, super.key});

  final StatefulNavigationShell shell;

  static const int _cart = 1;
  static const int _orders = 2;

  void _open(BuildContext context, int index, WidgetRef ref) {
    // A message about the cart would cover the button to check out.
    if (index == _cart) ScaffoldMessenger.of(context).removeCurrentSnackBar();
    // Prices, stock and orders may have changed since they were loaded.
    if (index == _cart && ref.exists(cartNotifierProvider)) {
      unawaited(ref.read(cartNotifierProvider.notifier).refresh());
    }
    if (index == _cart && ref.exists(unpaidOrderProvider)) {
      unawaited(ref.read(unpaidOrderProvider.notifier).refresh());
    }
    if (index == _orders && ref.exists(orderListNotifierProvider)) {
      unawaited(ref.read(orderListNotifierProvider.notifier).refresh());
    }
    // Tapping the open tab again goes back to its first page. The Cart tab
    // always starts there: a form to check out may be left from an older cart.
    shell.goBranch(
      index,
      initialLocation: index == _cart || index == shell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    body: shell,
    bottomNavigationBar: NavigationBar(
      selectedIndex: shell.currentIndex,
      onDestinationSelected: (int index) => _open(context, index, ref),
      destinations: <Widget>[
        NavigationDestination(
          icon: const Icon(Icons.storefront_outlined),
          selectedIcon: const Icon(Icons.storefront),
          label: AppStrings.shell.shop,
        ),
        NavigationDestination(
          icon: const Icon(Icons.shopping_cart_outlined),
          selectedIcon: const Icon(Icons.shopping_cart),
          label: AppStrings.shell.cart,
        ),
        NavigationDestination(
          icon: const Icon(Icons.receipt_long_outlined),
          selectedIcon: const Icon(Icons.receipt_long),
          label: AppStrings.shell.orders,
        ),
        NavigationDestination(
          icon: const Icon(Icons.person_outline),
          selectedIcon: const Icon(Icons.person),
          label: AppStrings.shell.account,
        ),
      ],
    ),
  );
}
