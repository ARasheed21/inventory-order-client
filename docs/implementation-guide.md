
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
  │   ├── observability/
  │   └── security/ (Credential storage)
  ├── constants/ (User-visible strings)
  └── design/ (Design tokens)
  ```
  A file stays directly in `domain/` or `application/` only when several folders or
  layers share it (`failures.dart`, `resource_key.dart`, `async_state.dart`). `infrastructure/database/` (Drift)
  is added with the first feature that needs it.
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
- **Local Database (DEFERRED)**: [`Drift`](https://drift.simonbinder.eu/) (SQLite) is the
  designated persistence tool for feature epics that need an offline store. The foundation
  itself ships with **in-memory, session-scoped caching only** (`core/data/cache/`) — see
  spec 001-project-foundation FR-011. Do not introduce Drift until a feature epic requires
  persistent offline data.
  - When introduced: use stream queries for reactive UI, transactions for atomic writes,
    and mirror backend entities with appropriate indexes.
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
- **Certificate Pinning (Dio)**:
  ```dart
  dio.httpClientAdapter = IOHttpClientAdapter(
    createHttpClient: () {
      final client = HttpClient();
      client.badCertificateCallback = (cert, host, port) {
        if (kReleaseMode) {
          final pin = sha256.convert(cert.der).toString();
          return allowedPins.contains(pin);
        }
        return true;
      };
      return client;
    },
  );
  ```
- **Obfuscation**:
  - Flutter: `flutter build apk --obfuscate --split-debug-info=build/symbols`.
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
  - Web: Firebase Hosting.
  - Mobile: Firebase App Distribution.
- **Env**: `.env` files injected via GitHub Secrets.

---

## 11. Development Commands (Cheat Sheet)
- Setup: `git clone` → `melos bootstrap` → create `.env`
- Run App: `flutter run` (from `/app`)
- Run Web: `jaspr serve` (from `/web`)
- Code Gen: `melos run build` (watches for Drift/Riverpod generators)
- Tests: `melos run test`

---