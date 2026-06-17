# core/utils

Stateless pure-Dart helpers (no Flutter, no Firebase imports).

Add files here only when at least two features need the same helper. Examples planned for later phases:

- `org_path.dart` — utilities for the materialized path used in security rules (`/ID/JB/BDG/SPPG-001` — architecture §7.3). Prefix-match, ancestor enumeration, parent extraction.
- `date_ops.dart` — `dateOps` (operational day) computation in `Asia/Jakarta`, plus `yyyyMMdd` formatting used in `aggregates/daily/...`.
- `nik_validator.dart` — NIK syntactic validation prior to hashing.
- `result.dart` — `Either<Failure, T>` extensions tuned for our use cases.
