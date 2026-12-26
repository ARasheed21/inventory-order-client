# Orders: Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: use superpowers:executing-plans to implement this plan task by task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** a customer finds every order again, follows it live and sees what happened to it.

**Architecture:** the backend reads an order's status changes from its audit history and gives them to the owner. In `core`, one notifier holds the order list, another the timeline of one order; both only ask the server again when something may have changed. Screens in `app/lib/features/orders` only draw them.

**Tech stack:** no new packages. Dates are formatted by Flutter's `MaterialLocalizations`.

**Spec:** [spec.md](spec.md)

## Global constraints

- Behaviour comes from `contracts/`. Clients import only `package:core/core.dart`.
- `features/orders/` has only `screens/` and `widgets/`. No raw colours. Texts are in `strings.dart`.
- `core` coverage stays at 75% or more. Analyzer and formatter are clean everywhere. `web/` keeps compiling.
- State holders expose `AsyncState`. Every test is written and seen failing first.

## Review focus

1. A live message arrives while the list is loading: the change is not lost.
2. New orders shift the pages between two loads: no order is shown twice or skipped.
3. The list is refreshed after several pages were loaded: it does not shrink.
4. Another customer logs in while a load is on its way: nothing of the last customer is shown.
5. The timeline fails or is slower than the order: no contradiction, and it recovers.

## Tasks

### Task 1: Timeline in the backend (Inventory-Management-System)

**Files:** `application/dto/OrderTimelineEntry.java`, `application/ports/OrderHistory.java`, `application/queries/GetOrderTimelineQuery.java`, `application/handlers/GetOrderTimelineQueryHandler.java`, `infrastructure/audit/EnversOrderHistory.java`, `web/dto/OrderTimelineEntryResponse.java`, `web/controllers/OrderController.java`, contract, docs

**Produces:** `OrderHistory.statusesOf(String orderId) → List<OrderTimelineEntry(OrderStatus status, Instant at)>`, one per saved change; `GET /orders/{id}/timeline`

- [x] Handler tests: starts with PENDING at the creation time; repeated statuses count once, with their first time; an order without history shows its current status at its last update; a history newer than the loaded order is kept as it is.
- [x] HTTP tests: owner and admin see PENDING, PAID, SHIPPED, DELIVERED in order; an expired order ends with CANCELLED; a stranger, the warehouse and a missing order get 404; no login gets 401.
- [x] Contract exported, committed and bumped.

### Task 2: Domain and repository

**Files:** `core/lib/domain/entities/order.dart`, `core/lib/domain/repositories/order_repository.dart`, `core/lib/data/repositories/order_repository_impl.dart`, generated client, `web/lib/pages/home_page.dart`

**Produces:** `Order.placedAt → DateTime?`, `Order.isFinished`; `OrderStep {status, at}`; `OrderPage {orders, hasMore}`; `OrderRepository.pageSize = 20`, `list({int page = 0})`, `timeline(String id)`. Removes `listOrders`, `OrderSummary` and `listKey`.

### Task 3: List notifier

**Files:** `core/lib/application/providers/{order_list_provider,order_sources}.dart`

**Produces:** `orderListNotifierProvider`: `AsyncState<OrderList>`; `OrderList {orders, more, outdated}`; `refresh()`, `loadMore()`; `refreshOrders(Ref)` for the order page and the cart

- [x] Tests for lines 1 to 4 of the review focus, for what is followed live, and for each failure.

### Task 4: Timeline notifier

**Files:** `core/lib/application/providers/order_timeline_provider.dart`

**Produces:** `orderTimelineNotifierProvider(id)`: `AsyncState<List<OrderStep>>`; `refresh()`

- [x] Tests for line 5 of the review focus.

### Task 5: Screens

**Files:** `app/lib/features/orders/screens/{order_list_screen,order_screen}.dart`, `app/lib/features/orders/widgets/{order_timeline,moment}.dart`, `app/lib/widgets/{page_end,on_resume}.dart`, `catalog_screen.dart`, `customer_shell.dart`, `router.dart`; removes `coming_soon_screen.dart`

- [x] Widget tests through the real router: rows, empty, error with retry, next page and its failure, live change, return from the order page, tab and resume; timeline with failure and retry; large text on a small phone.

### Task 6: Journey and documents

- [x] `app/integration_test/orders_journey_test.dart` against the real backend: order, find it in the list, pay, let the warehouse ship and deliver it, see list and timeline follow. CI's backend commit moves with the contract.
