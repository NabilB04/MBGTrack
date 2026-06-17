# core/storage

Local persistence layer.

Per architecture Appendix A, the project uses three local stores:

- **Isar** — typed primary store for operational entities (cooking batches, distributions, consumption records, master data caches). Real collection schemas land alongside their owning features.
- **Hive** — simple key-value store for lightweight preferences (last sync checkpoint per device, UI flags).
- **flutter_secure_storage** — secrets only (refresh tokens, NIK encryption keys, biometric unlock seed).

Files added in later phases:

- `isar_database.dart` — opens the Isar instance with all registered schemas.
- `hive_boxes.dart` — typed accessors for each Hive box.
- `secure_store.dart` — thin wrapper over `flutter_secure_storage` with key namespacing.

References: architecture §11.3 (read path), §13.2 (client tier — aggressive caching).
