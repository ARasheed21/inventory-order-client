import 'package:core/core.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../config/router.dart';
import '../../../widgets/product_photo.dart';
import 'photo_hero.dart';
import 'stock_text.dart';

/// One product in the shop, which opens its page: the photo above the texts
/// in the grid, or to their left in the list for large text.
class ProductTile extends StatelessWidget {
  const ProductTile(this.product, {required this.width, super.key})
    : inList = false;

  const ProductTile.inList(this.product, {super.key})
    : inList = true,
      width = 72;

  final Product product;

  /// Both sides of the photo.
  final double width;
  final bool inList;

  @override
  Widget build(BuildContext context) {
    final Widget photo = SizedBox.square(
      dimension: width,
      child: PhotoHero(
        id: product.id,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          child: ProductPhoto(product.images.firstOrNull, side: width),
        ),
      ),
    );
    final Widget texts = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          product.name,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.titleSmall,
        ),
        Text(AppStrings.shop.price(product.price, product.currency)),
        StockText(product),
      ],
    );
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          onTap: () {
            // Otherwise the keyboard opens again when coming back.
            FocusManager.instance.primaryFocus?.unfocus();
            context.go(AppRoutes.product(product.id));
          },
          child: inList
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    photo,
                    const SizedBox(width: AppSpacing.md),
                    Expanded(child: texts),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    photo,
                    const SizedBox(height: AppSpacing.sm),
                    texts,
                  ],
                ),
        ),
      ),
    );
  }
}
