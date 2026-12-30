#!/usr/bin/env bash
# Builds the signed and obfuscated release and checks the result.
#
#   API_BASE_URL=https://... WS_URL=wss://... CERT_PINS=... \
#     app/tool/build_release.sh <version> <version code>
#
# Needs android/key.properties and android/app/google-services.json, see "Releasing" in the README.
set -euo pipefail
cd "$(dirname "$0")/.."

stop() {
  echo "error: $*" >&2
  exit 1
}

[[ "${1:-}" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || stop "the version must look like 1.2.3"
[[ "${2:-}" =~ ^[1-9][0-9]*$ ]] || stop "the version code must be a number"

for name in API_BASE_URL WS_URL CERT_PINS; do
  [ -n "${!name:-}" ] || stop "$name is not set"
done
# The app refuses these at the start too, but then it is on the phones already.
[[ "$API_BASE_URL" =~ ^https://.+/api$ ]] || stop "API_BASE_URL must start with https:// and end in /api"
[[ "$WS_URL" =~ ^wss://.+ ]] || stop "WS_URL must start with wss://"
[[ "$CERT_PINS" =~ ^[0-9a-fA-F]{64}(,[0-9a-fA-F]{64})*$ ]] \
  || stop "CERT_PINS must be SHA-256 hashes in hex, separated by commas"
[ -f android/key.properties ] || stop "android/key.properties is missing"
# Without it nobody would learn about crashes.
[ -f android/app/google-services.json ] || stop "android/app/google-services.json is missing"

flutter build apk --release --obfuscate --split-debug-info=build/symbols \
  --build-name="$1" --build-number="$2" \
  --dart-define=BUILD_NUMBER="$2" \
  --dart-define=APP_ENV=staging \
  --dart-define=API_BASE_URL="$API_BASE_URL" \
  --dart-define=WS_URL="$WS_URL" \
  --dart-define=CERT_PINS="$CERT_PINS"

apk=build/app/outputs/flutter-apk/app-release.apk
tools=$(ls -d "${ANDROID_HOME:?is not set}"/build-tools/*/ | sort -V | tail -n 1)
signer="${tools}apksigner"
[ -f "$signer" ] || signer="$signer.bat"

certificate=$("$signer" verify --print-certs "$apk")
grep -q "certificate SHA-256" <<<"$certificate" || stop "the app is not signed"
! grep -q "CN=Android Debug" <<<"$certificate" || stop "the app is signed with the debug key"

about=$("${tools}aapt2" dump badging "$apk")
grep -q "versionCode='$2' versionName='$1'" <<<"$about" || stop "the app has another version"
grep -q "uses-permission: name='android.permission.INTERNET'" <<<"$about" \
  || stop "the app has no internet access"
! grep -q "permission.AD_ID" <<<"$about" || stop "the app can read the advertising id"
! grep -q "application-debuggable" <<<"$about" || stop "the app can be debugged"

# A name in the code is gone, and a text is still there.
code=$(mktemp)
trap 'rm -f "$code"' EXIT
unzip -p "$apk" lib/arm64-v8a/libapp.so >"$code"
grep -q "does not match any" "$code" || stop "the code was not found"
! grep -q "PinnedHttpOverrides" "$code" || stop "the code is not obfuscated"
ls build/symbols/*.symbols >/dev/null || stop "there are no symbols"

echo "$certificate" | grep "certificate SHA-256"
echo "Built $1 ($2): app/$apk"
