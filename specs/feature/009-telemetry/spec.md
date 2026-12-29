# Feature 009: Crash reports and analytics

The app part of [Analytics and crash reporting: reusable design](https://claude.ai/artifact/VrrjKxqPiz1fHkqKbwkhwq),
approved on 26 December 2026. That document is binding; this one lists what it means for the app.

The rules that every project shares, such as what counts as private data, are in the kit:
[flutter-app-telemetry](https://github.com/ARasheed21/flutter-app-telemetry).

## Crash reports

- A release sends crashes, uncaught errors and unexpected errors that the app handled to Firebase Crashlytics, with the
  steps before them. Development builds send nothing.
- Expected failures, such as no connection or a wrong password, are not reported.
- A report never holds a name, email, address or login. An error is described by its type, unless
  `describeError` in `app/lib/config/observability.dart` allows more for it.
- Without Firebase, or when it does not start, the app works as usual.
- Reports of an obfuscated release can be read, because its symbols are uploaded before the testers get it.

## Analytics

A release counts these events in Google Analytics. Names are Google's own where one exists.

| Event | Sent when | Values |
| --- | --- | --- |
| `screen_view` | Another page or tab opens | The route pattern, such as `/products/:id` |
| `sign_up`, `login` | The server accepted it | |
| `view_item` | The product page first shows its product | Product id |
| `add_to_cart` | The server confirmed it | Product id, quantity, price, currency |
| `begin_checkout` | Checkout opens with something in the cart | Units |
| `order_placed` | The order exists | Units |
| `purchase` | The server says the order is paid | Total, currency |
| `payment_failed` | A payment was refused or could not start, or its result is unknown. Closing the checkout screen does not count | Refused or unknown |
| `order_cancelled` | The server confirmed it | |

No customer id, order id, search words or advertising id are sent.

## Not included

Switches for customers, remote settings, iOS, and the paused web app, which writes to the console only.
