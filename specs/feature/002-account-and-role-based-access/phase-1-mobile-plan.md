# Phase 1, Account (mobile): Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: use superpowers:executing-plans to implement this plan task by task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** a customer can register, log in, stay logged in after a restart, see their profile and log out, against the real backend.

**Architecture:** `core` keeps the domain, the repository and the Riverpod providers. `app` only draws state. The repository is the single owner of the session: route guards read `AuthRepository.current`, and the router refreshes on `watchSession()`.

**Tech stack:** Riverpod with `riverpod_generator`, get_it, Dio with the `dart-dio` generated client, fpdart, go_router, flutter_secure_storage.

**Spec:** [Flutter customer app: design and phases](https://claude.ai/artifact/S7PUkrVRKTf4ggAjm5hFfG), section "Phase 1", and [spec.md](spec.md) in this folder. PRD stories 1 to 7 and 32.

## Global constraints

- Contract first: behaviour comes from `contracts/`, never from backend source. Contract pointer: `533fbc8`.
- Only package addition: Riverpod (with its annotation and generator) in `core`.
- Clients import only `package:core/core.dart`. No raw colours in widgets. All user-visible text is in `core/lib/constants/strings.dart` or `StringsError`.
- `core` coverage stays at 75% or more. Analyzer and formatter are clean in every package.
- Jaspr gets no new screens, but `web/` must keep compiling and its tests must pass.
- Live updates belong to phase 4: the mobile app does not open the socket in this phase.

## Review focus

1. Logout while a refresh is in flight: the late answer must not log the user back in.
2. A refresh that fails with 401, on the same Dio as the request that triggered it: must not hang.
3. Broken or unreadable secure storage at startup: login page, not a crash.
4. A second customer on the same phone: must not see the first one's cached data.
5. Logout without a connection: still logs out on the phone.

## Tasks

### Task 1: Contract, generated client and address

**Files:** `contracts` (pointer), `core/lib/data/network/generated/**`, `core/tool/generate_api.dart`, `core/lib/data/repositories/order_repository_impl.dart`, `.env.example`, `web/web/env.example.json`, `README.md`

- [x] Move the submodule to `533fbc8`; generate with openapi-generator 7.25.0 (`dart-dio`) through a script, so the next phases repeat it with one command.
- [x] Failing test: `OrderRepositoryImpl.listOrders` calls `/orders` and reads `content` of the page. Then adapt it.
- [x] `API_BASE_URL` ends in `/api` everywhere, because contract paths are relative to `/api`.

### Task 2: Error mapping

**Files:** `core/lib/domain/failures.dart`, `core/lib/data/network/failure_mapper.dart`, `core/test/data/network/failure_mapper_test.dart`

**Produces:** `ConflictFailure({String? message})`; `ValidationFailure.serverMessage` → `String?`.

- [x] Tests: 409 → `ConflictFailure` with the server's message, or a neutral text without one; 400 → `ValidationFailure` with the message; 429 → `RateLimitedFailure` with `Retry-After`, 60 s without the header; 401 → `AuthenticationFailure`.

### Task 3: Session in the repository

**Files:** `core/lib/domain/repositories/auth_repository.dart`, `core/lib/data/repositories/auth_repository_impl.dart`, `core/lib/data/datasources/auth_remote_datasource.dart`, `core/lib/data/network/auth_interceptor.dart`, `core/lib/application/injection.dart`, tests beside them

**Produces:** `AuthRepository.fetchProfile() → Future<Either<Failure, Profile>>`, `AuthRepository.sessionExpired → bool`, `watchSession()` that starts with the current session.

- [x] Tests, each failing first:
  - a listener that subscribes after `restore()` gets the stored session
  - storage that throws in `restore()` gives a logged-out app
  - login reads id, username and role from `GET /auth/me`; if that call fails nothing is stored
  - a 401 at login says "Invalid username or password."
  - logout sends the refresh token to `POST /auth/logout`, clears the phone first, and succeeds offline
  - logout clears the read cache
  - three requests that expire together, on two Dio instances, cause one `POST /auth/refresh`, and all three succeed
  - a request that fails with an older token is repeated with the current token, without a refresh
  - a refused refresh ends the session, sets `sessionExpired`, and the original request completes with its error
  - a refresh that fails on the network keeps the session
  - logout during a refresh stays logged out

### Task 4: Riverpod providers in `core`

**Files:** `core/pubspec.yaml`, `core/lib/application/providers/auth_provider.dart`, `core/lib/application/providers/profile_provider.dart`

**Produces:** `authRepositoryProvider`; `authNotifierProvider` (`AuthState`; `login`, `register`, `logout`); `profileNotifierProvider` (`AsyncState<Profile>`; `reload`).

- [x] Tests with `ProviderContainer`: state order for success and failure, and no error when the screen is gone before the answer arrives.

### Task 5: Screens and navigation

**Files:** `app/lib/config/{router,session_gate}.dart`, `app/lib/main.dart`, `app/lib/features/auth/presentation/**`, `app/lib/features/account/profile_screen.dart`, `app/lib/features/staff/staff_screen.dart`, `app/lib/features/shell/{customer_shell,coming_soon_screen}.dart`

- [x] Login: 401 text, countdown with the button off after a 429, session-expired text after a refused refresh.
- [x] Bottom navigation: Shop, Cart, Orders, Account. The first three say what is coming.
- [x] Account: loading, data, error with retry, sign out.
- [x] Staff and admin accounts see one page that says this app is for customers, with sign out.
- [x] Widget tests drive the real router: restart with a stored session opens Shop; logout opens login; staff cannot reach the tabs.

### Task 6: End to end and CI

**Files:** `app/integration_test/account_journey_test.dart`, `app/tool/e2e.sh`, `.github/workflows/ci.yml`; remove `docker/` and the integration tests it served

- [x] One journey on the real app: register, restart, profile, log out, wrong password, log in, staff account.
- [x] CI checks out the backend, starts it on H2 with the `dev,local` profiles, and runs the journey on an emulator, for pull requests too.

### Task 7: Documents

- [x] `README.md`, implementation guide (`Notifier` instead of `StateNotifier`), `tasks.md` (done, moved to another phase, Jaspr set aside).
