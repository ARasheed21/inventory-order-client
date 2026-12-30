# Remote Settings: Implementation Plan

**Goal:** pause payments, stop versions that are too old and show a notice, without a release.

**Architecture:** the kit loads and checks the values. `app/lib/config/remote_settings.dart` lists the settings and has a
provider for each; the pages watch these. `UpdateGate` stands around all pages. `core` only has the texts.

**Tech stack:** `app_remote_settings_firebase` 0.3.0. The other packages of the kit stay where they are.

**Spec:** [spec.md](spec.md)

## Review focus

1. A payment is on its way when payments are paused or the app becomes too old.
2. The keyboard submits the form while the button is off.
3. A typing mistake in Firebase blocks nobody.
4. A long notice on a small phone with large text leaves room for the products.
5. A change that is published while the app is closed arrives at the next start.

## Tasks

- [x] 1. The settings and their providers, started in `main`
- [x] 2. Paused payments at the checkout and on the order page
- [x] 3. `UpdateGate`, and the version code from `build_release.sh`
- [x] 4. The notice
- [x] 5. `settings_check.sh` and its job
- [ ] 6. The parameters in Firebase, and the check with real changes
