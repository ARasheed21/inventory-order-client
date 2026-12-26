# Feature 006: Orders

Phase 5 of the customer app, as approved in
[Flutter customer app: design and phases](https://claude.ai/artifact/S7PUkrVRKTf4ggAjm5hFfG) on
25 December 2026. PRD stories 28 to 31.

## What the customer can do

| Story | Behaviour |
|---|---|
| 28 | The Orders tab and the order page show where each order stands. |
| 29 | Both follow live messages, so a paid order becomes shipped and delivered without a refresh. |
| 30 | The Orders tab lists all orders, newest first, with date, products, total and status. |
| 31 | Tapping an order opens its page, which now also has the timeline: each step with its date and time. |

## Rules

### Order list

- It loads 20 orders at a time and the next ones while scrolling.
- It loads again when the tab is tapped, after a pull, when the app comes back to the front, after an
  order was placed, paid or cancelled in the app, after each live message, and after the live
  connection was away. Loading again reads as many orders as are shown, so nothing jumps.
- A change that is reported while the list is loading makes it load once more.
- A failed load keeps the list and marks it as possibly out of date. A next page that fails offers to
  try again.
- Live messages are followed for the unfinished orders among the newest 20. Delivered and cancelled
  orders never change.
- An order whose time to pay is over does not say that it waits for payment, even if the server has
  not cancelled it yet or there is no connection.
- Without orders the tab says so and leads to the shop.

### Timeline

- It shows what happened, oldest first: ordered, paid, shipped, delivered or cancelled. Dates are in
  the phone's time zone.
- It loads again when the status of the order changes. When it cannot be loaded, the rest of the page
  stays and the timeline offers to try again. After a failure it shows no steps that contradict the status.

## Replaced

The "Coming soon" page and the link to the unpaid order in the Orders tab. An empty cart still leads
to an unpaid order.

## Not in this phase

Orders saved on the phone for offline use (phase 6). Filtering and searching orders.

## Contract

- New: `GET /orders/{id}/timeline`, for the owner and admins. 200 with a list of `{status, at}`, oldest
  first; 404 for an order that is missing or someone else's. It names no staff.
- Used: `GET /orders`, `GET /orders/{id}` and the WebSocket contract.
