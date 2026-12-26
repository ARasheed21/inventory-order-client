import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The product photos on this phone. They stay after signing out, because they
/// are public.
///
/// Made when the first photo is shown, so after `main` has set the pins that
/// its HTTP client has to follow.
final Provider<BaseCacheManager> photoCacheProvider =
    Provider<BaseCacheManager>(
      (Ref ref) => CacheManager(
        Config(
          'productPhotos',
          stalePeriod: const Duration(days: 30),
          maxNrOfCacheObjects: 500,
        ),
      ),
    );
