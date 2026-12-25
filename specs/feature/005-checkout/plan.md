# Checkout and payment: Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: use superpowers:executing-plans to implement this plan task by task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** a customer can order the cart, watch the time left, and pay or cancel, against the real backend.

**Architecture:** the backend gets one call that turns the cart into an order. In `core`, checkout runs through the cart's request queue; an order notifier per order combines REST answers, the countdown and live hints into one state. Screens in `app/lib/features/{checkout,orders}` only draw it.

**Tech stack:** no new packages.

**Spec:** [spec.md](spec.md)

## Global constraints

- Behaviour comes from `contracts/`. Clients import only `package:core/core.dart`.
- No raw colours in widgets. All user-visible text is in `strings.dart` or `StringsError`.
- `core` coverage stays at 75% or more. Analyzer and formatter are clean everywhere. `web/` keeps compiling.
- State holders expose `AsyncState`. Every test is written and seen failing first.

## Review focus

1. The reply to an order or a payment is lost: no second order, no false failure.
2. The order expires, is paid or is cancelled elsewhere while the page is open, or while a request is on its way.
3. The phone sleeps: the countdown is right again afterwards.
4. The access token expires while the live connection is away: it comes back.
5. Another customer logs in: nothing of the last customer's order, connection or page is left.

## Tasks

### Task 1: Checkout in the backend (Inventory-Management-System)

**Files:** `application/commands/CheckOutCartCommand.java`, `application/handlers/{CheckOutCartCommandHandler,PlaceOrderCommandHandler,CartHandler}.java`, `domain/repositories/CartRepository.java`, `domain/entities/Order.java`, JPA cart repository, `web/controllers/CartController.java`, `web/dto/CheckoutRequest.java`, contract, docs

**Produces:** `CartRepository.findByCustomerIdForUpdate(String)`; `POST /cart/checkout` → 201 `OrderResponse`

- [x] Tests: orders the cart and empties it; an empty cart is 409; a short product is 409 and keeps the cart; a missing address is 400; another customer's cart stays; two checkouts at once make one order; two currencies are refused; a gone item is 404 on change and removal.
- [x] Contract exported, committed and bumped.

### Task 2: Orders in the domain and repository

**Files:** `core/lib/domain/entities/{order,shipping_address,money,cart}.dart`, `core/lib/domain/repositories/order_repository.dart`, `core/lib/data/repositories/order_repository_impl.dart`, generated client

**Produces:**
- `Address {street, city, state?, postalCode?, country}` with `static Either<ValidationFailure, Address> validate({...})`
- `OrderStatus {pending, paid, shipped, delivered, cancelled, unknown}`, `OrderLine`, `Order {id, status, lines, total → Money?, address?, secondsToPay}`
- `Money.fromNumber(num, String)`; `Cart.obstacle → CheckoutObstacle?`
- `OrderRepository`: `checkOut(Address)`, `fetch(id)`, `newestUnpaid()`, `pay(id)`, `cancel(id)`, `known(id)`

### Task 3: Checkout in the cart notifier

**Produces:** `CartNotifier.checkOut(Address) → Future<Either<Failure, Order>>`

### Task 4: Live connection

**Files:** `core/lib/data/realtime/{hint,realtime_channel}.dart`

**Produces:** `RealtimeChannel.watchOrder(id) → Stream<OrderSignal>`: connects with the first listener, closes with the last; signals are `OrderPush(event, reason)` and `OrderFeedConnected`. Today's `start`/`stop`/`hints` for the web client stay.

### Task 5: Order notifier

**Files:** `core/lib/application/providers/order_provider.dart`

**Produces:** `orderNotifierProvider(id)`: `AsyncState<OrderView>`; `refresh()`, `pay()`, `cancel()`. `OrderView {order, secondsLeft?, action?, problem?, timeIsOver, outdated}`, `canPay`, `canCancel`

- [x] Tests for each line of the review focus.

### Task 6: Screens

**Files:** `app/lib/features/checkout/checkout_screen.dart`, `app/lib/features/orders/order_screen.dart`, `cart_screen.dart`, `cart_feedback.dart`, `router.dart`, `session_gate.dart`

- [x] Widget tests through the real router: form errors, success, refusal; countdown, pay, cancel with question, expiry, failure, unknown result; loading, error with retry; the return after an expired login; large text on a small phone.

### Task 7: Journey and documents

- [x] `app/integration_test/checkout_journey_test.dart` against the real backend: order, pay with the live message, order again and cancel. CI's backend commit moves with the contract.
