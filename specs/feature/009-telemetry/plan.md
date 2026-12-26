# Crash Reports and Analytics: Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: use superpowers:executing-plans to implement this plan task by task. Steps use checkbox (`- [x]`) syntax for tracking.

**Goal:** readable crash reports and a funnel from product to payment, without private data.

**Architecture:** `core` calls the kit's `Reporter` and `Analytics`. `app` starts the kit with Firebase behind it and reports the screens. Nothing else knows Firebase.

**Tech stack:** `app_telemetry` (core) and `app_telemetry_firebase` (app), both 0.1.0. Kotlin 2.3, which Google Analytics needs.

**Spec:** [spec.md](spec.md)

## Global constraints

- Clients import only `package:core/core.dart`. `core` stays free of Flutter, and its coverage at 75% or more. `web/` keeps compiling.
- Both packages use the same `ref`, or `pub get` fails.
- Every test is written and seen failing first.

## Review focus

1. Saving an order fails: the address in the database error is not in the report.
2. A release is built without `google-services.json`: the script stops, because it would send nothing.
3. The Firebase file is wrong, or Firebase does not answer: the login page still appears.
4. The login changes, or an answer is lost, while something is added, ordered or paid: no event for what did not happen, and none twice.
5. A page is opened with a real id: the id is not in the screen's name.

## Pull request 1: Crashlytics instead of Sentry

- [x] `Reporter` comes from the kit. `SENTRY_DSN` and both Sentry packages are gone.
- [x] `startTelemetry` and `describeError`, with a test for each kind of error (line 1).
- [x] Android: Gradle plugins only with the Firebase file, no advertising id, no collection before the start.
- [x] Release: `GOOGLE_SERVICES_JSON`, symbols uploaded before the app reaches the testers (line 2). The trial release uses a made-up project (line 3).
- [x] `app/tool/telemetry_check.dart`: a test crash that is in no release.

## Pull request 2: Analytics

- [x] `ShopEvent` in `core`, and events from the login, cart and order notifiers (line 4).
- [x] Screens from the router (line 5), `view_item` from the product notifier, `begin_checkout` from its page.
