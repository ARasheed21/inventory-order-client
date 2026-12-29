# Feature 012: Paying with Paymob

The app part (phase 2) of [Paymob payments: design](https://claude.ai/artifact/66UTBE8TzBFoNKtpxRr6MB), approved on
29 December 2026. That document is binding; this one lists what it means for the app.

## Address

- The form also asks for the full name (at most 100 characters) and the phone number of the recipient. Both are required,
  because Paymob and the courier need them.
- A phone number has 8 to 15 digits and may start with +. Spaces, hyphens, dots and brackets are removed, and Arabic digits
  are understood.
- The order page shows both. Older orders have neither.

## Paying

1. **Pay** asks the server for a payment session. The amount comes from the order on the server.
2. Paymob's full checkout screen opens, for cards, and for mobile wallets when the server has a wallet id. Saving a card is switched off.
3. When it closes, the page shows "Confirming your payment" and loads the order every 2 seconds, and after each live
   message, until the server has decided.

| What happens | What the page shows |
| --- | --- |
| The server says it is paid | The paid order |
| No decision after 30 seconds | "Still being confirmed". The page updates by itself. Pay and Cancel are off, so nobody pays twice |
| The payment is not finished yet, such as a wallet request nobody has answered | The same, but Pay stays on |
| The order is cancelled before the confirmation | "If you were charged, we refund it" |
| The customer closes the screen | "Checking your payment" with Pay off for up to 5 seconds, because the screen can also be closed after paying. Then the order as before, with the countdown running. It is no error |
| The customer pays again although the first payment went through | The server asks Paymob first, takes no money again, and the page shows the paid order |
| The payment is refused, or the screen does not open | "Did not go through", if the order is not paid after all |
| The payment does not start | Nothing was paid, and the customer can try again |
| The server takes no money for this order, such as in another currency | It cannot be paid in the app, and can be cancelled |

- The answer of the checkout screen only decides what the page shows next. It never makes an order paid.
- The page keeps waiting for a confirmation when the customer leaves it, until the app is closed or the login ends.
- The keys of a session are never logged or saved. Paymob's error texts are neither shown nor logged.
- A development server without keys answers `SIMULATED`. Pay then works as before, without a screen.

## Not included

Refunds (phase 3), live keys (phase 4), saved cards, iOS, and the paused web app.
