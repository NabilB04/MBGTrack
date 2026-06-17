# core/widgets

Atomic, app-wide widgets that are unaware of any feature. Examples planned for later phases:

- `app_button.dart`, `app_text_field.dart` — themed primitives used in forms.
- `loading_view.dart`, `error_view.dart`, `empty_view.dart` — the canonical async-state slots paired with `AsyncValue` (architecture §10.3).
- `offline_banner.dart` — shown by the shell when `connectivityProvider` reports offline; reads `syncStatusProvider` to display the pending count.
- `flavor_banner.dart` — promoted from the inline widget in `lib/app/app.dart` once we need to surface flavor info inside specific screens.

Anything role- or feature-specific belongs inside that feature's `presentation/widgets/`, not here.
