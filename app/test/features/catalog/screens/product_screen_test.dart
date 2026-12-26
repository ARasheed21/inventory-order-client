import 'package:core/core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:inventory_app/features/catalog/screens/photo_screen.dart';
import 'package:inventory_app/features/catalog/widgets/photo_hero.dart';
import 'package:inventory_app/features/catalog/widgets/product_gallery.dart';
import 'package:inventory_app/widgets/product_photo.dart';

import '../../../support/fake_auth_repository.dart';
import '../../../support/fake_photo_cache.dart';
import '../../../support/fake_product_repository.dart';
import '../../../support/pump_app.dart';

void main() {
  late FakeProductRepository shop;
  late FakeAuthRepository login;
  late FakePhotoCache photos;

  setUp(() {
    shop = FakeProductRepository();
    photos = FakePhotoCache()..add(4);
    login = FakeAuthRepository(stored: sessionOf('alice'));
  });

  Future<void> openProduct1(WidgetTester tester) async {
    await pumpApp(tester, login, products: shop, photos: photos);
    await tester.tap(find.text('Product 1'));
    await tester.pumpAndSettle();
  }

  Finder onPage(String text) => find.descendant(
    of: find.widgetWithText(Scaffold, AppStrings.shop.productTitle).last,
    matching: find.text(text),
  );

  Future<void> logInAgain(WidgetTester tester) async {
    await tester.enterText(usernameField, 'alice');
    await tester.enterText(passwordField, 'pw');
    await tester.tap(loginButton);
    await tester.pumpAndSettle();
  }

  testWidgets('shows everything a customer needs to decide', (
    WidgetTester tester,
  ) async {
    await openProduct1(tester);
    for (final String text in <String>[
      'Product 1',
      'USD 1.00',
      'About product 1',
      'Lighting',
      '5 available',
    ]) {
      expect(onPage(text), findsOneWidget);
    }
    expect(find.byType(NavigationBar), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(productSearch, findsOneWidget);
  });

  group('photos', () {
    final Finder gallery = find.byType(ProductGallery);
    final Finder fullScreen = find.byType(PhotoScreen);

    void giveProduct1(int count) => shop.products = <Product>[
      productOf(1, images: <int>[for (int n = 1; n <= count; n++) n]),
      productOf(2),
    ];

    Future<void> swipe(WidgetTester tester, Finder pages) async {
      await tester.fling(pages, const Offset(-300, 0), 1000);
      await tester.pumpAndSettle();
    }

    testWidgets('can be swiped and are counted', (WidgetTester tester) async {
      final SemanticsHandle semantics = tester.ensureSemantics();
      giveProduct1(3);
      await openProduct1(tester);
      await loadPhotos(tester);
      expect(onPage('1 / 3'), findsOneWidget);
      expect(find.bySemanticsLabel('Photo 1 of 3 of Product 1'), findsOne);
      expect(photos.asked, contains('https://shop/1/large'));

      await swipe(tester, gallery);
      expect(onPage('2 / 3'), findsOneWidget);
      expect(find.bySemanticsLabel('Photo 2 of 3 of Product 1'), findsOne);
      semantics.dispose();
    });

    testWidgets('one photo needs no count', (WidgetTester tester) async {
      giveProduct1(1);
      await openProduct1(tester);
      expect(gallery, findsOneWidget);
      expect(onPage('1 / 1'), findsNothing);
    });

    testWidgets('without one the space stays the same', (
      WidgetTester tester,
    ) async {
      giveProduct1(1);
      await openProduct1(tester);
      final Size size = tester.getSize(gallery);
      shop.products = <Product>[productOf(1)];
      await tester.fling(
        find.byType(RefreshIndicator).last,
        const Offset(0, 400),
        1000,
      );
      await tester.pumpAndSettle();
      expect(tester.getSize(gallery), size);
      expect(
        find.descendant(
          of: gallery,
          matching: find.byIcon(Icons.image_outlined),
        ),
        findsOneWidget,
      );
      await tester.tap(gallery);
      await tester.pumpAndSettle();
      expect(fullScreen, findsNothing);
    });

    testWidgets('the count stays correct when the last photo is deleted', (
      WidgetTester tester,
    ) async {
      giveProduct1(3);
      await openProduct1(tester);
      await swipe(tester, gallery);
      await swipe(tester, gallery);
      expect(onPage('3 / 3'), findsOneWidget);

      giveProduct1(2);
      await tester.fling(
        find.byType(RefreshIndicator).last,
        const Offset(0, 400),
        1000,
      );
      await tester.pumpAndSettle();
      expect(onPage('2 / 2'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.tap(gallery);
      await tester.pumpAndSettle();
      expect(
        find.descendant(of: fullScreen, matching: find.text('2 / 2')),
        findsOneWidget,
      );
    });

    testWidgets('open full screen on the same photo, zoom and close', (
      WidgetTester tester,
    ) async {
      giveProduct1(3);
      await openProduct1(tester);
      await swipe(tester, gallery);
      await tester.tap(gallery);
      await tester.pumpAndSettle();
      expect(find.byType(NavigationBar), findsNothing);
      Finder count(String text) =>
          find.descendant(of: fullScreen, matching: find.text(text));
      expect(count('2 / 3'), findsOneWidget);

      Future<void> doubleTap() async {
        await tester.tapAt(tester.getCenter(fullScreen));
        await tester.pump(const Duration(milliseconds: 50));
        await tester.tapAt(tester.getCenter(fullScreen));
        await tester.pumpAndSettle();
      }

      double scale() => tester
          .widget<InteractiveViewer>(
            find.descendant(
              of: fullScreen,
              matching: find.byType(InteractiveViewer),
            ),
          )
          .transformationController!
          .value
          .getMaxScaleOnAxis();

      await doubleTap();
      expect(scale(), greaterThan(2));
      // A closer look can be moved around without leaving the photo.
      await swipe(tester, fullScreen);
      expect(count('2 / 3'), findsOneWidget);

      await doubleTap();
      expect(scale(), 1);
      await swipe(tester, fullScreen);
      expect(count('3 / 3'), findsOneWidget);

      await tester.tap(find.byType(CloseButton));
      await tester.pumpAndSettle();
      expect(fullScreen, findsNothing);
      expect(onPage('Product 1'), findsOneWidget);
    });

    Future<void> openFullScreen(WidgetTester tester) async {
      tester.view
        ..physicalSize = const Size(400, 800)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      giveProduct1(3);
      await openProduct1(tester);
      await tester.tap(gallery);
      await tester.pumpAndSettle();
    }

    Matrix4 zoom(WidgetTester tester) => tester
        .widget<InteractiveViewer>(
          find
              .descendant(
                of: fullScreen,
                matching: find.byType(InteractiveViewer),
              )
              .first,
        )
        .transformationController!
        .value;

    testWidgets('zoom also when one finger stays where it is', (
      WidgetTester tester,
    ) async {
      await openFullScreen(tester);
      final Offset middle = tester.getCenter(fullScreen);
      final TestGesture thumb = await tester.startGesture(
        middle - const Offset(60, 0),
      );
      await tester.pump(const Duration(milliseconds: 30));
      final TestGesture finger = await tester.startGesture(
        middle + const Offset(20, 0),
        pointer: 7,
      );
      await tester.pump(const Duration(milliseconds: 30));
      for (int i = 0; i < 12; i++) {
        await finger.moveBy(const Offset(10, 0));
        await tester.pump(const Duration(milliseconds: 16));
      }
      await finger.up();
      await thumb.up();
      await tester.pumpAndSettle();
      expect(zoom(tester).getMaxScaleOnAxis(), greaterThan(1.5));
      expect(
        find.descendant(of: fullScreen, matching: find.text('1 / 3')),
        findsOneWidget,
      );
    });

    testWidgets('are whole again after the phone was turned', (
      WidgetTester tester,
    ) async {
      await openFullScreen(tester);
      const Offset low = Offset(200, 700);
      await tester.tapAt(low);
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tapAt(low);
      await tester.pumpAndSettle();
      expect(zoom(tester).getMaxScaleOnAxis(), greaterThan(2));

      tester.view.physicalSize = const Size(800, 400);
      await tester.pumpAndSettle();
      expect(zoom(tester), Matrix4.identity());
      await swipe(tester, fullScreen);
      expect(
        find.descendant(of: fullScreen, matching: find.text('2 / 3')),
        findsOneWidget,
      );
    });

    testWidgets('do not hide the login page', (WidgetTester tester) async {
      giveProduct1(1);
      await openProduct1(tester);
      await tester.tap(gallery);
      await tester.pumpAndSettle();
      expect(fullScreen, findsOneWidget);

      login.expire();
      await tester.pumpAndSettle();
      expect(fullScreen, findsNothing);
      expect(loginButton.hitTestable(), findsOneWidget);
    });

    testWidgets('fit a small phone with large text, also on its side', (
      WidgetTester tester,
    ) async {
      useSmallPhone(tester);
      giveProduct1(3);
      await openProduct1(tester);
      expect(tester.takeException(), isNull);
      expect(tester.getSize(gallery).height, lessThanOrEqualTo(560 / 2));

      tester.view.physicalSize = const Size(560, 320);
      await tester.pumpAndSettle();
      expect(tester.getSize(gallery).height, lessThanOrEqualTo(320 / 2));

      await tester.tap(gallery);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    /// Opens the product, and says whether its photo grew on the way.
    Future<bool> grows(WidgetTester tester) async {
      giveProduct1(1);
      await pumpApp(tester, login, products: shop, photos: photos);
      await loadPhotos(tester);
      final double before = tester
          .getSize(find.byType(ProductPhoto).first)
          .width;
      await tester.tap(find.text('Product 1'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));
      final Finder flight = find.byKey(PhotoHero.flight);
      final bool flying = flight.evaluate().isNotEmpty;
      if (flying) expect(tester.getSize(flight).width, greaterThan(before));
      await tester.pumpAndSettle();
      expect(gallery, findsOneWidget);
      return flying;
    }

    testWidgets('grow from the grid into the page', (
      WidgetTester tester,
    ) async {
      expect(await grows(tester), isTrue);
    });

    testWidgets('do not move with reduced motion', (WidgetTester tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      expect(await grows(tester), isFalse);
    });
  });

  testWidgets('shows that it sold out since the list was loaded', (
    WidgetTester tester,
  ) async {
    await pumpApp(tester, login, products: shop);
    shop.products = <Product>[productOf(1, available: 0)];
    await tester.tap(find.text('Product 1'));
    await tester.pumpAndSettle();
    expect(onPage(AppStrings.shop.outOfStock), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.shop.outOfStock), findsOneWidget);
  });

  testWidgets('without a connection it shows what the list knew', (
    WidgetTester tester,
  ) async {
    await pumpApp(tester, login, products: shop);
    shop.failure = const NetworkFailure();
    await tester.tap(find.text('Product 1'));
    await tester.pumpAndSettle();
    expect(onPage('USD 1.00'), findsOneWidget);
    expect(onPage(AppStrings.common.staleData), findsOneWidget);

    shop.failure = null;
    await tester.fling(
      find.byType(RefreshIndicator).last,
      const Offset(0, 400),
      1000,
    );
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.common.staleData), findsNothing);
  });

  testWidgets('says when the product is gone', (WidgetTester tester) async {
    await pumpApp(tester, login, products: shop);
    shop.products = <Product>[];
    await tester.tap(find.text('Product 1'));
    await tester.pumpAndSettle();
    expect(onPage(StringsError.notFound), findsOneWidget);
    expect(onPage('USD 1.00'), findsNothing);
  });

  testWidgets('a login that expired comes back to the product', (
    WidgetTester tester,
  ) async {
    await openProduct1(tester);
    login.expire();
    await tester.pumpAndSettle();
    expect(loginButton, findsOneWidget);
    expect(bannerText(tester), AppStrings.auth.sessionExpired);

    await logInAgain(tester);
    expect(onPage('About product 1'), findsOneWidget);
  });

  testWidgets('a staff account does not get to the product', (
    WidgetTester tester,
  ) async {
    await openProduct1(tester);
    login
      ..answer = (String name) async {
        return Right(sessionOf(name, role: Role.warehouse));
      }
      ..expire();
    await tester.pumpAndSettle();
    await logInAgain(tester);
    expect(find.text(AppStrings.account.staffTitle), findsOneWidget);
  });

  testWidgets('after signing out the next login starts in the shop', (
    WidgetTester tester,
  ) async {
    await openProduct1(tester);
    await login.logout();
    await tester.pumpAndSettle();
    await logInAgain(tester);
    expect(productSearch, findsOneWidget);
    expect(find.text('About product 1'), findsNothing);
  });
}
