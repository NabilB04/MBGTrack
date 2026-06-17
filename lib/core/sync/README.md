# core/sync

Offline-first sync engine.

Architecture §6.12, §11.2, §13.2 describe the contract. Files added when the first feature with offline writes (consumption records — Phase 4 onwards) ships:

- `outbox.dart` — queue of pending mutations keyed by `clientId` (idempotency). Lanes per architecture §13.2: `consumption > feedback > telemetry`.
- `sync_engine.dart` — drains the outbox, calls HTTPS Callable Cloud Functions with App Check tokens, applies exponential backoff + jitter, listens to connectivity.
- `conflict_resolver.dart` — server-authoritative for state machines, LWW for personal preferences, surfaces unresolvable conflicts to the user.
- `sync_status_provider.dart` — Riverpod stream surfacing pending count + last sync timestamp; consumed by the global sync banner.

Until those land, repositories use straight Firestore reads + transactional writes. The sync engine is introduced once the first offline-capable mutation exists.
