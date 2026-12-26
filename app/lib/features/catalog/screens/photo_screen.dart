import 'package:core/core.dart';
import 'package:flutter/material.dart';

import '../../../widgets/product_photo.dart';

/// The photos of a product on the whole screen, to look at closely.
class PhotoScreen extends StatefulWidget {
  const PhotoScreen(this.product, {required this.first, super.key});

  final Product product;

  /// The photo to start with, from 0.
  final int first;

  @override
  State<PhotoScreen> createState() => _PhotoScreenState();
}

class _PhotoScreenState extends State<PhotoScreen> {
  late final PageController _pages = PageController(initialPage: widget.first);
  late int _page = widget.first;
  bool _zoomed = false;
  int _fingers = 0;

  void _count(int change) => setState(() => _fingers += change);

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final List<ProductImage> images = widget.product.images;
    return Scaffold(
      appBar: AppBar(
        title: images.length > 1
            ? ExcludeSemantics(
                child: Text(
                  AppStrings.shop.photoCount(_page + 1, images.length),
                ),
              )
            : null,
      ),
      body: Listener(
        onPointerDown: (_) => _count(1),
        onPointerUp: (_) => _count(-1),
        onPointerCancel: (_) => _count(-1),
        child: PageView.builder(
          controller: _pages,
          // Screen readers can go on to the next photo.
          allowImplicitScrolling: true,
          // Zoomed in, a swipe moves the photo. Two fingers zoom, also when only
          // one of them moves.
          physics: _zoomed || _fingers > 1
              ? const NeverScrollableScrollPhysics()
              : null,
          itemCount: images.length,
          onPageChanged: (int page) => setState(() => _page = page),
          itemBuilder: (_, int index) => Semantics(
            container: true,
            image: true,
            label: AppStrings.shop.photo(
              index + 1,
              images.length,
              widget.product.name,
            ),
            child: _ZoomablePhoto(
              images[index],
              onZoomed: (bool zoomed) => setState(() => _zoomed = zoomed),
            ),
          ),
        ),
      ),
    );
  }
}

/// Zooms with two fingers or a double tap.
class _ZoomablePhoto extends StatefulWidget {
  const _ZoomablePhoto(this.image, {required this.onZoomed});

  final ProductImage image;
  final ValueChanged<bool> onZoomed;

  @override
  State<_ZoomablePhoto> createState() => _ZoomablePhotoState();
}

class _ZoomablePhotoState extends State<_ZoomablePhoto> {
  static const double _closer = 2.5;

  final TransformationController _view = TransformationController();
  Offset _tapped = Offset.zero;
  Size? _screen;
  bool _zoomed = false;

  @override
  void initState() {
    super.initState();
    _view.addListener(_report);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final Size screen = MediaQuery.sizeOf(context);
    if (_screen != null && screen != _screen) {
      // The phone was turned. The old place may be outside the new screen.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _view.value = Matrix4.identity();
      });
    }
    _screen = screen;
  }

  @override
  void dispose() {
    _view.dispose();
    super.dispose();
  }

  void _report() {
    final bool zoomed = _view.value.getMaxScaleOnAxis() > 1.01;
    if (zoomed == _zoomed) return;
    setState(() => _zoomed = zoomed);
    widget.onZoomed(zoomed);
  }

  void _toggle() => _view.value = _zoomed
      ? Matrix4.identity()
      // Keeps the place under the finger where it is.
      : (Matrix4.identity()
          ..translateByDouble(
            _tapped.dx * (1 - _closer),
            _tapped.dy * (1 - _closer),
            0,
            1,
          )
          ..scaleByDouble(_closer, _closer, 1, 1));

  @override
  Widget build(BuildContext context) => GestureDetector(
    onDoubleTapDown: (TapDownDetails details) =>
        _tapped = details.localPosition,
    onDoubleTap: _toggle,
    child: InteractiveViewer(
      transformationController: _view,
      maxScale: 5,
      minScale: 1,
      // Otherwise it would keep swipes from turning the page.
      panEnabled: _zoomed,
      child: ProductPhoto(
        widget.image,
        side: MediaQuery.sizeOf(context).longestSide,
        large: true,
        zoomable: true,
      ),
    ),
  );
}
