import 'package:app_push_firebase/app_push_firebase.dart';
import 'package:app_remote_settings_firebase/app_remote_settings_firebase.dart';
import 'package:core/core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory_app/config/photo_cache.dart';
import 'package:inventory_app/config/push.dart';
import 'package:inventory_app/config/remote_settings.dart';
import 'package:inventory_app/main.dart';

import 'fake_auth_repository.dart';
import 'fake_cart_repository.dart';
import 'fake_device_repository.dart';
import 'fake_order_repository.dart';
import 'fake_photo_cache.dart';
import 'fake_product_repository.dart';

final Finder usernameField = find.byKey(const Key('usernameField'));
final Finder emailField = find.byKey(const Key('emailField'));
final Finder passwordField = find.byKey(const Key('passwordField'));
final Finder loginButton = find.byKey(const Key('loginButton'));
final Finder registerButton = find.byKey(const Key('registerButton'));
final Finder signOutButton = find.byKey(const Key('signOutButton'));
final Finder productSearch = find.byKey(const Key('productSearch'));
final Finder banner = find.byKey(const Key('banner'));

/// Starts the whole app, with its real router and guards.
Future<void> pumpApp(
  WidgetTester tester,
  FakeAuthRepository repository, {
  FakeProductRepository? products,
  FakeCartRepository? cart,
  FakeOrderRepository? orders,
  FakeOrderFeed? feed,
  FakePaymentSheet? sheet,
  FakePhotoCache? photos,
  Analytics analytics = const NoAnalytics(),
  PushMessages push = const NoPushMessages(),
  FakePushMemory? pushMemory,
  FakeDeviceRepository? devices,
  RemoteSettings? settings,
  int build = 0,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: <Override>[
        analyticsProvider.overrideWithValue(analytics),
        pushMessagesProvider.overrideWithValue(push),
        remoteSettingsProvider.overrideWithValue(
          settings ?? FixedRemoteSettings(),
        ),
        buildNumberProvider.overrideWithValue(build),
        pushMemoryProvider.overrideWithValue(pushMemory ?? FakePushMemory()),
        deviceRepositoryProvider.overrideWithValue(
          devices ?? FakeDeviceRepository(),
        ),
        authRepositoryProvider.overrideWithValue(repository),
        productRepositoryProvider.overrideWithValue(
          products ?? FakeProductRepository(),
        ),
        cartRepositoryProvider.overrideWithValue(cart ?? FakeCartRepository()),
        orderRepositoryProvider.overrideWithValue(
          orders ?? FakeOrderRepository(),
        ),
        photoCacheProvider.overrideWithValue(photos ?? FakePhotoCache()),
        orderFeedProvider.overrideWithValue(feed ?? FakeOrderFeed()),
        paymentSheetProvider.overrideWithValue(sheet ?? FakePaymentSheet()),
      ],
      child: const InventoryApp(),
    ),
  );
  await tester.pumpAndSettle();
}

/// A phone of 320 by 560 with text twice as large.
void useSmallPhone(WidgetTester tester) {
  tester.view
    ..physicalSize = const Size(320, 560)
    ..devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = 2;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

/// Opens a tab of the bottom navigation.
Future<void> openTab(WidgetTester tester, String tab) async {
  await tester.tap(
    find.descendant(of: find.byType(NavigationBar), matching: find.text(tab)),
  );
  await tester.pumpAndSettle();
}

String bannerText(WidgetTester tester) => tester.widget<Text>(banner).data!;

/// Whether [button], which is a button itself, can be tapped.
bool isOn(WidgetTester tester, Finder button) =>
    tester.widget<ButtonStyleButton>(button).onPressed != null;

/// Whether the submit button inside [button] can be tapped.
bool isEnabled(WidgetTester tester, Finder button) =>
    tester
        .widget<FilledButton>(
          find.descendant(
            of: button,
            // The button with an icon is a subclass.
            matching: find.bySubtype<FilledButton>(),
          ),
        )
        .onPressed !=
    null;
