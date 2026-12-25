#!/usr/bin/env bash
# Runs the end-to-end journeys on an Android emulator against a backend on
# this computer, which the emulator reaches as 10.0.2.2.
#   app/tool/e2e.sh [device-id]
set -euo pipefail
cd "$(dirname "$0")/.."

(cd ../core && dart run tool/add_sample_products.dart http://localhost:8080/api)

flutter test integration_test -d "${1:-emulator-5554}" \
  --dart-define=APP_ENV=dev \
  --dart-define=API_BASE_URL=http://10.0.2.2:8080/api \
  --dart-define=WS_URL=ws://10.0.2.2:8080/api/ws/websocket
