# Feature 011: Push messages about orders

The app part of [Push notifications that open the right order: design](https://claude.ai/artifact/HqbUjgcCJeo5DMhaUsGyV2),
approved on 26 December 2026. That document is binding; this one lists what it means for the app. The messages are in
`contracts/push/notifications.md`.

## Permission

- The app never asks at its start. An order that waits for payment, is paid or is shipped offers "Get a message when this
  order moves on" with **Turn on**, which shows Android's question.
- After a no, the offer stays away until the next start. When Android does not ask again, the line points to the settings.
- Before Android 13 messages are allowed from the start, so nothing is offered.

## Registering

- While a customer is logged in and allows messages, the server knows the address of the phone. The app sends it after a
  login, at each start and when it changes, and again when it comes to the front after a failure.
- A logout ends it on the server and at Google. Without a connection, the phone finishes that at its next start.
- Staff get no messages. Google hears nothing of a phone that never registered.

## Opening the order

| The app is | What happens |
| --- | --- |
| Closed or in the background | The order opens. Back leads to the list of orders |
| Open on another page | A short message with **View** |
| Open on this order | The page loads the order again |
| Logged out | The login page, and then the shop |
| Logged in as someone else | "No longer available", because the server refuses the orders of others |

- A dialog or a photo on top of the page is closed first.
- A message without an order is ignored. An unknown type opens its order.

## Not included

A switch in the app (Android has one for "Order updates"), offers and news, iOS, and the paused web app.
