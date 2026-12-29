# Feature 005: Checkout and payment

Phase 4 of the customer app, as approved in
[Flutter customer app: design and phases](https://claude.ai/artifact/S7PUkrVRKTf4ggAjm5hFfG) on
25 December 2026. PRD stories 21 to 27.

## What the customer can do

| Story | Behaviour |
|---|---|
| 21 | "Check out" in the cart opens the address form. "Place order" orders everything in the cart and empties it. |
| 22 | The order page opens at once, with the order number, the items, the address and the total. |
| 23 | A countdown shows the time left to pay. |
| 24 | "Pay" turns the reservation into a purchase. |
| 25 | "Cancel order" asks once more, then cancels an unpaid order. |
| 26 | When the time is over, the page turns off payment and says why. |
| 27 | When a payment fails, the page says so, what happened and what to do next. |

## Rules

### Checkout

- The address has the name and phone number of the recipient (since feature 012), a street, a city and a country, and may have a state and a postal code. Each has at
  most 255 characters. The country is a two-letter code; small letters become capitals.
- Nothing can be ordered while the cart has a product that is gone, sold out or short, or products
  in different currencies. The cart says which it is.
- Checkout waits for quantity changes that are on their way. If one of them was refused, nothing is
  ordered, because the cart is not the one the customer saw.
- Ordering waits for the server's answer. After a failure the app reads the cart again. A cart that
  is empty now means that the order arrived and only the reply was lost: the app opens the newest
  unpaid order, if it has the same products and quantities. So trying again never orders twice.

### Order page

- The countdown starts from `reservationSecondsRemaining`, never from the phone's clock. At zero the
  page asks the server again.
- The order is loaded again when the page opens, after each live message about it, after the live
  connection was away, when the app comes back to the front, and by pulling down.
- Paying and cancelling are never shown as done early, and never run at the same time.
- After a failed payment or cancellation the page loads the order again and believes that answer. A
  payment that did arrive is a success. If the order cannot be loaded either, the page says that the
  result is not known, and trying again is safe.
- A cancelled order says "The time to pay is over" only when the app knows that. Otherwise it says
  that the order was cancelled.
- A failed load keeps the order on screen and marks it as possibly out of date.
- The order number is the server's id and can be copied.

### Live messages

- The connection is open while an order page is open. It listens to `/user/queue/orders` and
  `/topic/orders/{id}`.
- It comes back by itself. When the server refuses the login, the app renews it first.
- A message is only a hint. What the page shows always comes from `GET /orders/{id}`.

### From earlier phases

- After an expired login only the same customer returns to the open page. Anyone else starts in the
  shop.
- If the login changes while a product is being added, the app says nothing about it.

## Not in this phase

The list of orders, its live updates and the timeline (phase 5). Until then the
Orders tab and an empty cart lead to the newest order that can still be paid. Saved addresses, and real payments (feature 012).

## Contract

- New: `POST /cart/checkout` with `{shippingAddress}`. 201 with the order; the cart is empty after it.
  409 when the cart is empty or a product is short, 400 for a wrong address, products in different
  currencies, or a product that is gone.
- Fixed: `PUT` and `DELETE /cart/{itemId}` answer 404 for an item that is gone, as the contract said.
- Used: `GET /orders/{id}`, `GET /orders?status=PENDING`, `POST /orders/{id}/payment`,
  `POST /orders/{id}/cancel`, and the WebSocket contract.
