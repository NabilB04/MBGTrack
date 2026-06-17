# features/

Feature-first + Clean Architecture. Each bounded context from architecture §6 gets its own folder with the canonical Clean trio:

```
features/<feature>/
  data/
    datasources/    # remote (Firestore/Functions) + local (Isar/Hive)
    dtos/           # JSON-shaped DTOs
    mappers/        # DTO ⇄ Entity
    repositories/   # *_repository_impl.dart
  domain/
    entities/       # pure-Dart, immutable
    repositories/   # abstract Repository contracts
    usecases/       # one verb per file
  presentation/
    providers/      # Riverpod providers
    controllers/    # AsyncNotifier controllers
    pages/          # screens
    widgets/        # feature-private widgets
```

## Bounded contexts (architecture §6)

| Folder | Phase | Owner role(s) |
|---|---|---|
| `auth/` | 2 | All |
| `org/` | 3+ | Super Admin, Regional, SPPG Manager, Auditor |
| `home/` | 3 | All (role-aware shell) |
| `menu_planning/` | 4 | Nutritionist, SPPG Manager |
| `procurement/` | 4 | SPPG Manager, Vendor |
| `cooking/` | 5 | Kitchen Staff, SPPG Manager |
| `ai_scanner/` | 5 | Kitchen Staff (capture), Nutritionist (review) |
| `distribution/` | 5–7 | Logistics, SPPG Manager |
| `school_reception/` | 6 | School Coordinator |
| `beneficiary/` | 6 | School Coordinator, Parent |
| `parent_feed/` | 6 | Parent |
| `reporting/` | 8 | All (scoped) |
| `notifications/` | 9 | All |
| `audit/` | 10 | Auditor, Super Admin |
| `settings/` | 1–10 (incremental) | All |

## Phase 1 placeholders

`_placeholders/` holds throwaway pages used by the router until real features ship. Delete this folder once Phase 2 wires up `auth/presentation/pages/login_page.dart` and Phase 3 wires up the role-aware shell.

## Conventions

- Domain layer never imports Flutter or Firebase.
- Repository interfaces live in `domain/`, implementations in `data/`.
- Mappers isolate Firestore documents from entities — no `DocumentSnapshot` ever leaves `data/`.
- Codegen: `freezed`, `json_serializable`, `riverpod_generator`. Run `dart run build_runner build --delete-conflicting-outputs`.
- Lints: `very_good_analysis` + project rules in `analysis_options.yaml`.
- One bounded context per feature; if you find yourself importing across features, the shared piece probably belongs in `shared/`.
