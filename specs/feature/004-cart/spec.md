# Feature 004: Cart

Phase 3 of the customer app, as approved in
[Flutter customer app: design and phases](https://claude.ai/artifact/S7PUkrVRKTf4ggAjm5hFfG) on
25 December 2026. PRD stories 15 to 20.

## What the customer can do

| Story | Behaviour |
|---|---|
| 15 | The product page has a quantity and "Add to cart". It also says how many are in the cart already. |
| 16 | The Cart tab lists every item with its price, quantity and line total. |
| 17 | Minus and plus change a quantity. |
| 18 | A button on each item removes it. |
| 19 | The cart total stands below the list. |
| 20 | Changes show at once and go back, with a message, when the server refuses them. Adding shows a spinner on the button, then a message with "View cart". |

## Rules

- The server's cart holds only product ids and quantities. The app loads each product for its name,
  price and availability.
- Nobody can choose more than the units available, counting those already in the cart. If fewer are
  left than the cart holds, the item says so, and minus goes straight to what is available.
- Totals are added up exactly, from the decimal text the server sends, never as floating point.
  Different currencies are never added together: each one gets its own total.
- A product that is gone stays in the cart as "No longer available" until the customer removes it.
  It is left out of the total, and a note below the list says so.
- The cart is sorted by product name, because the server promises no order.
- Requests about the cart go out one at a time, in the order of the taps. Quick taps on plus or
  minus become one request with the last quantity.
- After a refused or lost request the app reads the cart again. If the change did arrive, that is a
  success and no message appears. This also prevents adding twice when only the reply was lost. If
  the cart cannot be read either, that happens before the next add.
- A product that cannot be loaded, and was not seen since the login, makes the whole cart an error
  page with Retry.
- Adding waits for the server's answer, unlike the other changes, because an item has no id before.
- The cart belongs to one login. Nothing of it is left for the next customer.
- Opening the Cart tab again and pulling down load the cart and its products again. A failure keeps
  what is on screen and marks it as possibly out of date.

## Not in this phase

Checkout (phase 4), saved data for offline use (phase 6), a count on the Cart tab, undo after
removing.

## Contract

`GET /cart`, `POST /cart`, `PUT /cart/{itemId}`, `DELETE /cart/{itemId}`, `GET /products/{id}`. No
contract change. `POST` adds to the quantity of a product that is in the cart already. In the cart,
a 400 means that the product or the item is gone, because the app never sends a quantity below 1.
