# Paying With Paymob: Implementation Plan

**Goal:** a customer pays on Paymob's screen, and the order is paid when the server confirms it.

**Architecture:** `core` has the session (`PaymentSession`), the port `PaymentSheet` and the whole flow in `OrderNotifier`.
`app/lib/config/payments.dart` implements the port with Paymob's SDK, and nothing else knows Paymob.

**Tech stack:** `flutter_paymob_sdk` from Paymob's GitHub at commit `b24c58b`.

**Spec:** [spec.md](spec.md)

## Review focus

1. No answer of the checkout screen may show an order as paid.
2. Logout while the screen is open or while the page waits: the next customer sees nothing of it.
3. A live message during a load is not lost.
4. The countdown ends while a payment is being confirmed: the page must not say that nothing was paid.
5. The Android library comes only from Paymob's plugin, and JitPack is asked for one package only.

## Tasks

- [x] 1. Build the app with the SDK, debug and release
- [x] 2. Contract `ff090ca`, generated client. Fields the contract requires are no longer optional
- [x] 3. Name and phone in the address, the form, the order page and the saved orders
- [x] 4. `PaymentSession`, `PaymentSheet` and the flow in `OrderNotifier`
- [x] 5. `PaymobSheet`, Android setup
- [x] 6. A test card pays an order on the emulator, with test keys in the backend. The wallet is left out for now
