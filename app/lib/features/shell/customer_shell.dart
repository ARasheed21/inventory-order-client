import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:core/core.dart';

/// Frame of the customer app: the open tab above the bottom navigation.
class CustomerShell extends StatelessWidget {
  const CustomerShell({required this.shell, super.key});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: shell,
    bottomNavigationBar: NavigationBar(
      selectedIndex: shell.currentIndex,
      // Tapping the open tab again goes back to its first page.
      onDestinationSelected: (int index) =>
          shell.goBranch(index, initialLocation: index == shell.currentIndex),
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
