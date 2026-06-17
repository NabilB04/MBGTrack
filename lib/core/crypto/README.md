# core/crypto

Cryptography helpers.

Per architecture §8 + Appendix A, the project uses `cryptography` (Dart package) on-device and KMS-managed keys server-side.

Files added in later phases:

- `hasher.dart` — SHA-256 / HMAC-SHA-256 wrappers used by the audit chain (`prevHash`, `hash` fields on `auditEvents`) and by perceptual-hash anti-fraud checks.
- `signer.dart` — HMAC seal/verify for batch QR codes (architecture §6.5 — batch QR generation with cryptographic seal; §12.7 — anti-fraud heuristics).
- `nik_encryptor.dart` — field-level encryption for raw NIK in `users` documents (architecture §8.4 — data minimization). Keys are envelope-encrypted by Cloud KMS server-side.

All key material is fetched from secure storage at runtime — never bundled in the app.
