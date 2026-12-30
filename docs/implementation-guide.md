
---

# Implementation Guide & Technical Blueprint

## Overview
This guide provides the specific libraries, folder structures, and code patterns used to fulfill the Project Constitution. **This document is mutable**—update it when you swap dependencies or restructure modules.

---

## 1. Monorepo & Folder Structure (Specifics)
- **Tool**: [`Melos`](https://melos.invertase.dev/) manages the workspace.
- **Packages**:
  - `core/` - Shared logic.
  - `app/` - Flutter mobile application.
  - `web/` - Jaspr web application.
- **`core` Package Layout** (by layer):
  ```
  lib/
  ├── core.dart (Public API export)
  ├── domain/
  │   ├── entities/
  │   ├── repositories/ (Interfaces)
  │   └── value_objects/
  ├── application/
  │   ├── injection.dart (get_it registrations)
  │   └── providers/ (Riverpod providers)
  ├── data/
  │   ├── cache/
  │   ├── network/ (HTTP client, generated API client)
  │   ├── realtime/ (STOMP channel)
  │   └── repositories/ (Implementations)
  ├── infrastructure/
  │   ├── config/ (Environment)
  │   ├── database/ (Drift tables and queries)
  │   ├── observability/
  │   └── security/ (Credential storage)
  ├── constants/ (User-visible strings)
  └── design/ (Design tokens)
  ```
  A file stays directly in `domain/` or `application/` only when several folders or
  layers share it (`failures.dart`, `resource_key.dart`, `async_state.dart`).
- **`app` Package Layout** (by feature):
  ```
  lib/
  ├── main.dart
  ├── config/ (App setup: router, session gate, theme, environment)
  ├── widgets/ (Widgets that belong to no feature)
  └── features/
      └── <feature>/
          ├── screens/ (What the router opens)
          └── widgets/ (The feature's other widgets and UI helpers)
  ```
  - Every feature uses these two folders and nothing beside them. A folder is left out while it
    would be empty.
  - There is no `presentation/` folder: the whole `app` package is presentation. The other
    layers of a feature are in `core`.
  - A feature may use another feature's `widgets/`, but not its `screens/`.
- **Tests** in `core/test/` and `app/test/features/` use the same folders as `lib/`.
- **`web` Package Layout**: `lib/config/`, `lib/pages/`, `lib/routes/`, `main.client.dart`. Shared parts go
  into `lib/components/` and `lib/layouts/` once there are any.

---

## 2. State Management (Tools)
- **Library**: [`Riverpod`](https://riverpod.dev/) with `riverpod_generator` for code-generation.
- **Provider Types**: Use `Provider` (static), `FutureProvider`, `StreamProvider`, and `NotifierProvider`.
- **UI Consumption**: Use `ref.watch` for data, `ref.listen` for side-effects, and `ref.read` for callbacks.
- **MVVM Pattern**: Use `Notifier` classes (`@riverpod`) to encapsulate business logic for a specific feature.

---

## 3. Data Layer (Tools & Patterns)
- **HTTP Client**: [`Dio`](https://pub.dev/packages/dio).
  - *Interceptors*: JWT injection, automatic 401 token refresh, logging (dev), error mapping.
- **Local Database**: [`Drift`](https://drift.simonbinder.eu/) (SQLite) keeps products and orders
  for the time without a connection (spec 007-offline-release).
  - Repositories use `SavedData` (`core/data/cache/`), which knows the current login and never
    fails. Behind it is a `SavedDataStore`: `SavedDatabase` on the phone, `NoSavedData` on the web.
  - `app` opens the database file, so `core` stays free of native code.
  - Saved data belongs to one login and is deleted with it. A new table needs an owner column and
    a line in `SavedDatabase.clear`.
  - After changing a table, raise `schemaVersion` and add a migration.
- **Product Photos**: [`cached_network_image`](https://pub.dev/packages/cached_network_image) with the
  file cache in `app/lib/config/photo_cache.dart` (spec 008-product-images).
  - Show a photo only with `ProductPhoto`. It decodes at the size on screen, falls back to a neutral
    picture and tries a failed photo again with the next data.
  - The contract gives addresses like `/images/…`; `ProductRepositoryImpl` completes them with the
    address of the API.
  - In tests, `pumpApp` uses `FakePhotoCache`; call `loadPhotos` before looking at a photo.
  - `flutter_cache_manager` stays below 3.6.0, which needs a newer Dart.
- **Payments**: `PaymentSheet` (`core/domain/repositories/`) opens the checkout screen, and only
  `app/lib/config/payments.dart` knows Paymob (spec 012-paymob-checkout).
  - What the screen answers decides only what the app shows next. An order is paid when the server
    says so.
  - Paymob's SDK has no version tags, so `pubspec.yaml` names a commit. Its Android library comes
    as a folder in the plugin, see `app/android/build.gradle.kts`.
- **Remote Settings**: `ShopSettings` (`app/lib/config/remote_settings.dart`) lists what can be changed in Firebase without a
  release (spec 013-remote-settings). Read a setting through its provider, which follows changes.
  - Each needs a built-in value with which the app works. Never a secret, a server address or a certificate pin.
  - `core` does not know them. What must not be passed around the app is decided by the server.
  - In tests, `pumpApp` takes `FixedRemoteSettings`.
- **Result Handling**: Use [`fpdart`](https://pub.dev/packages/fpdart) `Either<Failure, T>` for repository returns.
- **Real-Time**: STOMP over WebSocket. Connect after Auth, subscribe to `/user/queue/orders`
  and `/topic/orders/{orderId}`. Mobile: `stomp_dart_client` over raw WebSocket; web:
  `stompjs` + `sockjs-client`. Shared lifecycle in `core/data/realtime/`; pushes are hints —
  re-fetch authoritative data over REST after each push.

---

## 4. Routing (Specifics)
- **Flutter**: [`go_router`](https://pub.dev/packages/go_router) with `ShellRoute` for bottom nav, `AuthGuard`, and `GuestGuard`.
- **Web (Jaspr)**: [`jaspr_router`](https://pub.dev/packages/jaspr_router) with nested routes and guard redirects.

---

## 5. Theming & Styling (Specifics)
- **Flutter**: `ThemeData` with custom extensions. Use predefined `AppColors`, `AppSpacing`, `AppRadius`, `AppTypography` from `core`. Never use raw `Colors.` constants.
- **Web (Jaspr)**: [`jaspr_tailwind`](https://pub.dev/packages/jaspr_tailwind). Use utility classes only.
  - Responsive: `sm:`, `md:`, `lg:` prefixes.
  - Dark mode: `dark:` prefix.
  - Tailwind config mirrors `AppSpacing` and `AppColors` via CSS variables.

---

## 6. Dependency Injection (Tools)
- **Library**: [`get_it`](https://pub.dev/packages/get_it) for service singletons (Clients, DB, Repos).
- **Registration**: Core services registered in `core/application/injection.dart`. Platform-specific services registered in respective `main.dart` files.
- **Riverpod Wrappers**: Riverpod providers wrap `get_it` instances or use `Provider` for pure dependencies.

---

## 7. Security Implementation (Specifics)
- **Token Storage**: 
  - Flutter: [`flutter_secure_storage`](https://pub.dev/packages/flutter_secure_storage).
  - Web: `httpOnly` secure cookies (preferred) or encrypted localStorage.
- **Certificate Pinning**:
  `PinnedHttpOverrides` (`app/lib/config/certificate_pinning.dart`) checks the server's public key
  for every HTTP client and WebSocket when the connection opens, also for photos. Do not use
  `badCertificateCallback` for this: Dart only calls it for certificates that are already invalid.
- **Private Data in Reports**: `describeError` (`app/lib/config/observability.dart`) decides what a crash
  report says about an error. Everything it does not know is reported by its type only.
- **Obfuscation**:
  - Flutter: `app/tool/build_release.sh` builds, signs and checks the release.
  - Web: `jaspr build --release` (minifies/mangles JS).
- **Web Headers**: Implement CSP headers and enforce HTTPS.

---

## 8. Testing Specifics
- **Unit Tests**: `test/` folders using `package:test`.
- **Flutter Widget Tests**: `WidgetTester` with `ProviderContainer` overrides.
- **Jaspr Component Tests**: `jaspr_test` to verify rendered Tailwind classes.
- **Integration**: `app/integration_test/` on an Android emulator against the real Spring Boot backend, started from its repository with the `dev,local` profiles (in-memory database, demo accounts).
- **Coverage**: Enforce ≥75% coverage for `core` (via `lcov` or `coveralls`).

---

## 9. Localization
- **Flutter**: `flutter_localizations` package.
- **Web**: Custom translation service.
- **Strings**: All user-visible strings stored in `core/lib/constants/strings.dart`.
- *Note*: Currently English-only, but structured for i18n (`.arb` files).

---

## 10. CI/CD Pipeline (Specifics)
- **Platform**: GitHub Actions.
- **Steps**: Lint → Format → Unit Tests → Integration (optional) → Build (APK/IPA/Web) → Deploy.
- **Deployment Targets**:
  - Web: none while the dashboard is paused.
  - Mobile: Firebase App Distribution.
- **Env**: `.env` files injected via GitHub Secrets.
- **Crash Reports**: Firebase Crashlytics through [`app_telemetry`](https://github.com/ARasheed21/flutter-app-telemetry)
  (spec 009-telemetry). `core` only calls `Reporter`. Both packages of the kit need the same `ref`.
- **Analytics**: Google Analytics through the same kit. Events are `ShopEvent`s in `core`, sent by the notifiers after the
  server's answer. Screens come from the router. A new event goes into the table of spec 009-telemetry first.

- **Push Messages**: `app_push_firebase` from the same repository (spec 011-push-notifications), with a `ref` of its own.
  `app/lib/features/notifications` registers the phone and opens the order; `core` only knows `DeviceRepository` and
  `OrderMessage`. The messages themselves are described in `contracts/push/notifications.md`.

---

## 11. Development Commands (Cheat Sheet)
- Setup: `git clone` → `melos bootstrap` → create `.env`
- Run App: `flutter run` (from `/app`)
- Run Web: `jaspr serve` (from `/web`)
- Code Gen: `melos run build` (watches for Drift/Riverpod generators)
- Tests: `melos run test`

---