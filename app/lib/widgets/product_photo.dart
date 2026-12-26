import 'package:cached_network_image/cached_network_image.dart';
import 'package:core/core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/photo_cache.dart';

/// A photo of a product that fills the space it gets, without cutting anything
/// off. Without one, or if it does not load, the space shows a neutral picture.
///
/// Screen readers skip it: the name of the product is always next to it.
class ProductPhoto extends ConsumerStatefulWidget {
  const ProductPhoto(
    this.image, {
    required this.side,
    this.large = false,
    this.zoomable = false,
    super.key,
  });

  final ProductImage? image;

  /// The longer side of the space, which is the size to decode for.
  final double side;

  /// Whether to load the large file. The small one is shown until it is there.
  final bool large;

  /// Decodes every pixel, so that there is something to see closer.
  final bool zoomable;

  @override
  ConsumerState<ProductPhoto> createState() => _ProductPhotoState();
}

class _ProductPhotoState extends ConsumerState<ProductPhoto> {
  /// The files that did not load.
  final Set<String> _failed = <String>{};

  /// Changes to try again.
  int _attempt = 0;

  @override
  void didUpdateWidget(ProductPhoto oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Every answer of the server makes new objects. With one, there may be a
    // connection again. Being drawn again, as while scrolling, is no reason.
    if (_failed.isNotEmpty && !identical(widget.image, oldWidget.image)) {
      _attempt++;
      if (widget.image != oldWidget.image) _failed.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final ProductImage? image = widget.image;
    final Widget neutral = Center(
      child: Icon(Icons.image_outlined, color: colors.onSurfaceVariant),
    );
    return ExcludeSemantics(
      child: ColoredBox(
        color: colors.surfaceContainerHighest,
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            if (image == null)
              neutral
            else ...<Widget>[
              _file(image.small, missing: neutral),
              if (widget.large)
                _file(image.large, missing: const SizedBox.shrink()),
            ],
          ],
        ),
      ),
    );
  }

  Widget _file(String address, {required Widget missing}) {
    final BaseCacheManager cache = ref.watch(photoCacheProvider);
    final int pixels = (widget.side * MediaQuery.devicePixelRatioOf(context))
        .ceil();
    final ImageProvider file = CachedNetworkImageProvider(
      address,
      cacheManager: cache,
    );
    return Image(
      key: ValueKey<(String, int)>((address, _attempt)),
      image: widget.zoomable
          ? file
          : ResizeImage(
              file,
              width: pixels,
              height: pixels,
              policy: ResizeImagePolicy.fit,
            ),
      fit: BoxFit.contain,
      frameBuilder: (_, Widget child, int? frame, bool atOnce) {
        if (frame != null || atOnce) {
          _failed.remove(address);
          return child;
        }
        // While it is tried again, the picture does not flicker.
        return _failed.contains(address) ? missing : const SizedBox.shrink();
      },
      errorBuilder: (_, _, _) {
        _failed.add(address);
        return missing;
      },
    );
  }
}
