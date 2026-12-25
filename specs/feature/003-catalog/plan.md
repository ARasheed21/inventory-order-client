# Catalog: Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: use superpowers:executing-plans to implement this plan task by task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** a customer can scroll, search and filter the products, open one, and see what is out of stock, against the real backend.

**Architecture:** as in phase 1: domain, repository and Riverpod providers in `core`, screens in `app/lib/features/catalog` that only draw state. The filter is its own provider; the list provider watches it and starts again when it changes.

**Tech stack:** no new packages.

**Spec:** [spec.md](spec.md)

## Global constraints

- Behaviour comes from `contracts/`, never from backend source.
- Clients import only `package:core/core.dart`. No raw colours in widgets. All user-visible text is in `strings.dart` or `StringsError`.
- `core` coverage stays at 75% or more. Analyzer and formatter are clean in every package. `web/` keeps compiling.
- State holders expose `AsyncState`; no loose loading flags.

## Review focus

1. An answer for an old search arrives after the answer for the new one: it must not replace it.
2. A tall screen where 20 products do not fill the page: the next page must still load.
3. Pull to refresh while the next page is loading: no mixed list, and paging still works after a failed refresh.
4. Products added or removed between two pages: no product twice in the list.
5. A session that expires on a product page: back to that page after the login, but never after signing out.

## Tasks

### Task 1: Contract and generated client

**Files:** `contracts` (pointer), `core/lib/data/network/generated/**`, `.github/workflows/ci.yml` (backend commit)

- [x] Backend: `GET /products/categories`, and a fixed order for products with the same name.
- [x] Move the submodule, run `core/tool/generate_api.dart`. **Produces:** `InventoryApi.listCategories()`.

### Task 2: Domain and repository

**Files:** `core/lib/domain/entities/product.dart`, `core/lib/domain/repositories/product_repository.dart`, `core/lib/data/repositories/product_repository_impl.dart`, `core/lib/domain/failures.dart`, `core/lib/data/network/failure_mapper.dart`, tests beside them

**Produces:**
- `Product {id, name, description, price, currency, category?, available}`, `isOutOfStock`
- `ProductFilter {search, category?}`; `ProductPage {products, hasMore}`
- `ProductRepository`: `list(ProductFilter, {int page})`, `fetch(String id)`, `known(String id) → Product?`, `categories()`
- `NotFoundFailure`

- [x] Tests: query parameters sent, and none for an empty filter; `available` from `quantityAvailable`; `hasMore` at the exact last page and for an empty page; 404 is `NotFoundFailure` and forgets the product; a listed product is known; a failure is mapped.

### Task 3: Providers

**Files:** `core/lib/application/providers/{catalog,product}_provider.dart`

**Produces:**
- `catalogFilterProvider` (`search(String)`, `category(String?)`)
- `catalogNotifierProvider`: `AsyncState<Catalog>`; `refresh() → Future<Failure?>`, `loadMore()`. `Catalog {products, more}`, `more` is `AsyncState<bool>`
- `categoriesNotifierProvider`: `AsyncState<List<String>>`; `reload()`
- `productNotifierProvider(id)`: `AsyncState<ProductDetails>`; `refresh()`. `ProductDetails {product, outdated}`

- [x] Tests for each line of the review focus 1, 3 and 4, for a page that fails and is tried again, and for each provider's loading, data and error.

### Task 4: Screens

**Files:** `app/lib/features/catalog/{catalog_screen,product_screen}.dart`, `app/lib/widgets/{load_error,loading}.dart`, `app/lib/config/{router,session_gate}.dart`

- [x] Widget tests through the real router: loading, data, empty (no products, nothing found), error with retry; paging by scrolling and on a tall screen; search after a pause; chips; refresh failure keeps the list; product page with stock, out of stock, outdated, gone; bottom bar stays; return after an expired login, not after signing out.

### Task 5: Sample products and the journey

**Files:** `core/tool/add_sample_products.dart`, `app/integration_test/catalog_journey_test.dart`, `app/integration_test/support/journey.dart`, `app/tool/e2e.sh`

- [x] The script signs in as the demo admin and adds 45 products in 5 categories, some out of stock. A second run adds nothing.
- [x] Journey: scroll past the first page, search, filter, open a product, see one that is out of stock.

### Task 6: Documents

- [x] `README.md`, phase 1 `tasks.md` line about `?redirect`, this plan's boxes.
