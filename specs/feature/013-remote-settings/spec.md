# Feature 013: Remote settings

The app part of [Remote settings and feature switches: design](https://claude.ai/artifact/5xRexMPbGuKh8LJVaSzm8v),
approved on 30 December 2026. That document is binding; this one lists what it means for the app.

## `payments_enabled`, built in: `true`

- With `false`, **Place order** and **Pay** are off and say "Payment is paused right now. Please try again later." The
  keyboard cannot send the form either, and what the customer entered stays.
- Ordering is off too, because an order that cannot be paid would only hold back stock for 15 minutes.
- Browsing, the cart and cancelling an order work. The time to pay of an order goes on.
- A payment that has started goes on.
- It is a convenience. The server still accepts a payment from a phone that has not heard of it.

## `minimum_build`, built in: `0`

- An app with a lower version code shows "Please update the app" on top of everything. The pages below stay as they are.
- It waits until a payment that is on its way has ended, also when the customer left the page.
- `build_release.sh` gives the app its version code. A build without one is never too old.
- There is no button to a store, because the app is in none yet.

## `shop_notice`, built in: empty

- A text of up to 200 characters above the products, also when they cannot be loaded, and at the checkout. It scrolls
  with the page.

## When values count

- At the start, the values that the phone loaded last count, also without a connection. The app does not wait for newer
  ones. A change that is published while the app is open counts at once.
- A value that does not fit is not used, and the log names the setting. The built-in value counts instead.
- Development builds and tests have the built-in values and do not ask Firebase.

## Not included

Addresses of servers, certificate pins, keys, prices and permissions, which must never be remote settings. A/B tests,
settings for single customers, a page in the staff dashboard, iOS and the paused web app.
