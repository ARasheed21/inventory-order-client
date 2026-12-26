# Push Messages About Orders: Implementation Plan

**Goal:** a customer hears about an order while the app is closed, and a tap opens it.

**Architecture:** `core` has the call to the server (`DeviceRepository`) and reads the data of a message (`OrderMessage`).
`app/lib/features/notifications` connects them to the kit: `PushRegistration` follows the login and the permission,
`PushMessenger` shows and opens messages.

**Tech stack:** `app_push_firebase` 0.2.0. The telemetry packages stay at 0.1.0.

**Spec:** [spec.md](spec.md)

## Review focus

1. Logout and login of someone else right after it, with a slow connection: no message for the first one.
2. The tap that starts the app arrives before the router is there.
3. The login is over when the message is tapped: the same customer continues at the order.
4. A phone that said no is not asked again, also after coming back to the app.
5. Without `google-services.json` the app works and offers nothing.

## Tasks

- [x] 1. `core`: generated client, `DeviceRepository`, `OrderMessage`
- [x] 2. The page after a new login: a customer who had just registered was sent to the shop
- [x] 3. `PushRegistration` and the offer on the order page
- [x] 4. `PushMessenger`
- [x] 5. Android: channel, icon, manifest
- [x] 6. `push_check.py` with the real Google service: passed in CI on 26 December 2026
