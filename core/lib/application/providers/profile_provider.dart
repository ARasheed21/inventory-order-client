import 'dart:async';

import 'package:fpdart/fpdart.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/entities/profile.dart';
import '../../domain/failures.dart';
import '../async_state.dart';
import 'auth_provider.dart';

part 'profile_provider.g.dart';

/// Who is logged in, as the server sees it (FR-010).
@riverpod
class ProfileNotifier extends _$ProfileNotifier {
  /// The running load. Only its answer counts: not one that a newer load
  /// replaced, nor one that arrives when the page is closed, because the
  /// next page may belong to another customer.
  Object? _running;

  @override
  AsyncState<Profile> build() {
    final Object first = _running = Object();
    ref.onDispose(() => _running = null);
    scheduleMicrotask(() {
      if (identical(_running, first)) unawaited(_load());
    });
    return const AsyncState<Profile>.loading();
  }

  Future<void> reload() {
    state = const AsyncState<Profile>.loading();
    return _load();
  }

  Future<void> _load() async {
    final Object load = _running = Object();
    final Either<Failure, Profile> result = await ref
        .read(authRepositoryProvider)
        .fetchProfile();
    if (!identical(_running, load)) return;
    state = result.fold(AsyncState<Profile>.error, AsyncState<Profile>.data);
  }
}
