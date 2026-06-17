# shared/

Cross-feature glue. Anything that's reused by **two or more** features lives here so we avoid feature-to-feature imports.

Architecture §9 layout:

- `shared/domain/` — pure-Dart entities used widely (`OrgUnit`, `RoleAssignment`, `AuditEvent`, value objects). No Flutter, no Firebase imports.
- `shared/data/` — DTOs + mappers for those shared entities, plus shared remote data sources (e.g., the Cloud Functions callable client wrapper).
- `shared/presentation/` — Riverpod providers consumed app-wide (`appConfigProvider` lives here in Phase 1; auth session, connectivity, and sync-status providers join later) and shared dialogs/snackbars.

Phase 1 only seeds `shared/presentation/providers/app_config_provider.dart`. The rest is added when the first feature in each pair of consumers ships.
