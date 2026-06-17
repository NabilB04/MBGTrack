// MBGTrack — Session controller.
//
// Long-lived AsyncNotifier owning the active session lifecycle:
//   - sign out
//   - manual claims refresh (post role grant)
//   - role switch when the user holds multiple assignments
//
// The hot session stream itself lives on authStateProvider; this controller
// only owns *side-effect-producing* operations on the current session.

import 'package:dartz/dartz.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mbgtrack/core/error/failure.dart';
import 'package:mbgtrack/features/auth/domain/entities/auth_session.dart';
import 'package:mbgtrack/features/auth/domain/entities/role_assignment.dart';
import 'package:mbgtrack/features/auth/domain/usecases/switch_active_role.dart';
import 'package:mbgtrack/features/auth/domain/usecases/use_case.dart';
import 'package:mbgtrack/features/auth/presentation/providers/auth_providers.dart';
import 'package:mbgtrack/features/auth/presentation/providers/auth_state_provider.dart';

class SessionController extends AsyncNotifier<AuthSession?> {
  @override
  Future<AuthSession?> build() async {
    // Mirror the upstream stream so the controller's AsyncValue is a 1:1
    // reflection of authStateProvider. UI layers can pick whichever they
    // prefer; the guard reads currentSessionProvider, the AppBar profile
    // menu reads this controller for the rebuild-on-mutation semantics.
    final stream = ref.watch(authStateProvider);
    return stream.maybeWhen(
      data: (AuthSession? session) => Future.value(session),
      orElse: () => Future<AuthSession?>.value(null),
    );
  }

  /// Force-refreshes custom claims (used after a backend role grant).
  Future<Either<Failure, AuthSession>> refreshClaims() async {
    final useCase = ref.read(refreshClaimsProvider);
    state = const AsyncLoading<AuthSession?>();
    final result = await useCase(const NoParams());
    result.fold(
      (Failure f) => state = AsyncError<AuthSession?>(f, StackTrace.current),
      (AuthSession s) => state = AsyncData<AuthSession?>(s),
    );
    return result;
  }

  /// Switches the active role assignment. Surfacing through this controller
  /// (rather than calling the repo directly) keeps the AppShell's tab
  /// rebuild logic deterministic — UI listens to a single AsyncValue.
  Future<Either<Failure, AuthSession>> switchRole(RoleAssignment next) async {
    final useCase = ref.read(switchActiveRoleProvider);
    state = const AsyncLoading<AuthSession?>();
    final result = await useCase(SwitchActiveRoleParams(assignment: next));
    result.fold(
      (Failure f) => state = AsyncError<AuthSession?>(f, StackTrace.current),
      (AuthSession s) => state = AsyncData<AuthSession?>(s),
    );
    return result;
  }

  /// Signs out and clears local cache.
  Future<Either<Failure, void>> signOut() async {
    final useCase = ref.read(signOutProvider);
    state = const AsyncLoading<AuthSession?>();
    final result = await useCase(const NoParams());
    result.fold(
      (Failure f) => state = AsyncError<AuthSession?>(f, StackTrace.current),
      (_) => state = const AsyncData<AuthSession?>(null),
    );
    return result;
  }
}

final AsyncNotifierProvider<SessionController, AuthSession?>
    sessionControllerProvider =
    AsyncNotifierProvider<SessionController, AuthSession?>(
  SessionController.new,
  name: 'sessionControllerProvider',
);
