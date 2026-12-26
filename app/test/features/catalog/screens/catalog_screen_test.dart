import 'package:core/core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory_app/features/catalog/widgets/product_tile.dart';
import 'package:inventory_app/widgets/product_photo.dart';

import '../../../support/fake_auth_repository.dart';
import '../../../support/fake_photo_cache.dart';
import '../../../support/fake_product_repository.dart';
import '../../../support/pump_app.dart';

void main() {
  late FakeProductRepository shop;

  late FakePhotoCache photos;

  setUp(() {
    shop = FakeProductRepository();
    photos = FakePhotoCache();
  });

  Future<void> open(WidgetTester tester) => pumpApp(
    tester,
    FakeAuthRepository(stored: sessionOf('alice')),
    products: shop,
    photos: photos,
  );

  List<Product> many(int count) => <Product>[
    for (int n = 1; n <= count; n++) productOf(n),
  ];

  Future<void> pullDown(WidgetTester tester) async {
    await tester.fling(
      find.byType(RefreshIndicator),
      const Offset(0, 400),
      1000,
    );
    await tester.pumpAndSettle();
  }

  testWidgets('shows price and availability of each product', (
    WidgetTester tester,
  ) async {
    shop.products = <Product>[productOf(1), productOf(2, available: 0)];
    await open(tester);

    expect(find.text('Product 1'), findsOneWidget);
    expect(find.text('USD 1.00'), findsOneWidget);
    expect(find.text('5 available'), findsOneWidget);
    expect(find.text(AppStrings.shop.outOfStock), findsOneWidget);
  });

  void useScreen(WidgetTester tester, Size size) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  /// How many products are next to each other at the top.
  int columns(WidgetTester tester) {
    final Iterable<Element> tiles = find.byType(ProductTile).evaluate();
    final List<double> tops = <double>[
      for (final Element tile in tiles)
        (tile.renderObject! as RenderBox).localToGlobal(Offset.zero).dy,
    ];
    return tops.where((double top) => top == tops.first).length;
  }

  testWidgets('is a grid with more columns on a wide screen', (
    WidgetTester tester,
  ) async {
    shop.products = many(12);
    useScreen(tester, const Size(360, 640));
    await open(tester);
    expect(columns(tester), 2);

    tester.view.physicalSize = const Size(800, 640);
    await tester.pumpAndSettle();
    expect(columns(tester), 4);
  });

  testWidgets('shows the first photo of each product', (
    WidgetTester tester,
  ) async {
    photos.add(2);
    shop.products = <Product>[
      productOf(1, images: <int>[1, 2]),
      productOf(2),
    ];
    await open(tester);
    await loadPhotos(tester);
    expect(photos.asked, <String>['https://shop/1/small']);
    expect(photoWidths(tester), hasLength(1));
    expect(find.byIcon(Icons.image_outlined), findsOneWidget);
  });

  testWidgets('pulling down loads the photos that failed', (
    WidgetTester tester,
  ) async {
    shop
      ..products = <Product>[
        productOf(1, images: <int>[1]),
      ]
      ..onPhone = <Product>[
        productOf(1, images: <int>[1]),
      ]
      ..failure = const NetworkFailure();
    await open(tester);
    await loadPhotos(tester);
    expect(photoWidths(tester), isEmpty);

    shop.failure = null;
    photos.add(1);
    await pullDown(tester);
    await loadPhotos(tester);
    expect(photoWidths(tester), hasLength(1));
  });

  testWidgets('scrolling does not ask for failed photos again', (
    WidgetTester tester,
  ) async {
    shop.products = <Product>[
      for (int n = 1; n <= 12; n++) productOf(n, images: <int>[n]),
    ];
    await open(tester);
    await loadPhotos(tester);

    final TestGesture finger = await tester.startGesture(
      tester.getCenter(find.byType(RefreshIndicator)),
    );
    for (int i = 0; i < 20; i++) {
      await finger.moveBy(const Offset(0, -5));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await finger.up();
    await tester.pumpAndSettle();
    expect(photos.asked.toSet(), hasLength(photos.asked.length));
  });

  testWidgets('is a list when the text is large', (WidgetTester tester) async {
    useSmallPhone(tester);
    shop.products = <Product>[
      const Product(
        id: 'long',
        category: 'Lighting',
        name: 'Extraordinarily adjustable desk lamp',
        description: '',
        price: '1234567.00',
        currency: 'USD',
        available: 12345,
      ),
      ...many(3),
    ];
    await open(tester);
    expect(columns(tester), 1);
    expect(
      tester.getTopLeft(find.byType(ProductPhoto).first).dy,
      closeTo(
        tester.getTopLeft(find.textContaining('Extraordinarily')).dy,
        AppSpacing.md,
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('fits a phone that is dark', (WidgetTester tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    useScreen(tester, const Size(320, 560));
    shop.products = many(4);
    await open(tester);
    final BuildContext tile = tester.element(find.byType(ProductTile).first);
    expect(Theme.of(tile).brightness, Brightness.dark);
    expect(columns(tester), 2);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a screen reader hears one button per product', (
    WidgetTester tester,
  ) async {
    final SemanticsHandle semantics = tester.ensureSemantics();
    await open(tester);
    expect(
      tester.getSemantics(find.byType(ProductTile).first),
      containsSemantics(
        label: 'Product 1\nUSD 1.00\n5 available',
        isButton: true,
        hasTapAction: true,
      ),
    );
    semantics.dispose();
  });

  testWidgets('loads the next products while scrolling, up to the last', (
    WidgetTester tester,
  ) async {
    shop.products = many(45);
    await open(tester);
    expect(shop.listed, hasLength(1));

    await tester.scrollUntilVisible(
      find.text('Product 45'),
      400,
      scrollable: find.descendant(
        of: find.byType(RefreshIndicator),
        matching: find.byType(Scrollable),
      ),
    );
    await tester.pumpAndSettle();

    expect(shop.listed.map(((ProductFilter, int) r) => r.$2), <int>[0, 1, 2]);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('fills a screen that is taller than one page', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1000, 6000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    shop.products = many(45);
    await open(tester);
    expect(find.text('Product 45'), findsOneWidget);
  });

  testWidgets('a next page that fails can be tried again', (
    WidgetTester tester,
  ) async {
    shop.products = many(25);
    await open(tester);
    shop.failure = const NetworkFailure();
    final Finder list = find.descendant(
      of: find.byType(RefreshIndicator),
      matching: find.byType(Scrollable),
    );
    final Finder retry = find.text(AppStrings.common.retry);
    await tester.scrollUntilVisible(retry, 400, scrollable: list);
    expect(find.text(StringsError.network), findsOneWidget);

    shop.failure = null;
    await tester.ensureVisible(retry);
    await tester.tap(retry);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Product 25'),
      400,
      scrollable: list,
    );
  });

  testWidgets('searches once, after a pause in typing', (
    WidgetTester tester,
  ) async {
    shop.products = many(12);
    await open(tester);

    await tester.enterText(productSearch, 'product');
    await tester.pump(const Duration(milliseconds: 100));
    await tester.enterText(productSearch, 'product 11');
    await tester.pumpAndSettle(const Duration(milliseconds: 500));

    expect(shop.listed.skip(1), <(ProductFilter, int)>[
      (const ProductFilter(search: 'product 11'), 0),
    ]);
    expect(find.text('Product 11'), findsOneWidget);
    expect(find.text('Product 1'), findsNothing);

    await tester.tap(find.byTooltip(AppStrings.shop.clearSearch));
    await tester.pumpAndSettle();
    expect(find.text('Product 1'), findsOneWidget);
  });

  testWidgets('says when a search finds nothing', (WidgetTester tester) async {
    await open(tester);
    await tester.enterText(productSearch, 'teapot');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.shop.nothingFound), findsOneWidget);
  });

  testWidgets('searching for the same again keeps the list', (
    WidgetTester tester,
  ) async {
    await open(tester);
    await tester.enterText(productSearch, 'product 1');
    await tester.pumpAndSettle(const Duration(milliseconds: 500));
    expect(shop.listed, hasLength(2));

    shop.failure = const NetworkFailure();
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    expect(shop.listed, hasLength(2));
    expect(find.text('Product 1'), findsOneWidget);
  });

  testWidgets('coming back from a product leaves the keyboard closed', (
    WidgetTester tester,
  ) async {
    await open(tester);
    await tester.enterText(productSearch, 'product');
    await tester.pumpAndSettle(const Duration(milliseconds: 500));
    await tester.tap(find.text('Product 1'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(productSearch, findsOneWidget);
    expect(tester.testTextInput.isVisible, isFalse);
  });

  testWidgets('fits a small phone on its side with the keyboard open', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(640, 360);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await open(tester);
    expect(find.byType(ChoiceChip), findsWidgets);

    await tester.showKeyboard(productSearch);
    tester.view.viewInsets = const FakeViewPadding(bottom: 200);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.enterText(productSearch, 'product 2');
    await tester.pumpAndSettle(const Duration(milliseconds: 500));
    expect(find.text('Product 2'), findsOneWidget);
  });

  testWidgets('a screen reader names the search field, also when filled', (
    WidgetTester tester,
  ) async {
    final SemanticsHandle semantics = tester.ensureSemantics();
    await open(tester);
    await tester.enterText(productSearch, 'lamp');
    await tester.pumpAndSettle(const Duration(milliseconds: 500));
    expect(
      tester.getSemantics(find.byType(EditableText)),
      containsSemantics(
        isTextField: true,
        value: 'lamp',
        label: AppStrings.shop.searchHint,
      ),
    );
    semantics.dispose();
  });

  testWidgets('says when the shop is empty', (WidgetTester tester) async {
    shop.products = <Product>[];
    await open(tester);
    expect(find.text(AppStrings.shop.noProducts), findsOneWidget);
    expect(find.byType(ChoiceChip), findsNothing);
  });

  testWidgets('filters by category and back', (WidgetTester tester) async {
    shop.products = <Product>[productOf(1), productOf(2, category: 'Audio')];
    await open(tester);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Audio'));
    await tester.pumpAndSettle();
    expect(find.text('Product 1'), findsNothing);
    expect(find.text('Product 2'), findsOneWidget);

    await tester.tap(
      find.widgetWithText(ChoiceChip, AppStrings.shop.allCategories),
    );
    await tester.pumpAndSettle();
    expect(find.text('Product 1'), findsOneWidget);
  });

  testWidgets('pulling down shows new prices and categories', (
    WidgetTester tester,
  ) async {
    await open(tester);
    shop.products = <Product>[productOf(7, category: 'Garden')];
    await pullDown(tester);
    expect(find.text('USD 7.00'), findsOneWidget);
    expect(find.text('USD 1.00'), findsNothing);
    expect(find.widgetWithText(ChoiceChip, 'Garden'), findsOneWidget);
  });

  testWidgets('a failed refresh keeps the products and says why', (
    WidgetTester tester,
  ) async {
    await open(tester);
    shop.failure = const NetworkFailure();
    await tester.fling(
      find.byType(RefreshIndicator),
      const Offset(0, 400),
      1000,
    );
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Product 1'), findsOneWidget);
    expect(find.text(AppStrings.common.staleData), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(SnackBar),
        matching: find.text(StringsError.network),
      ),
      findsOneWidget,
    );
    await tester.pumpAndSettle(const Duration(seconds: 5));
  });

  testWidgets('without a connection it shows the products on the phone', (
    WidgetTester tester,
  ) async {
    shop
      ..onPhone = <Product>[productOf(1), productOf(2, category: 'Garden')]
      ..failure = const NetworkFailure();
    await open(tester);
    expect(find.text(AppStrings.common.staleData), findsOneWidget);
    expect(find.text('Product 1'), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);

    await tester.ensureVisible(find.widgetWithText(ChoiceChip, 'Garden'));
    await tester.tap(find.widgetWithText(ChoiceChip, 'Garden'));
    await tester.pumpAndSettle();
    expect(find.text('Product 1'), findsNothing);

    shop.failure = null;
    await tester.fling(
      find.byType(RefreshIndicator),
      const Offset(0, 400),
      1000,
    );
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.common.staleData), findsNothing);
  });

  testWidgets('a shop that does not load can be tried again', (
    WidgetTester tester,
  ) async {
    shop.failure = const ServerFailure();
    await open(tester);
    expect(find.text(StringsError.server), findsOneWidget);
    expect(find.text(AppStrings.shop.categoriesFailed), findsOneWidget);

    shop.failure = null;
    await tester.tap(find.text(AppStrings.common.retry).last);
    await tester.pumpAndSettle();
    expect(find.text('Product 1'), findsOneWidget);
    expect(find.widgetWithText(ChoiceChip, 'Lighting'), findsOneWidget);
  });
}
