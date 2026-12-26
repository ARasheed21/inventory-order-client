# Product Images: Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: use superpowers:executing-plans to implement this plan task by task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** photos in the shop, on the product page and in the cart, also offline.

**Architecture:** `core` turns the contract's addresses into complete ones and saves them with the product. In `app`, one widget (`ProductPhoto`) draws every photo from one file cache, which tests replace through a provider.

**Tech stack:** `cached_network_image` 3.4.1, `flutter_cache_manager` below 3.6.0 (app). Nothing new in `core`.

**Spec:** [spec.md](spec.md)

## Global constraints

- Clients import only `package:core/core.dart`. No raw colours. Texts are in `strings.dart`.
- `core` stays free of Flutter, and its coverage at 75% or more. Analyzer and formatter are clean everywhere. `web/` keeps compiling.
- Every test is written and seen failing first.
- Cache: 500 files, 30 days. List instead of grid above 1.5 times the text size.

## Review focus

1. The shop was opened without a connection and is pulled down later: the photos that failed are loaded again.
2. A product loses a photo while the gallery shows its last one: the count stays correct.
3. The login expires while a photo is open full screen: the login page is not hidden behind it.
4. The server sends an address that is neither complete nor starts with a slash, or saved photos cannot be read: the product still appears, without that photo.
5. Double text size on a phone of 320 by 560: nothing is cut off in the grid, gallery and cart.

## Tasks

### Task 1: Contract, entity and saved data

**Files:** `contracts/`, `core/lib/data/network/generated/`, `core/lib/domain/entities/product.dart`, `core/lib/data/repositories/product_repository_impl.dart`, `core/lib/infrastructure/database/saved_database.dart`

**Produces:** `ProductImage({required String small, required String large})`, `Product.images` (empty by default)

- [ ] Repository tests: addresses with a slash continue the API address, `https://` ones stay, others are left out (line 4).
- [ ] Database tests: photos come back in order; a version 1 file keeps its products and gets photos later; unreadable photos are none.

### Task 2: One widget for every photo

**Files:** `app/lib/widgets/product_photo.dart`, `app/lib/config/photo_cache.dart`, `app/test/support/fake_photo_cache.dart`

**Produces:** `photoCacheProvider` (`Provider<BaseCacheManager>`), `ProductPhoto(ProductImage? image, {required double side, bool large, bool zoomable})`

- [ ] Tests: small and large file; the small one until the large one is there, or when it fails; the neutral picture; decoded at `side` times the pixel ratio; tried again after a rebuild (line 1); not read out.
- [ ] A test against the TLS server of the pinning tests: a file only comes from a server with the right key.

### Task 3: Shop

**Files:** `app/lib/features/catalog/widgets/product_tile.dart`, `app/lib/features/catalog/screens/catalog_screen.dart`

- [ ] Tests: two columns at 360, more at 800; a list with large text; paging, search and taps as before; light and dark; small phone (line 5).

### Task 4: Product page and full screen

**Files:** `app/lib/features/catalog/widgets/product_gallery.dart`, `app/lib/features/catalog/screens/{product_screen,photo_screen}.dart`, `core/lib/constants/strings.dart`

- [ ] Tests: swiping and the count; no count for one photo; screen reader texts; lines 2, 3 and 5; full screen opens on the same photo, zooms and closes; the photo grows, but not with reduced motion.

### Task 5: Cart

**Files:** `app/lib/features/cart/screens/cart_screen.dart`

- [ ] Tests: a photo per line, the neutral one for a product that is gone, the small phone.

### Task 6: Sample photos, journey and documents

**Files:** `core/tool/add_sample_products.dart`, `core/tool/sample_photos/`, `app/integration_test/catalog_journey_test.dart`, `.github/workflows/ci.yml` (backend commit), `docs/implementation-guide.md`, `README.md`

- [ ] Every sample product but one gets a photo, a few get three, also products that exist without. Each file is listed with its source page and licence, checked there.
- [ ] Journey: the shop shows a photo, the product page opens, swiping works. Run on this computer against the backend.
