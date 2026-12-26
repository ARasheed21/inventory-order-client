import 'dart:async';
import 'dart:math';

import 'package:core/core.dart';
import 'package:flutter/material.dart';

import '../../../widgets/product_photo.dart';
import '../screens/photo_screen.dart';
import 'photo_hero.dart';

/// The photos of a product, to swipe through. A tap opens one full screen.
class ProductGallery extends StatefulWidget {
  const ProductGallery(this.product, {super.key});

  final Product product;

  @override
  State<ProductGallery> createState() => _ProductGalleryState();
}

class _ProductGalleryState extends State<ProductGallery> {
  final PageController _pages = PageController();
  int _page = 0;

  @override
  void didUpdateWidget(ProductGallery oldWidget) {
    super.didUpdateWidget(oldWidget);
    // The photo on screen may have been deleted.
    _page = min(_page, max(0, widget.product.images.length - 1));
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _open() => unawaited(
    // Above the tabs. It closes together with the page below, for example when
    // the login expires.
    Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => PhotoScreen(widget.product, first: _page),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final Product product = widget.product;
    final int count = product.images.length;
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints space) {
        // The name and price below stay in sight.
        final double height = min(
          space.maxWidth,
          MediaQuery.sizeOf(context).height / 2,
        );
        final double side = max(space.maxWidth, height);
        return SizedBox(
          height: height,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            child: Stack(
              fit: StackFit.expand,
              children: <Widget>[
                if (count == 0)
                  PhotoHero(
                    id: product.id,
                    child: ProductPhoto(null, side: side),
                  )
                else
                  PageView.builder(
                    controller: _pages,
                    allowImplicitScrolling: true,
                    itemCount: count,
                    onPageChanged: (int page) => setState(() => _page = page),
                    itemBuilder: (_, int index) => Semantics(
                      container: true,
                      image: true,
                      label: AppStrings.shop.photo(
                        index + 1,
                        count,
                        product.name,
                      ),
                      onTapHint: AppStrings.shop.openPhoto,
                      child: GestureDetector(
                        onTap: _open,
                        child: PhotoHero(
                          id: product.id,
                          // Another one would jump to the first one's place.
                          enabled: index == 0 && _page == 0,
                          child: ProductPhoto(
                            product.images[index],
                            side: side,
                            large: true,
                          ),
                        ),
                      ),
                    ),
                  ),
                if (count > 1)
                  PositionedDirectional(
                    end: AppSpacing.sm,
                    bottom: AppSpacing.sm,
                    child: _Count(_page + 1, count),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Count extends StatelessWidget {
  const _Count(this.number, this.count);

  final int number;
  final int count;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    // Screen readers hear it with the photo.
    return ExcludeSemantics(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.inverseSurface,
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.xs,
          ),
          child: Text(
            AppStrings.shop.photoCount(number, count),
            style: TextStyle(color: colors.onInverseSurface),
          ),
        ),
      ),
    );
  }
}
