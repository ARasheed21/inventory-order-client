import 'package:riverpod/riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/repositories/device_repository.dart';
import '../injection.dart';

part 'device_provider.g.dart';

/// The repository registered by `configureCore`; tests override it.
@Riverpod(keepAlive: true)
DeviceRepository deviceRepository(Ref ref) => getIt<DeviceRepository>();
