# Inventory Order Client

Frontend monorepo for the **Inventory & Order Management System**: a shared Dart core, a
Flutter mobile customer app, and a Jaspr web admin/warehouse dashboard.

## Structure

| Package | Purpose |
|---|---|
| `core/` | Shared business logic: domain entities/repositories, data layer, design tokens, strings |
| `app/`  | Flutter mobile customer client (Android 8.0+ per FR-016) |
| `web/`  | Jaspr web dashboard (latest two versions of Chrome/Firefox/Edge/Safari) |

Governed by [.specify/memory/constitution.md](.specify/memory/constitution.md) — read it before
contributing.

## Quick start

```powershell
# 1. Install prerequisites: Flutter SDK (stable), Java 21, Maven
# Clone with the OpenAPI contracts submodule:
# git clone --recurse-submodules <repo-url>
dart pub global activate melos 6.3.0

# 2. Bootstrap the workspace
dart pub get
melos bootstrap

# 3. Create the Flutter compile-time environment file (never commit it)
Copy-Item .env.example app\config.env

# 4. Start the backend in a second terminal, on an in-memory database with demo accounts
#    (customer/customer, warehouse/warehouse, admin/admin). It is ready when
#    http://localhost:8080/api/health answers.
# In a clone of https://github.com/ARasheed21/Inventory-Management-System (Java 21, Maven):
mvn spring-boot:run "-Dspring-boot.run.profiles=dev,local"

# Optional: add sample products with photos (from /core). The in-memory database loses them on a restart.
cd core
dart run tool/add_sample_products.dart
cd ..

# 5a. Run the mobile client on an Android emulator (from /app)
#     The emulator reaches this computer through 10.0.2.2.
cd app
flutter run -d emulator-5554 --dart-define-from-file=config.env `
	--dart-define=API_BASE_URL=http://10.0.2.2:8080/api `
	--dart-define=WS_URL=ws://10.0.2.2:8080/api/ws/websocket

# 5b. Run the web client (from /web)
cd ..\web
Copy-Item env.example.json env.json
jaspr serve

# 5c. Run the end-to-end journeys on the emulator (Git Bash, from the repository root)
bash app/tool/e2e.sh
```

## Common tasks

```powershell
melos analyze       # analyzer across all packages (must be clean)
melos format        # formatting check
melos run test      # core/web Dart tests
melos run flutter_test # Flutter widget tests
```

## Quality gates

CI blocks merges on: analyzer findings, formatting diffs, failing tests, `core` coverage below
**75%**, non-Conventional-Commit messages, and any import of internal core modules (clients must
use `package:core/core.dart` only).

## Contracts

Clients are contract-driven: REST via [`contracts/api/openapi.yaml`](contracts/api/openapi.yaml),
real-time via [`contracts/ws/asyncapi-ws.md`](contracts/ws/asyncapi-ws.md). Never infer backend
behavior from backend source code.

After moving the `contracts` submodule, regenerate the API client (needs Java) from `core/`:

```powershell
dart run tool/generate_api.dart
dart run build_runner build --delete-conflicting-outputs
dart format .
```

The journeys on an emulator and a trial release build run in CI only when started by hand, with
`gh workflow run ci.yml --ref <branch>`. Run them before a release and after larger changes. They
use the backend commit named in `.github/workflows/ci.yml`. Move it together with the contract.

## Releasing

Pushing a tag such as `v1.2.3` builds the app, checks it and sends it to the testers
(`.github/workflows/release.yml`). This needs a backend that is reachable over HTTPS.

### The signing key

Phones only accept an update that is signed with the same key as the installed app. **When the key or
its password is lost, nobody can update the app any more.** Keep a copy of both in a safe place outside
this computer. They must never be in git.

The build reads `app/android/key.properties`, which git ignores:

```properties
storeFile=C:/path/to/release.keystore
storePassword=...
keyAlias=release
keyPassword=...
```

### The pins

The app only talks to a server whose public key it knows. This prints the pin of a running server:

```bash
openssl s_client -connect api.example.com:443 -servername api.example.com </dev/null 2>/dev/null \
  | openssl x509 -pubkey -noout | openssl pkey -pubin -outform der | openssl dgst -sha256
```

Renewing the certificate must keep the key (`certbot renew --reuse-key`). Before the key changes,
release a version with the pins of the old and the new key, separated by a comma. Installed apps that
know neither key cannot connect any more.

### Secrets in GitHub

| Secret | Value |
|---|---|
| `ANDROID_KEYSTORE_BASE64` | the keystore file in Base64 |
| `ANDROID_KEYSTORE_PASSWORD` | `storePassword` from `key.properties` |
| `STAGING_API_BASE_URL` | starts with `https://` and ends in `/api` |
| `STAGING_WS_URL` | starts with `wss://` and ends in `/api/ws/websocket` |
| `CERT_PINS` | the pins, separated by commas |
| `GOOGLE_SERVICES_JSON` | the content of `google-services.json`, see below |
| `FIREBASE_ANDROID_APP_ID`, `FIREBASE_SERVICE_ACCOUNT` | from the Firebase project, for the testers and for readable crash reports |

In PowerShell, this sets the first one without showing it:

```powershell
[Convert]::ToBase64String([IO.File]::ReadAllBytes("C:\path\to\release.keystore")) | gh secret set ANDROID_KEYSTORE_BASE64
```

### Crash reports

Releases send crashes to the Firebase project `inventory-order-client-ar21`
([Crashlytics](https://console.firebase.google.com/project/inventory-order-client-ar21/crashlytics)). Download
`google-services.json` from its settings and put it into `app/android/app/`. Git ignores it. Development builds work
without it and send nothing. What a report may contain is in
[the spec](specs/feature/009-telemetry/spec.md); the shared part is
[flutter-app-telemetry](https://github.com/ARasheed21/flutter-app-telemetry).

`app/tool/telemetry_check.dart` sends test errors, to see that reports arrive and can be read.

### Push messages

Customers get a message when time to pay runs out, and when an order is shipped or delivered. The same
`google-services.json` switches it on, also in development builds; the backend needs a key, see its README. What each
message is for is in [the spec](specs/feature/011-push-notifications/spec.md); the shared part is
[`app_push_firebase`](https://github.com/ARasheed21/flutter-app-telemetry).

`app/tool/push_check.py` proves the whole way with the real Google service: it ships an order while the app is closed, and
taps the message. GitHub runs it in the job `push-check` when CI is started by hand. It needs `GOOGLE_SERVICES_JSON` and
the secret `FCM_SERVICE_ACCOUNT_JSON`, the content of the backend's key file.

### Remote settings

Three things can be changed without a release, in
[Remote Config](https://console.firebase.google.com/project/inventory-order-client-ar21/config) of the Firebase project.
Create a parameter with the name, change its value and publish it. Installed apps that are open follow at once, the
others at their next start.

| Parameter | Type | Without it | Effect |
|---|---|---|---|
| `payments_enabled` | Boolean | `true` | `false` turns off ordering and paying |
| `minimum_build` | Number | `0` | A release with a lower version code only shows that it needs an update |
| `shop_notice` | String | empty | A text of up to 200 characters in the shop and at the checkout |

Set `minimum_build` only to the version code of a release that everybody can install already. Everyone who has the app
can read these values, so never put a secret there. Development builds do not ask Firebase. The details are in
[the spec](specs/feature/013-remote-settings/spec.md); the shared part is
[`app_remote_settings_firebase`](https://github.com/ARasheed21/flutter-app-telemetry).

`app/tool/settings_check.sh` shows on an emulator that changes arrive. GitHub runs it when CI is started by hand with
`settings_check`.

### Payments

**Pay** asks the server to start a payment and opens Paymob's checkout screen. The app needs no settings and holds no
keys: the server sends what the screen needs. A backend without Paymob keys simulates payments, and **Pay** then works
without the screen. How it behaves is in [the spec](specs/feature/012-paymob-checkout/spec.md).

With test keys in the backend, products need prices in `EGP`. Paymob's test card is `5123 4567 8901 2346`, `12/30`, `123`,
and the test wallet is `01010101010` with PIN and code `123456`. On a computer that Paymob cannot reach, the backend
confirms a payment after a minute or so, so the page first says that it is still being confirmed.

### Building on a computer

`app/tool/build_release.sh 1.2.3 4` (Git Bash) does the same as GitHub, with the other settings as
environment variables. Its header has an example. The last number is the version code, which must grow
with each version. Then upload `app/build/symbols`, or nobody can read the crash reports of this version:
`firebase crashlytics:symbols:upload --app=<Firebase app id> app/build/symbols`.
