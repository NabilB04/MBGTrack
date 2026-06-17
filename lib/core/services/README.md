# core/services

Platform-bridge services exposed as Riverpod providers so feature code never touches plugins directly.

Phase 2+ files (each shipped with the feature that first needs it):

- `location_service.dart` — `geolocator` wrapper. Used by Distribution (live trip GPS) and Cooking (geofence-bound scans).
- `camera_service.dart` — capture pipeline with the AI-Scanner image budget (1280px long-edge, JPEG q=80 — see `AppConstants`).
- `fcm_service.dart` — Firebase Messaging tokens, foreground/background handlers, topic subscribe/unsubscribe.
- `biometric_service.dart` — `local_auth` wrapper for biometric unlock on sensitive roles (architecture §8.1).
- `connectivity_service.dart` — current connectivity snapshot + stream (paired with `core/network/connectivity_provider.dart`).
- `device_info_service.dart` — `device_info_plus` + `package_info_plus`, used for device binding and version pinning in audit events.
- `qr_service.dart` — `mobile_scanner` wrapper that pairs with `core/crypto/signer.dart` to read and verify HMAC-sealed batch QR codes.

Each service exposes a Riverpod `Provider` keyed by purpose so tests can override with fakes.
