# Feature 003: Catalog

Phase 2 of the customer app, as approved in
[Flutter customer app: design and phases](https://claude.ai/artifact/S7PUkrVRKTf4ggAjm5hFfG) on
25 December 2026. PRD stories 8 to 14.

## What the customer can do

| Story | Behaviour |
|---|---|
| 8, 9 | The Shop tab lists products, 20 at a time. The next 20 load when the end of the list comes near. |
| 10 | A search field looks in names and descriptions. It searches shortly after the last key, or at once on Enter. |
| 11 | One chip for each category, and "All". Search and category work together. |
| 12 | A product page shows price, description, category and the units available. |
| 13 | "Out of stock" is shown in the list and on the product page. |
| 14 | Pulling down loads prices and availability again, in the list and on the product page. |

## Rules

- "Available" is `quantityAvailable` of the contract (not reserved), never `quantityInStock`.
- Prices are shown as the server sends them, with their currency. The app does no arithmetic on them.
- A failed refresh keeps what is on screen and says why it failed. Only a page with nothing to show
  becomes an error page with Retry.
- A failed next page keeps the list and offers Retry at its end.
- A product page opens at once with what the list knows, and is then loaded again. If that fails, it
  says that the information may be out of date. A product that is gone (404) says so.
- An answer that arrives after the search, category or customer changed is dropped.
- Data stays in memory until phase 6 and is cleared with the login.
- When a login expires on a product page, the next login returns to that page (left over from
  phase 1). Signing out does not remember the page.

## Not in this phase

Adding to the cart (phase 3), saved data for offline use (phase 6), product pictures (the contract
has none), sorting, links into the app from outside.

## Contract

`GET /products`, `GET /products/{id}`, and the new `GET /products/categories`.
