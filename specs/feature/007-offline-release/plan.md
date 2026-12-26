# Offline and Release: Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: use superpowers:executing-plans to implement this plan task by task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** products and orders are there without a connection, and the app can be built for release.

**Architecture:** `core` gets a port for data on the phone (`SavedDataStore`) with a Drift implementation. `SavedData` wraps it for the repositories: it knows the current login and turns every error into "nothing saved". The notifiers of the two lists show saved data until the server answers. The database file is opened by `app`, so `core` and the web package stay free of native code. Pinning is one `HttpOverrides`, which covers Dio and the WebSocket.

**Tech stack:** `drift`, `drift_dev` (core); `drift_flutter` (app).

**Spec:** [spec.md](spec.md)

## Global constraints

- Clients import only `package:core/core.dart`. No raw colours. Texts are in `strings.dart`.
- `core` coverage stays at 75% or more. Analyzer and formatter are clean everywhere. `web/` keeps compiling.
- State holders expose `AsyncState`. Every test is written and seen failing first.
- No key, password or private key in git, in logs or in chat. No `v*` tag is pushed.

## Review focus

1. Another customer logs in, also while an answer or a save is on its way: nothing of the last one is shown or stays on the phone.
2. The server answers before the phone has read its data: the fresh data stays.
3. The database is broken or full: the app works as if nothing was saved.
4. A pending order was saved days ago: no countdown and no "not paid" is made up from it.
5. A server with a valid certificate but another key: it does not receive a single byte of a request.

## Tasks

### Task 1: Store on the phone

**Files:** `core/lib/data/cache/saved_data.dart`, `core/lib/infrastructure/database/{saved_database,order_json}.dart`

**Produces:** `SavedDataStore {products(owner), saveProducts(owner, list), forgetProduct(owner, id)}`, the same three for orders, and `clear()`; `NoSavedData`; `SavedDatabase(QueryExecutor)`; `SavedData(store, owner:, reporter:)` with the same calls without `owner`

- [ ] Database tests on in-memory SQLite: every field comes back, also empty ones; saving again replaces; products by name, orders newest first; owners are separate; forget and clear.
- [ ] `SavedData` tests: lines 1 and 3 of the review focus; calls run in the order they were made.

### Task 2: Repositories and login

**Files:** `core/lib/domain/repositories/{product,order}_repository.dart`, `core/lib/data/repositories/{product,order,auth}_repository_impl.dart`, `core/lib/application/injection.dart`

**Produces:** `ProductFilter.matches(Product)`; `ProductRepository.saved(ProductFilter)`, `.savedCategories()`; `OrderRepository.saved()`; `configureCore(savedData: SavedDataStore)`, by default `NoSavedData`

- [ ] What was loaded is there after a restart, also for `known`; a 404 removes it; logout, expiry and a new login delete it.

### Task 3: Lists

**Files:** `core/lib/application/providers/{catalog,order_list}_provider.dart`, `app/lib/features/catalog/screens/catalog_screen.dart`

**Produces:** `Catalog.outdated`

- [ ] Tests for lines 2 and 4 of the review focus, for no answer with and without saved data, and for the live connection that comes back. Widget tests for the note.

### Task 4: Certificate pins

**Files:** `app/lib/config/certificate_pinning.dart`, `core/lib/infrastructure/config/env_config.dart`, `app/lib/main.dart`

**Produces:** `PinnedHttpOverrides(pins:, hosts:, onRefused:, trusted:)`, `spkiFingerprint(Uint8List der)`

- [ ] Tests against a real TLS server: right key, renewed certificate, wrong key (line 5), untrusted certificate with the right key, WebSocket, other host.

### Task 5: Release build

**Files:** `app/android/app/build.gradle.kts`, `app/android/app/src/main/AndroidManifest.xml`, `app/android/app/src/main/res/xml/data_extraction_rules.xml`, `app/tool/{build_release,smoke_release}.sh`, `.github/workflows/{ci,release}.yml`

- [ ] CI, started by hand, builds a release with a key made for that run, checks signature, permission, version and obfuscation, and starts it on the emulator.
- [ ] The app's own key is made on Ahmed's computer, outside the repository.

### Task 6: Whole journey and documents

**Files:** `app/integration_test/whole_journey_test.dart`, `README.md`, `docs/implementation-guide.md`, `.env.example`

- [ ] Register, browse, add to cart, order and pay, only through the screens. Then restart without a server and find the product and the paid order.
