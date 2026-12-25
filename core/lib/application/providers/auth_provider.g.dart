// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$authRepositoryHash() => r'990b4f2b809192e073db3dc8a867d859b111321a';

/// The repository registered by `configureCore`; tests override it.
///
/// Copied from [authRepository].
@ProviderFor(authRepository)
final authRepositoryProvider = Provider<AuthRepository>.internal(
  authRepository,
  name: r'authRepositoryProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$authRepositoryHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef AuthRepositoryRef = ProviderRef<AuthRepository>;
String _$currentUserHash() => r'0178043c163dfcf9e08dfab0de34068f9c1a8821';

/// The id of whoever is logged in, or `null`. Whatever belongs to one customer
/// watches this, so that it starts again for the next one.
///
/// Copied from [CurrentUser].
@ProviderFor(CurrentUser)
final currentUserProvider = NotifierProvider<CurrentUser, String?>.internal(
  CurrentUser.new,
  name: r'currentUserProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$currentUserHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$CurrentUser = Notifier<String?>;
String _$loginWaitHash() => r'4ad6a08e3cc15c88b8acba42ab4fda496de7960a';

/// Counts down until the server accepts a login again. Kept outside the login
/// page, because leaving the page does not end the wait. `null`: no wait.
///
/// Copied from [LoginWait].
@ProviderFor(LoginWait)
final loginWaitProvider = NotifierProvider<LoginWait, LoginWaitTime?>.internal(
  LoginWait.new,
  name: r'loginWaitProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$loginWaitHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$LoginWait = Notifier<LoginWaitTime?>;
String _$authNotifierHash() => r'296da48f17c470dd7f212a1dc8c9b1376fa35d02';

/// Login, registration and logout for the screens.
///
/// Who is logged in is not kept here: route guards ask
/// [AuthRepository.current], so there is one source of truth.
///
/// Copied from [AuthNotifier].
@ProviderFor(AuthNotifier)
final authNotifierProvider =
    AutoDisposeNotifierProvider<AuthNotifier, AuthState>.internal(
      AuthNotifier.new,
      name: r'authNotifierProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$authNotifierHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$AuthNotifier = AutoDisposeNotifier<AuthState>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
