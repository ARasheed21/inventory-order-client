import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:core/core.dart';

import '../features/account/screens/profile_screen.dart';
import '../features/auth/screens/login_screen.dart';
import '../features/auth/screens/registration_screen.dart';
import '../features/cart/screens/cart_screen.dart';
import '../features/catalog/screens/catalog_screen.dart';
import '../features/catalog/screens/product_screen.dart';
import '../features/checkout/screens/checkout_screen.dart';
import '../features/orders/screens/order_screen.dart';
import '../features/orders/widgets/unpaid_order_link.dart';
import '../features/shell/screens/coming_soon_screen.dart';
import '../features/shell/screens/customer_shell.dart';
import '../features/staff/screens/staff_screen.dart';

/// Every location of the app.
abstract final class AppRoutes {
  static const String shop = '/';
  static const String cart = '/cart';
  static const String checkout = '/cart/checkout';
  static const String orders = '/orders';
  static const String account = '/account';
  static const String login = '/login';
  static const String register = '/register';
  static const String staff = '/staff';

  static String product(String id) => '/products/${Uri.encodeComponent(id)}';

  static String order(String id) => '/orders/${Uri.encodeComponent(id)}';
}

/// Decides whether a route may be accessed in the current session state.
abstract interface class AuthGate {
  /// Returns the redirect location for [location], or `null` to allow.
  String? redirect(Uri location);
}

/// Declarative navigation with authentication and role guards (FR-005).
GoRouter buildAppRouter(AuthGate gate, {Listenable? refreshListenable}) =>
    GoRouter(
      initialLocation: AppRoutes.shop,
      refreshListenable: refreshListenable,
      redirect: (BuildContext context, GoRouterState state) =>
          gate.redirect(state.uri),
      routes: <RouteBase>[
        StatefulShellRoute.indexedStack(
          builder: (_, _, StatefulNavigationShell shell) =>
              CustomerShell(shell: shell),
          branches: <StatefulShellBranch>[
            _branch(
              AppRoutes.shop,
              const CatalogScreen(),
              routes: <RouteBase>[
                GoRoute(
                  path: 'products/:id',
                  builder: (_, GoRouterState state) =>
                      ProductScreen(id: state.pathParameters['id']!),
                ),
              ],
            ),
            _branch(
              AppRoutes.cart,
              const CartScreen(),
              routes: <RouteBase>[
                GoRoute(
                  path: 'checkout',
                  builder: (_, _) => const CheckoutScreen(),
                ),
              ],
            ),
            _branch(
              AppRoutes.orders,
              ComingSoonScreen(
                title: AppStrings.shell.orders,
                body: AppStrings.shell.ordersComing,
                icon: Icons.receipt_long_outlined,
                action: const UnpaidOrderLink(),
              ),
              routes: <RouteBase>[
                GoRoute(
                  path: ':id',
                  builder: (_, GoRouterState state) {
                    final String id = state.pathParameters['id']!;
                    return OrderScreen(key: ValueKey<String>(id), id: id);
                  },
                ),
              ],
            ),
            _branch(AppRoutes.account, const ProfileScreen()),
          ],
        ),
        GoRoute(path: AppRoutes.login, builder: (_, _) => const LoginScreen()),
        GoRoute(
          path: AppRoutes.register,
          builder: (_, _) => const RegistrationScreen(),
        ),
        GoRoute(path: AppRoutes.staff, builder: (_, _) => const StaffScreen()),
      ],
    );

StatefulShellBranch _branch(
  String path,
  Widget screen, {
  List<RouteBase> routes = const <RouteBase>[],
}) => StatefulShellBranch(
  routes: <RouteBase>[
    GoRoute(path: path, builder: (_, _) => screen, routes: routes),
  ],
);
