# MBGTrack

**Makan Bergizi Gratis Monitoring Platform** — the national digital backbone for Indonesia's MBG program. Flutter client targeting government scale (~80M beneficiaries), offline-first field operations, and AI-assisted nutrition verification.

> Mission, vision, KPIs, roles, and the full system design live in [`plans/architecture.md`](plans/architecture.md). This README covers the **Phase 1 Foundation** scaffold only — no features yet.

---

## Stack

| Concern | Choice |
|---|---|
| UI | Flutter (Material 3) |
| State / DI | Riverpod (`flutter_riverpod` + `riverpod_generator`) |
| Routing | `go_router` with `StatefulShellRoute` |
| Backend | Firebase (Auth · Firestore · Storage · Functions · FCM · Remote Config · Crashlytics · App Check · RTDB) |
| Local DB | Isar (typed) · Hive (KV) · `flutter_secure_storage` (secrets) |
| Models | `freezed` + `json_serializable` |
| Lint | `very_good_analysis` |

Full stack rationale: architecture Appendix A.

---

## Project layout (Phase 1)

```
mbgtrack/
├── pubspec.yaml
├── analysis_options.yaml
├── build.yaml
├── l10n.yaml
├── firebase.json  .firebaserc
├── firestore.rules  firestore.indexes.json  storage.rules
├── assets/{images,icons,lottie,fonts,ml}/
├── l10n/{app_id.arb, app_en.arb}
├── plans/architecture.md
└── lib/
    ├── main_dev.dart         # entrypoint → Flavor.dev
    ├── main_staging.dart     # entrypoint → Flavor.staging
    ├── main_prod.dart        # entrypoint → Flavor.prod
    ├── bootstrap.dart        # shared async init for all flavors
    ├── app/
    │   ├── app.dart          # MbgTrackApp (MaterialApp.router)
    │   ├── observers/        # Riverpod ProviderObserver
    │   ├── router/           # go_router config + guards
    │   └── theme/            # tokens + Material theme builder
    ├── core/                 # config, constants, error, logging
    │                         # + READMEs for network/storage/sync/crypto/services/utils/widgets/ml
    ├── shared/               # cross-feature glue (Phase 1 = appConfigProvider)
    └── features/             # (Phase 2+) one bounded context per folder
        └── _placeholders/    # throwaway pages used by the router until features ship
```

Folder structure mirrors architecture §9. Once a feature ships it gets its own `data/domain/presentation` trio inside `lib/features/<feature>/`.

---

## Environment flavors

Three Firebase projects, three Dart entrypoints, one shared `bootstrap`:

| Flavor | Entrypoint | Firebase project | App Check | Telemetry | Banner |
|---|---|---|---|---|---|
| dev | [`lib/main_dev.dart`](lib/main_dev.dart:1) | `mbgtrack-dev` | debug provider | off | yes |
| staging | [`lib/main_staging.dart`](lib/main_staging.dart:1) | `mbgtrack-staging` | Play Integrity / DeviceCheck | on | yes |
| prod | [`lib/main_prod.dart`](lib/main_prod.dart:1) | `mbgtrack-prod` | Play Integrity / DeviceCheck | on | no |

Per-flavor config (project IDs, `asia-southeast2` region pinning, gov SSO base URL, feature-flag defaults) is centralized in [`lib/core/config/app_config.dart`](lib/core/config/app_config.dart:1) and exposed via [`appConfigProvider`](lib/shared/presentation/providers/app_config_provider.dart:1).

---

## Getting started

### 1. Install Flutter SDK
Use Flutter 3.22+ (Dart 3.4+). Verify: `flutter --version`.

### 2. Generate Flutter platform folders (one-time)
The repo currently ships only the `lib/` and config layer. Run once to materialize `android/`, `ios/`, `web/`, etc., then commit:

```powershell
flutter create . --project-name mbgtrack --org id.go.bgn.mbgtrack `
  --platforms android,ios,web --empty
```

### 3. Install dependencies

```powershell
flutter pub get
```

### 4. Set up Firebase per flavor
For each of `dev`, `staging`, `prod`:

```powershell
flutterfire configure --project=mbgtrack-<flavor> `
  --out=lib/firebase_options_<flavor>.dart
```

Then drop the per-flavor `google-services.json` / `GoogleService-Info.plist` into the flavor build variants (set up in `android/app/build.gradle` and the iOS scheme during Phase 2).

### 5. Run a flavor

```powershell
flutter run -t lib/main_dev.dart
flutter run -t lib/main_staging.dart
flutter run -t lib/main_prod.dart
```

### 6. Codegen (run after editing freezed/riverpod-annotated files)

```powershell
dart run build_runner build --delete-conflicting-outputs
```

### 7. Lint + analyze

```powershell
flutter analyze
```

### 8. Localization (regenerate after editing ARBs)

```powershell
flutter gen-l10n
```

Generated files land in `lib/l10n/generated/` and are git-ignored.

---

## Firebase emulators (dev)

Dev flavor expects emulators on `localhost`. Start them with:

```powershell
firebase emulators:start --only auth,firestore,functions,storage,database,pubsub
```

Emulator UI: http://localhost:4000

---

## Phase 1 scope checklist

- [x] `pubspec.yaml` with Riverpod, Firebase, Isar/Hive, go_router, dio, codegen, lints, testing.
- [x] `analysis_options.yaml` (very_good_analysis + project rules).
- [x] `build.yaml` for freezed / json_serializable / riverpod_generator / go_router_builder.
- [x] `firebase.json`, `.firebaserc`, default-deny `firestore.rules` and `storage.rules`, empty `firestore.indexes.json`.
- [x] Three flavor entrypoints + shared `bootstrap.dart`.
- [x] `Flavor` enum and `AppConfig` resolver pinned to `asia-southeast2`.
- [x] Crashlytics + zoned uncaught error capture.
- [x] App Check activation per flavor (debug in dev, Play Integrity / DeviceCheck elsewhere).
- [x] Material 3 theme (light + dark) from design tokens.
- [x] `go_router` with placeholder splash, login, home, and 404; auth guard stub.
- [x] `appConfigProvider` + Riverpod `ProviderObserver`.
- [x] Localization scaffolding (`l10n.yaml`, `id`/`en` ARBs).
- [x] Folder skeleton and per-folder READMEs documenting the contracts of each seam.

## Explicitly **not** in Phase 1

- No authentication flows.
- No Firestore schemas or collection writes.
- No AI Food Scanner integration.
- No feature implementations (the bounded contexts in architecture §6 land in their own phases).

---

## Reading order for new contributors

1. [`plans/architecture.md`](plans/architecture.md) — vision, roles, entities, security, scalability.
2. [`lib/bootstrap.dart`](lib/bootstrap.dart:1) — startup pipeline and where each Firebase service is wired.
3. [`lib/core/config/app_config.dart`](lib/core/config/app_config.dart:1) — what changes between flavors.
4. [`lib/app/router/app_router.dart`](lib/app/router/app_router.dart:1) and [`lib/app/router/routes.dart`](lib/app/router/routes.dart:1) — navigation contract.
5. The folder-level READMEs under `lib/core/*` and `lib/features/` — what belongs where.
