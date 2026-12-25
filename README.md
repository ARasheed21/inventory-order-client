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

# Optional: add sample products (from /core). The in-memory database loses them on a restart.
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

The journeys on an emulator run in CI only when started by hand, with
`gh workflow run ci.yml --ref <branch>`. Run them before a release and after larger changes. They
use the backend commit named in `.github/workflows/ci.yml`. Move it together with the contract.

