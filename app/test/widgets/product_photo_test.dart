import 'package:core/core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory_app/config/photo_cache.dart';
import 'package:inventory_app/widgets/product_photo.dart';

import '../support/fake_photo_cache.dart';

const String _small = 'https://shop/a/small';
const String _large = 'https://shop/a/large';
const ProductImage _photo = ProductImage(small: _small, large: _large);

/// The same photo, as the next answer of the server gives it.
ProductImage photoAgain() =>
    ProductImage(small: _photo.small, large: _photo.large);

void main() {
  late FakePhotoCache cache;

  setUp(() {
    cache = FakePhotoCache();
    cache.files[_small] = pictureOf(480, 240);
    cache.files[_large] = pictureOf(1200, 600);
  });

  Future<void> show(WidgetTester tester, ProductPhoto photo) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[photoCacheProvider.overrideWithValue(cache)],
        child: MaterialApp(
          home: Center(child: SizedBox.square(dimension: 100, child: photo)),
        ),
      ),
    );
    await loadPhotos(tester);
  }

  final Finder neutral = find.byIcon(Icons.image_outlined);

  testWidgets('loads the small file, decoded at the size it is drawn', (
    WidgetTester tester,
  ) async {
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await show(tester, const ProductPhoto(_photo, side: 100));
    expect(cache.asked, <String>[_small]);
    expect(photoWidths(tester), <int>[200]);
    expect(neutral, findsNothing);
  });

  testWidgets('shows the small file until the large one is there', (
    WidgetTester tester,
  ) async {
    cache.files.remove(_large);
    await show(tester, const ProductPhoto(_photo, side: 600, large: true));
    expect(cache.asked, <String>[_small, _large]);
    expect(photoWidths(tester), <int>[480]);
    expect(neutral, findsNothing);

    cache.files[_large] = pictureOf(1200, 600);
    await show(tester, ProductPhoto(photoAgain(), side: 600, large: true));
    expect(photoWidths(tester).last, greaterThan(480));
  });

  testWidgets('keeps every detail of a photo that can be zoomed', (
    WidgetTester tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await show(
      tester,
      const ProductPhoto(_photo, side: 100, large: true, zoomable: true),
    );
    expect(photoWidths(tester).last, 1200);
  });

  testWidgets('shows a neutral picture without a photo', (
    WidgetTester tester,
  ) async {
    await show(tester, const ProductPhoto(null, side: 100));
    expect(neutral, findsOneWidget);
    expect(cache.asked, isEmpty);
    expect(tester.getSize(find.byType(ProductPhoto)), const Size(100, 100));
  });

  testWidgets('a photo that failed is loaded again with the next answer', (
    WidgetTester tester,
  ) async {
    cache.files.clear();
    await show(tester, const ProductPhoto(_photo, side: 100));
    expect(neutral, findsOneWidget);
    expect(tester.takeException(), isNull);

    cache.files[_small] = pictureOf(480, 240);
    // Drawing it again is no reason to try.
    // ignore: prefer_const_constructors
    await show(tester, ProductPhoto(_photo, side: 100));
    expect(cache.asked, hasLength(1));

    await show(tester, ProductPhoto(photoAgain(), side: 100));
    expect(neutral, findsNothing);
    expect(photoWidths(tester), hasLength(1));

    // One that is there is not.
    await show(tester, ProductPhoto(photoAgain(), side: 100));
    expect(cache.asked, hasLength(2));
  });

  testWidgets('a damaged file is like none', (WidgetTester tester) async {
    cache.files[_small] = pictureOf(480, 240).sublist(0, 20);
    await show(tester, const ProductPhoto(_photo, side: 100));
    expect(neutral, findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a screen reader does not hear about it', (
    WidgetTester tester,
  ) async {
    final SemanticsHandle semantics = tester.ensureSemantics();
    await show(tester, const ProductPhoto(_photo, side: 100));
    expect(
      find.semantics.byPredicate(
        (SemanticsNode node) => node.getSemanticsData().flagsCollection.isImage,
      ),
      findsNothing,
    );
    semantics.dispose();
  });
}
