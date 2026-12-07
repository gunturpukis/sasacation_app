oveyou# AGENTS.md — Sasacation Traveler App

## Project

Sasacation is a B2B2C travel platform. This repo is the Flutter mobile client
(package `sasacation`) for the Traveler App; the Node.js/Express backend
(sibling repo `sasacation_backend`) is the source of truth for pricing,
availability, booking, payment, auth, and permissions.

## Commands

- Flutter: `flutter pub get`, `flutter analyze`, `flutter test`, `flutter run`,
  `flutter build apk --debug`.
- Backend: `npm start`, `npm run dev`, `npm test`, `npm run db:init`, `npm run db:seed`,
  `npm run rag:index`, `npm run ai:smoke`, `npm run push:test`; migrations via
  `npm run db:migrate:<name>`.

## Architecture

- Layers: `lib/core/`, `lib/data/{api,repo,model}/`, `lib/l10n/`, `lib/route/`,
  `lib/ui/<feature>/`, `lib/utils/`, `lib/viewmodel/<feature>/`.
- State: `flutter_bloc` (BLoC/Cubit). Data: Dio via `lib/data/api/api_client.dart`;
  repositories in `lib/data/repo/`. Routing: GoRouter (`lib/route/approuter.dart`).
- i18n: `flutter_localization` with ARB files in `lib/l10n/` (`generate: true`).

## Backend contract

- Backend is authoritative for price, availability, booking, payment, and permissions.
- Never compute a final payable amount client-side; a payment redirect/deep link is not
  proof of successful payment.
- Never trust client-supplied organization/role claims without membership validation.

## Config

- `lib/core/env_config.dart` reads `--dart-define`: `API_BASE_URL`, `API_HOST`, `API_PORT`
  (default 5001). Defaults: Android emulator → `10.0.2.2`, else `localhost`;
  base URL is `http://<host>:$_port/api`.
- No hardcoded API URLs in feature code.

## Testing and validation

- Flutter: `flutter analyze` → `flutter test` (tests in `test/`).
- Backend: `node --test tests/`.
- Run the narrowest relevant check first; do not report success unless a command ran.

## Conventions and gotchas

- Current branch is `v2`; CI (`.github/workflows/flutter-ci.yml`) triggers on
  main/master/develop/v2.
- CI sequence: `flutter pub get` → `flutter analyze --no-fatal-infos` → `flutter test` → `flutter build apk --debug`.
- Evolve existing code; do not rewrite. Small additive, reversible changes; preserve API contracts.

## Reference docs

- `docs/SASACATION_MASTER_SPEC.md`, `docs/TRAVELER_PACKAGE_API_CONTRACT.md`,
  `docs/AI_FEATURES_BE_PLAN.md`, `docs/ORGANIZATION_FOUNDATION.md`,
  `docs/SASACATION_PRODUCT_STRATEGY.md`.
