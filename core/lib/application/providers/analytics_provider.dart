import 'package:app_telemetry/app_telemetry.dart';
import 'package:riverpod/riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../injection.dart';

part 'analytics_provider.g.dart';

/// What `configureCore` was given; tests that look at events override it, and
/// all others count nothing.
@Riverpod(keepAlive: true)
Analytics analytics(Ref ref) =>
    getIt.isRegistered<Analytics>() ? getIt<Analytics>() : const NoAnalytics();
