# core/network

Non-Firebase HTTP plumbing.

Owned by this folder once features need it (target: Phase 2 — auth via SSO Pusat IT, and Phase 10 — gov reporting endpoints):

- `dio_client.dart` — base `Dio` instance with interceptors (auth, App Check, retry, logging, telemetry).
- `interceptors/` — auth header injection, App Check token attachment, exponential-backoff retry, response normalization to `AppException`.
- `connectivity_provider.dart` — Riverpod stream provider over `connectivity_plus`. Drives the offline banner and the sync engine.

Firebase SDKs (Firestore, Functions, Storage, FCM) do **not** flow through here — they're called directly via their typed SDKs and wrapped in repositories.

References: architecture §11 (data flow), §13.2 (cost & efficiency), Appendix A (Networking row).
