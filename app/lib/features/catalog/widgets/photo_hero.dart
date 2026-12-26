import 'package:flutter/material.dart';

/// Lets the photo of a product grow from the shop into its page, unless the
/// phone asks for reduced motion.
class PhotoHero extends StatelessWidget {
  const PhotoHero({
    required this.id,
    required this.child,
    this.enabled = true,
    super.key,
  });

  /// Marks the photo that is on its way.
  static const Key flight = Key('photoFlight');

  /// The product.
  final String id;
  final bool enabled;
  final Widget child;

  @override
  Widget build(BuildContext context) => HeroMode(
    enabled: enabled && !MediaQuery.disableAnimationsOf(context),
    child: Hero(
      tag: 'photo of $id',
      // The one of the shop has already loaded.
      flightShuttleBuilder:
          (
            _,
            _,
            HeroFlightDirection direction,
            BuildContext from,
            BuildContext to,
          ) => KeyedSubtree(
            key: flight,
            child:
                ((direction == HeroFlightDirection.push ? from : to).widget
                        as Hero)
                    .child,
          ),
      child: child,
    ),
  );
}
