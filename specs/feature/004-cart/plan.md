# Cart: Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: use superpowers:executing-plans to implement this plan task by task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** a customer can add, change and remove products and see line totals and the cart total, against the real backend.

**Architecture:** domain, repository and Riverpod providers in `core`, screens in `app/lib/features/cart` that only draw state. The cart notifier keeps what the server last confirmed and, separately, the quantities the customer wants; the screen shows both combined, so going back means dropping the wanted quantity. All cart requests run through one queue.

**Tech stack:** no new packages.

**Spec:** [spec.md](spec.md)

## Global constraints

- Behaviour comes from `contracts/`, never from backend source.
- Clients import only `package:core/core.dart`. No raw colours in widgets. All user-visible text is in `strings.dart` or `StringsError`.
- `core` coverage stays at 75% or more. Analyzer and formatter are clean in every package. `web/` keeps compiling.
- State holders expose `AsyncState`; no loose loading flags.

## Review focus

1. Quick taps while a request is on its way: the last quantity wins, on screen and on the server.
2. A reply is lost although the server made the change: no second add, no false failure.
3. A refresh and a change overlap: the refresh must not undo the change on screen.
4. Another customer logs in while a request is on its way: neither sees or changes the other's cart.
5. A product is gone, sold out or has fewer units than the cart holds: the item can always be removed.

## Tasks

### Task 1: Money and the cart in the domain

**Files:** `core/lib/domain/entities/{money,cart}.dart`, `core/lib/domain/repositories/cart_repository.dart`, tests beside them

**Produces:**
- `Money.tryParse(String amount, String currency) → Money?`, `operator +` (same currency), `times(int)`, `amount → String`, `currency`
- `CartItem {id, productId, quantity}`
- `CartLine {item, product?}`: `quantity`, `total → Money?`, `available → int`, `isShort` (more than available), `lower → int?`, `higher → int?` (the next quantities allowed)
- `Cart {lines, outdated}`: `totals → List<Money>`, `isTotalComplete`, `quantityOf(productId)`
- `CartRepository`: `items()`, `add(productId, quantity)`, `setQuantity(itemId, quantity)`, `remove(itemId)`

- [ ] Tests: `0.10` times 3 is `0.30`; different decimals; text that is no amount; two currencies; a gone product; the quantity steps at 1, at the limit, above the limit and sold out.

### Task 2: Repository

**Files:** `core/lib/data/repositories/cart_repository_impl.dart`, `core/lib/application/injection.dart`, test beside it

- [ ] Tests: each request's method, path and body; items without an id are left out; 400 and 404 are `NotFoundFailure`; other failures are mapped; removing answers with nothing.

### Task 3: Providers

**Files:** `core/lib/application/providers/{auth,cart}_provider.dart`

**Produces:**
- `currentUserProvider`: `String?`, the id of the logged-in user
- `cartRepositoryProvider`
- `cartNotifierProvider`: `AsyncState<Cart>`; `refresh()`, `add(Product, int)`, `setQuantity(String itemId, int)`, `remove(String itemId)`, each `→ Future<Failure?>`

- [ ] Tests for each line of the review focus, for loading, data, empty and error, sorting, a product that cannot be loaded, and the limit when adding.

### Task 4: Screens

**Files:** `app/lib/features/cart/{cart_screen,add_to_cart,quantity_stepper}.dart`, `app/lib/features/catalog/product_screen.dart`, `app/lib/features/shell/customer_shell.dart`, `app/lib/config/router.dart`, `app/lib/widgets/outdated_note.dart`

- [ ] Widget tests through the real router: loading, data, empty with a way to the shop, error with retry; change, limit, refusal with message, remove; gone, sold out and short items; adding with success, failure and the limit; the tab loads again when it is opened again; large text on a small phone does not overflow.

### Task 5: Journey and documents

**Files:** `app/integration_test/cart_journey_test.dart`, `README.md`, this plan's boxes

- [ ] Journey with a new customer against the real backend: add two products, change, remove, and find the same cart after a restart.
