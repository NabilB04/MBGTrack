// MBGTrack — Auth state provider.
//
// Single source of truth for "who is signed in right now". Every UI surface
// (splash, route guards, app shell) reads this provider rather than hitting
// the repository directly. Keepalive — auth is needed for the entire app
// lifetime (architecture §10.4).

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mbgtrack/features/auth/domain/entities/auth_session.dart';
import 'package:mbgtrack/features/auth/presentation/providers/auth_providers.dart';

/// Stream of the current [AuthSession]. Emits `null` on sign-out.
final StreamProvider<AuthSession?> authStateProvider =
    StreamProvider<AuthSession?>(
  (Ref<AsyncValue<AuthSession?>> ref) {
    final repo = ref.watch(authRepositoryProvider);
    // Seed with the cached current session so the splash page can render
    // straight to the role's home tab without waiting for a remote round-trip.
    final seed = repo.currentSession();
    final stream = repo.watchSession();
    if (seed == null) return stream;
    return Stream<AuthSession?>.value(seed)
        .asyncExpand((AuthSession? first) async* {
      yield first;
      yield* stream;
    });
  },
  name: 'authStateProvider',
);

/// Sync read of the current session. Returns `null` while loading. Used by
/// the route guard (which cannot await).
final Provider<AuthSession?> currentSessionProvider = Provider<AuthSession?>(
  (Ref<AuthSession?> ref) => ref.watch(authStateProvider).valueOrNull,
  name: 'currentSessionProvider',
);
