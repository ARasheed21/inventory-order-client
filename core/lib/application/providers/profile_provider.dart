import 'dart:async';

import 'package:riverpod/riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/entities/profile.dart';
import '../async_state.dart';
import 'auth_provider.dart';

part 'profile_provider.g.dart';

/// Who is logged in, as the server sees it (FR-010).
@riverpod
class ProfileNotifier extends _$ProfileNotifier {
  @override
  AsyncState<Profile> build() {
    unawaited(Future<void>.microtask(_load));
    return const AsyncState<Profile>.loading();
  }

  Future<void> reload() {
    state = const AsyncState<Profile>.loading();
    return _load();
  }

  Future<void> _load() async {
    // Keeps the notifier usable when the page closes before the answer.
    final KeepAliveLink link = ref.keepAlive();
    try {
      state = (await ref.read(authRepositoryProvider).fetchProfile()).fold(
        AsyncState<Profile>.error,
        AsyncState<Profile>.data,
      );
    } finally {
      link.close();
    }
  }
}
